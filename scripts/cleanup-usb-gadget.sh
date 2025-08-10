#!/bin/bash

# Cleanup USB OTG Gamepad

GADGET_DIR="/sys/kernel/config/usb_gadget/gamepad"

echo "Cleaning up USB OTG Gamepad..."

if [ -d "$GADGET_DIR" ]; then
    cd "$GADGET_DIR"
    
    # Disable gadget first
    echo "" | tee UDC > /dev/null 2>&1 || true
    
    # Remove configuration links (try different possible names)
    rm -f configs/c.1/hid.usb0 2>/dev/null || true
    rm -f configs/c.1/functions/hid.usb0 2>/dev/null || true
    
    # Remove configuration directories
    rmdir configs/c.1/strings/0x409 2>/dev/null || true
    rmdir configs/c.1 2>/dev/null || true
    
    # Remove function directories
    rmdir functions/hid.usb0 2>/dev/null || true
    
    # Remove string directories
    rmdir strings/0x409 2>/dev/null || true
    
    # Finally remove the main gadget directory
    cd ..
    rmdir gamepad 2>/dev/null || true
fi

echo "Cleanup completed!"