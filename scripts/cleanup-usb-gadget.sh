#!/bin/bash

# Cleanup USB OTG Gamepad

GADGET_DIR="/sys/kernel/config/usb_gadget/gamepad"

echo "Cleaning up USB OTG Gamepad..."

if [ -d "$GADGET_DIR" ]; then
    cd "$GADGET_DIR"
    
    # Disable gadget first
    echo "" | sudo tee UDC > /dev/null 2>&1 || true
    
    # Remove configuration links (try different possible names)
    sudo rm -f configs/c.1/hid.usb0 2>/dev/null || true
    sudo rm -f configs/c.1/functions/hid.usb0 2>/dev/null || true
    
    # Remove configuration directories
    sudo rmdir configs/c.1/strings/0x409 2>/dev/null || true
    sudo rmdir configs/c.1 2>/dev/null || true
    
    # Remove function directories
    sudo rmdir functions/hid.usb0 2>/dev/null || true
    
    # Remove string directories
    sudo rmdir strings/0x409 2>/dev/null || true
    
    # Finally remove the main gadget directory
    cd ..
    sudo rmdir gamepad 2>/dev/null || true
fi

echo "Cleanup completed!"