#include <iostream>
#include <unistd.h>
#include <csignal>
#include <cmath>
#include "usb_gamepad.h"

static bool running = true;

void signalHandler(int signal) {
    if (signal == SIGINT || signal == SIGTERM) {
        running = false;
    }
}

int main() {
    std::cout << "Raspberry Pi USB OTG Gamepad Controller" << std::endl;
    std::cout << "Make sure to run setup-usb-gadget.sh first!" << std::endl;
    std::cout << "Press Ctrl+C to exit" << std::endl;

    // Setup signal handling
    signal(SIGINT, signalHandler);
    signal(SIGTERM, signalHandler);

    UsbGamepad gamepad;
    if (!gamepad.initialize()) {
        std::cerr << "Failed to initialize USB gamepad" << std::endl;
        std::cerr << "Run './setup-usb-gadget.sh' first, then connect USB cable" << std::endl;
        return 1;
    }

    std::cout << "USB gamepad initialized successfully!" << std::endl;
    std::cout << "Connect the Pi's USB port to your computer" << std::endl;

    // Demo: Simple animation with Xbox 360 format
    int counter = 0;
    while (running) {
        // Animate left stick in a circle
        float angle = counter * 0.1f;
        int16_t leftX = static_cast<int16_t>(std::sin(angle) * 16000);
        int16_t leftY = static_cast<int16_t>(std::cos(angle) * 16000);
        
        // Static values
        int16_t rightX = 0;
        int16_t rightY = 0;
        uint8_t leftTrigger = 0;   // 0 = not pressed
        uint8_t rightTrigger = 0;  // 0 = not pressed
        
        // Toggle A button every 100 iterations
        uint16_t buttons = 0;
        if ((counter % 100) < 10) {
            buttons |= (1 << 0);  // Button A
        }
        
        gamepad.updateGamepad(leftX, leftY, rightX, rightY, 
                             leftTrigger, rightTrigger, buttons);
        
        counter++;
        usleep(50000);  // 50ms delay
    }

    std::cout << "\nShutting down..." << std::endl;
    return 0;
}