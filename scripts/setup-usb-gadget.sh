#!/bin/bash

# USB OTG Gamepad setup for Raspberry Pi Zero 2W

set -e

GADGET_DIR="/sys/kernel/config/usb_gadget/gamepad"

echo "Setting up USB OTG Gamepad..."

# Load required modules
sudo modprobe libcomposite
sudo modprobe dwc2

# Create gadget directory
sudo mkdir -p "$GADGET_DIR"
cd "$GADGET_DIR"

# Set device descriptor
echo 0x1209 | sudo tee idVendor  > /dev/null  # PID.codes community VID (for prototyping only)
echo 0x0001 | sudo tee idProduct > /dev/null  # Generic test PID
echo 0x0100 | sudo tee bcdDevice > /dev/null # v1.0.0
echo 0x0200 | sudo tee bcdUSB    > /dev/null # USB2

# Create English strings
sudo mkdir -p strings/0x409
echo "Raspberry Pi Foundation" | sudo tee strings/0x409/manufacturer > /dev/null
echo "RasPi USB Gamepad" | sudo tee strings/0x409/product > /dev/null
echo "123456789"               | sudo tee strings/0x409/serialnumber > /dev/null

# Create HID function
sudo mkdir -p functions/hid.usb0
cd functions/hid.usb0

# ※ Boot デバイスを名乗らない
echo 0 | sudo tee protocol   > /dev/null
echo 0 | sudo tee subclass   > /dev/null
echo 12 | sudo tee report_length > /dev/null  # Xbox 360 format: 2 bytes buttons + 8 bytes sticks + 2 bytes triggers

# Extended HID descriptor based on working prototype
# 11 buttons + 8 axes (matching jstest output)
# Xbox 360 Controller compatible HID descriptor
sudo python3 -c "
report_desc = [
    0x05, 0x01,        # Usage Page (Generic Desktop)
    0x09, 0x05,        # Usage (Game Pad)
    0xA1, 0x01,        # Collection (Application)

    # Individual button mappings for correct Xbox naming
    0x15, 0x00,        # Logical Minimum (0)
    0x25, 0x01,        # Logical Maximum (1)
    0x75, 0x01,        # Report Size (1)

    # Button A
    0x95, 0x01,        # Report Count (1)
    0x05, 0x09,        # Usage Page (Button)
    0x09, 0x01,        # Usage (Button 1) - BtnA
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Button B
    0x95, 0x01,        # Report Count (1)
    0x09, 0x02,        # Usage (Button 2) - BtnB
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Button X
    0x95, 0x01,        # Report Count (1)
    0x09, 0x04,        # Usage (Button 4) - BtnX
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Button Y
    0x95, 0x01,        # Report Count (1)
    0x09, 0x05,        # Usage (Button 5) - BtnY
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Left Bumper (TL)
    0x95, 0x01,        # Report Count (1)
    0x09, 0x07,        # Usage (Button 7) - BtnTL
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Right Bumper (TR)
    0x95, 0x01,        # Report Count (1)
    0x09, 0x08,        # Usage (Button 8) - BtnTR
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Select/Back
    0x95, 0x01,        # Report Count (1)
    0x09, 0x0B,        # Usage (Button 10) - BtnSelect
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Start
    0x95, 0x01,        # Report Count (1)
    0x09, 0x0C,        # Usage (Button 11) - BtnStart
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Mode/Home
    0x95, 0x01,        # Report Count (1)
    0x09, 0x0D,        # Usage (Button 12) - BtnMode
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Left Thumb
    0x95, 0x01,        # Report Count (1)
    0x09, 0x0E,        # Usage (Button 14) - BtnThumbL
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Right Thumb
    0x95, 0x01,        # Report Count (1)
    0x09, 0x0F,        # Usage (Button 15) - BtnThumbR
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Padding (5 bits to make 16 total)
    0x95, 0x05,        # Report Count (5)
    0x81, 0x03,        # Input (Constant)

    # Left stick X,Y
    0x05, 0x01,        # Usage Page (Generic Desktop)
    0x09, 0x30,        # Usage (X)
    0x09, 0x31,        # Usage (Y)
    0x16, 0x00, 0x80,  # Logical Minimum (-32768)
    0x26, 0xFF, 0x7F,  # Logical Maximum (32767)
    0x95, 0x02,        # Report Count (2)
    0x75, 0x10,        # Report Size (16)
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Right stick X,Y
    0x09, 0x33,        # Usage (Rx)
    0x09, 0x34,        # Usage (Ry)
    0x16, 0x00, 0x80,  # Logical Minimum (-32768)
    0x26, 0xFF, 0x7F,  # Logical Maximum (32767)
    0x95, 0x02,        # Report Count (2)
    0x75, 0x10,        # Report Size (16)
    0x81, 0x02,        # Input (Data,Var,Abs)

    # Triggers
    0x09, 0x32,        # Usage (Z) - Left trigger
    0x09, 0x35,        # Usage (Rz) - Right trigger
    0x15, 0x00,        # Logical Minimum (0)
    0x26, 0xFF, 0x00,  # Logical Maximum (255)
    0x95, 0x02,        # Report Count (2)
    0x75, 0x08,        # Report Size (8)
    0x81, 0x02,        # Input (Data,Var,Abs)

    # D-pad as hat switch (proper Xbox format)
    0x05, 0x01,        # Usage Page (Generic Desktop)
    0x09, 0x39,        # Usage (Hat Switch)
    0x15, 0x01,        # Logical Minimum (1)
    0x25, 0x08,        # Logical Maximum (8)
    0x35, 0x00,        # Physical Minimum (0)
    0x46, 0x3B, 0x01,  # Physical Maximum (315 degrees)
    0x66, 0x14, 0x00,  # Unit (degrees)
    0x95, 0x01,        # Report Count (1)
    0x75, 0x04,        # Report Size (4)
    0x81, 0x42,        # Input (Data,Var,Abs,Null)

    # Padding for hat switch
    0x95, 0x01,        # Report Count (1)
    0x75, 0x04,        # Report Size (4)
    0x81, 0x03,        # Input (Constant)

    0xC0               # End Collection
]

with open('report_desc', 'wb') as f:
    f.write(bytes(report_desc))
"

# Create configuration
cd "$GADGET_DIR"
sudo mkdir -p configs/c.1/strings/0x409
echo "Config 1: HID Gamepad" | sudo tee configs/c.1/strings/0x409/configuration > /dev/null
echo 250 | sudo tee configs/c.1/MaxPower > /dev/null

# Link function to configuration
sudo ln -sf "$GADGET_DIR/functions/hid.usb0" "$GADGET_DIR/configs/c.1/"

# Enable gadget
UDC_DEVICE=$(ls /sys/class/udc/ | head -n 1)
echo "$UDC_DEVICE" | sudo tee UDC > /dev/null

echo "USB OTG Gamepad setup completed!"
echo "Connect the Pi's USB port (not power) to your computer"
echo "The device should appear as a gamepad"