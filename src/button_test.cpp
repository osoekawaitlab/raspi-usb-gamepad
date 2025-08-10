#include <iostream>
#include <unistd.h>
#include <csignal>
#include "usb_gamepad.h"

static bool running = true;

void signalHandler(int signal) {
    if (signal == SIGINT || signal == SIGTERM) {
        running = false;
    }
}

void resetAxes(int16_t axes[8]) {
    axes[0] = 0;      // X (Left stick X)
    axes[1] = 0;      // Y (Left stick Y)  
    axes[2] = -32767; // Z (Left trigger default)
    axes[3] = 0;      // Rx (Right stick X)
    axes[4] = 0;      // Ry (Right stick Y)
    axes[5] = -32767; // Rz (Right trigger default)
    axes[6] = 0;      // Hat0X (D-pad X)
    axes[7] = 0;      // Hat0Y (D-pad Y)
}

void sendInput(UsbGamepad& gamepad, int16_t axes[8], uint16_t buttons, int duration_ms) {
    int iterations = duration_ms / 50;  // 50ms per iteration
    for (int i = 0; i < iterations && running; i++) {
        gamepad.updateGamepad(axes, buttons);
        usleep(50000);  // 50ms
    }
}

int main() {
    std::cout << "USB Gamepad Complete Test" << std::endl;
    std::cout << "Testing buttons (0.2s), axes, and triggers" << std::endl;
    std::cout << "Press Ctrl+C to exit" << std::endl;

    signal(SIGINT, signalHandler);
    signal(SIGTERM, signalHandler);

    UsbGamepad gamepad;
    if (!gamepad.initialize()) {
        std::cerr << "Failed to initialize USB gamepad" << std::endl;
        return 1;
    }

    std::cout << "USB gamepad initialized successfully!" << std::endl;
    std::cout << "Watch jstest output for changes" << std::endl;

    const char* buttonNames[] = {
        "BtnA", "BtnB", "BtnC/BtnX", "BtnX/BtnY", "BtnY/BtnTL", "BtnZ/BtnTR", 
        "BtnTL/BtnSelect", "BtnTR/BtnStart", "BtnTL2/BtnMode", "BtnTR2/BtnThumbL", "BtnSelect/BtnThumbR"
    };

    int16_t axes[8];

    while (running) {
        // Test buttons (0.2 seconds each)
        std::cout << "\n=== Testing Buttons ===" << std::endl;
        for (int button = 0; button < 11 && running; button++) {
            std::cout << "Button " << button << " (" << buttonNames[button] << ")" << std::endl;
            
            resetAxes(axes);
            uint16_t buttons = (1 << button);
            sendInput(gamepad, axes, buttons, 200);  // 0.2 seconds
            
            // Brief pause
            resetAxes(axes);
            sendInput(gamepad, axes, 0, 100);  // 0.1 second pause
        }
        
        // Test left stick
        std::cout << "\n=== Testing Left Stick ===" << std::endl;
        resetAxes(axes);
        
        std::cout << "Left stick right" << std::endl;
        axes[0] = 32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "Left stick left" << std::endl;
        axes[0] = -32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "Left stick down" << std::endl;
        axes[0] = 0; axes[1] = 32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "Left stick up" << std::endl;
        axes[1] = -32767; sendInput(gamepad, axes, 0, 500);
        
        // Test right stick
        std::cout << "\n=== Testing Right Stick ===" << std::endl;
        resetAxes(axes);
        
        std::cout << "Right stick right" << std::endl;
        axes[3] = 32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "Right stick left" << std::endl;
        axes[3] = -32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "Right stick down" << std::endl;
        axes[3] = 0; axes[4] = 32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "Right stick up" << std::endl;
        axes[4] = -32767; sendInput(gamepad, axes, 0, 500);
        
        // Test triggers
        std::cout << "\n=== Testing Triggers ===" << std::endl;
        resetAxes(axes);
        
        std::cout << "Left trigger full" << std::endl;
        axes[2] = 32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "Right trigger full" << std::endl;
        resetAxes(axes);
        axes[5] = 32767; sendInput(gamepad, axes, 0, 500);
        
        // Test D-pad
        std::cout << "\n=== Testing D-pad ===" << std::endl;
        resetAxes(axes);
        
        std::cout << "D-pad right" << std::endl;
        axes[6] = 32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "D-pad left" << std::endl;
        axes[6] = -32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "D-pad down" << std::endl;
        axes[6] = 0; axes[7] = 32767; sendInput(gamepad, axes, 0, 500);
        
        std::cout << "D-pad up" << std::endl;
        axes[7] = -32767; sendInput(gamepad, axes, 0, 500);
        
        // Reset to neutral
        resetAxes(axes);
        sendInput(gamepad, axes, 0, 500);
        
        std::cout << "\n=== Test cycle complete. Repeating... ===" << std::endl;
        sleep(2);
    }

    std::cout << "\nShutting down..." << std::endl;
    return 0;
}