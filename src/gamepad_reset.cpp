#include <iostream>
#include <unistd.h>
#include "usb_gamepad.h"

int main() {
    std::cout << "USB Gamepad Reset Tool" << std::endl;
    
    UsbGamepad gamepad;
    if (!gamepad.initialize()) {
        std::cerr << "Failed to initialize USB gamepad" << std::endl;
        std::cerr << "Make sure USB gadget is set up correctly" << std::endl;
        return 1;
    }

    std::cout << "Resetting gamepad to neutral state..." << std::endl;

    // Set all to neutral/default values
    int16_t axes[8] = {
        0,      // X (Left stick X) - center
        0,      // Y (Left stick Y) - center
        -32767, // Z (Left trigger) - not pressed
        0,      // Rx (Right stick X) - center
        0,      // Ry (Right stick Y) - center
        -32767, // Rz (Right trigger) - not pressed
        0,      // Hat0X (D-pad X) - center
        0       // Hat0Y (D-pad Y) - center
    };
    
    uint16_t buttons = 0;  // No buttons pressed

    // Send neutral state multiple times to ensure it's registered
    for (int i = 0; i < 10; i++) {
        gamepad.updateGamepad(axes, buttons);
        usleep(50000);  // 50ms
    }

    std::cout << "Gamepad reset complete!" << std::endl;
    std::cout << "All axes centered, triggers released, buttons off" << std::endl;
    
    return 0;
}