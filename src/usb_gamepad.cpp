#include "usb_gamepad.h"

#include <fcntl.h>
#include <unistd.h>
#include <cstring>
#include <iostream>

UsbGamepad::UsbGamepad() : hidFd_(-1), initialized_(false) {}

UsbGamepad::~UsbGamepad() {
    cleanup();
}

bool UsbGamepad::initialize() {
    if (initialized_) {
        return true;
    }

    // Open HID device created by USB gadget
    hidFd_ = open("/dev/hidg0", O_RDWR);
    if (hidFd_ < 0) {
        std::cerr << "Error: Cannot open /dev/hidg0" << std::endl;
        std::cerr << "Make sure USB gadget is set up correctly" << std::endl;
        return false;
    }

    initialized_ = true;
    return true;
}

void UsbGamepad::cleanup() {
    if (hidFd_ >= 0) {
        close(hidFd_);
        hidFd_ = -1;
    }
    initialized_ = false;
}

bool UsbGamepad::updateGamepad(int16_t leftX, int16_t leftY, int16_t rightX, int16_t rightY,
                              uint8_t leftTrigger, uint8_t rightTrigger, uint16_t buttons, uint8_t dpad) {
    if (!initialized_) {
        return false;
    }

    GamepadReport report;
    report.buttons = buttons;
    report.leftX = leftX;
    report.leftY = leftY;
    report.rightX = rightX;
    report.rightY = rightY;
    report.leftTrigger = leftTrigger;
    report.rightTrigger = rightTrigger;
    report.dpad = dpad;

    ssize_t written = write(hidFd_, &report, sizeof(report));
    if (written != sizeof(report)) {
        std::cerr << "Error writing HID report" << std::endl;
        return false;
    }

    return true;
}

bool UsbGamepad::updateGamepad(int16_t axes[8], uint16_t buttons) {
    // Convert axes array to individual parameters
    // axes[2] (Z) and axes[5] (Rz) are triggers: convert from -32767..32767 to 0..255
    uint8_t leftTrigger = static_cast<uint8_t>((axes[2] + 32767) / 256);
    uint8_t rightTrigger = static_cast<uint8_t>((axes[5] + 32767) / 256);
    
    // Convert D-pad axes to hat switch value
    uint8_t dpad = 0;
    if (axes[6] > 16000 && axes[7] == 0) dpad = 3;      // Right
    else if (axes[6] > 16000 && axes[7] > 16000) dpad = 4; // Down-Right
    else if (axes[6] == 0 && axes[7] > 16000) dpad = 5;    // Down
    else if (axes[6] < -16000 && axes[7] > 16000) dpad = 6; // Down-Left
    else if (axes[6] < -16000 && axes[7] == 0) dpad = 7;   // Left
    else if (axes[6] < -16000 && axes[7] < -16000) dpad = 8; // Up-Left
    else if (axes[6] == 0 && axes[7] < -16000) dpad = 1;    // Up
    else if (axes[6] > 16000 && axes[7] < -16000) dpad = 2; // Up-Right
    
    return updateGamepad(axes[0], axes[1], axes[3], axes[4], 
                        leftTrigger, rightTrigger, buttons, dpad);
}