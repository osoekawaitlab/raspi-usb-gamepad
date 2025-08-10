#!/bin/bash

# Build script for Raspberry Pi Zero 2W

set -e

BUILD_TYPE=${1:-Release}
BUILD_DIR="build"

echo "Building raspi-usb-gamepad for Raspberry Pi Zero 2W..."
echo "Build type: $BUILD_TYPE"

# Create build directory
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Configure with CMake
cmake .. -DCMAKE_BUILD_TYPE=$BUILD_TYPE

# Build
make -j$(nproc)

echo "Build completed successfully!"
echo "Executable: $BUILD_DIR/raspi-usb-gamepad"