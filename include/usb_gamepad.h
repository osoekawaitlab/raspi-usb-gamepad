#pragma once

#include <string>
#include <cstdint>

class UsbGamepad {
  public:
    UsbGamepad();
    ~UsbGamepad();

    bool initialize();
    void cleanup();

    // Set gamepad state and send HID report (Xbox 360 format)
    bool updateGamepad(int16_t leftX, int16_t leftY, int16_t rightX, int16_t rightY,
                      uint8_t leftTrigger, uint8_t rightTrigger, uint16_t buttons, uint8_t dpad = 0);
    
    // Overloaded version using axes array: [X, Y, Z(LT), Rx, Ry, Rz(RT), Hat0X, Hat0Y]
    bool updateGamepad(int16_t axes[8], uint16_t buttons);

  private:
    int hidFd_;
    bool initialized_;
    
    struct GamepadReport {
        uint16_t buttons;    // 11 buttons + 5 padding bits  
        int16_t leftX;       // Left stick X
        int16_t leftY;       // Left stick Y
        int16_t rightX;      // Right stick X
        int16_t rightY;      // Right stick Y
        uint8_t leftTrigger; // Left trigger (0-255)
        uint8_t rightTrigger;// Right trigger (0-255)
        uint8_t dpad;        // D-pad hat switch (4 bits + 4 padding)
    } __attribute__((packed));
};