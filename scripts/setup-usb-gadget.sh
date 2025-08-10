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
echo 18 | sudo tee report_length > /dev/null

# Extended HID descriptor based on working prototype
# 11 buttons + 8 axes (matching jstest output)
# Simple HID descriptor that works with our C++ code
sudo python3 -c "
report_desc = [
    0x05, 0x01,        # Usage Page (Generic Desktop)
    0x09, 0x05,        # Usage (Game Pad)
    0xA1, 0x01,        # Collection (Application)
    
    # Buttons (11 buttons)
    0x15, 0x00,        # Logical Minimum (0)
    0x25, 0x01,        # Logical Maximum (1)
    0x75, 0x01,        # Report Size (1)
    0x95, 0x0B,        # Report Count (11)
    0x05, 0x09,        # Usage Page (Button)
    0x19, 0x01,        # Usage Minimum (Button 1)
    0x29, 0x0B,        # Usage Maximum (Button 11)
    0x81, 0x02,        # Input (Data,Var,Abs)
    
    # Padding (5 bits)
    0x95, 0x05,        # Report Count (5)
    0x81, 0x03,        # Input (Constant)
    
    # First 6 axes (X, Y, Z, Rx, Ry, Rz)
    0x05, 0x01,        # Usage Page (Generic Desktop)
    0x09, 0x30,        # Usage (X)
    0x09, 0x31,        # Usage (Y)
    0x09, 0x32,        # Usage (Z)
    0x09, 0x33,        # Usage (Rx)
    0x09, 0x34,        # Usage (Ry)
    0x09, 0x35,        # Usage (Rz)
    0x16, 0x01, 0x80,  # Logical Minimum (-32767)
    0x26, 0xFF, 0x7F,  # Logical Maximum (32767)
    0x75, 0x10,        # Report Size (16)
    0x95, 0x06,        # Report Count (6)
    0x81, 0x02,        # Input (Data,Var,Abs)
    
    # Hat switches as simple X/Y axes (not hat switch usage)
    0x09, 0x36,        # Usage (Slider) - for Hat0X
    0x16, 0x01, 0x80,  # Logical Minimum (-32767)
    0x26, 0xFF, 0x7F,  # Logical Maximum (32767)
    0x75, 0x10,        # Report Size (16)
    0x95, 0x01,        # Report Count (1)
    0x81, 0x02,        # Input (Data,Var,Abs) - Hat0X
    
    0x09, 0x37,        # Usage (Dial) - for Hat0Y
    0x16, 0x01, 0x80,  # Logical Minimum (-32767)
    0x26, 0xFF, 0x7F,  # Logical Maximum (32767)
    0x75, 0x10,        # Report Size (16)
    0x95, 0x01,        # Report Count (1)
    0x81, 0x02,        # Input (Data,Var,Abs) - Hat0Y
    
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