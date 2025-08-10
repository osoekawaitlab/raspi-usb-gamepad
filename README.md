# raspi-usb-gamepad

Turn your Raspberry Pi into a USB gamepad using USB OTG

## Requirements

- Raspberry Pi Zero 2W (or compatible model with USB OTG support)
- Raspberry Pi OS with development tools
- CMake 3.16 or higher
- C++17 compatible compiler (g++)
- vcpkg (for dependency management)

## Development Setup

### Dependencies

Install required system packages:
```bash
sudo apt update
sudo apt install build-essential cmake git pkg-config
sudo apt install clang-format clang-tidy  # Optional: for code formatting/linting
```

### USB OTG Setup

First, set up the USB gadget:
```bash
# Set up USB OTG gamepad
sudo ./scripts/setup-usb-gadget.sh

# Clean up when done
sudo ./scripts/cleanup-usb-gadget.sh
```

### Building

Use the provided build script:
```bash
# Release build (optimized for Pi Zero 2W)
./build.sh

# Debug build
./build.sh Debug
```

Or manually:
```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

### Usage

```bash
# USB OTG gamepad (connect Pi's USB port to PC)
sudo ./build/raspi-usb-gamepad-usb

# Complete functionality test
sudo ./build/raspi-usb-gamepad-button-test

# Reset gamepad to neutral state
sudo ./build/raspi-usb-gamepad-reset
```

### Testing

Build and run tests:
```bash
cd build
make test
```

### Development Tools

- **Code formatting**: `clang-format -i src/*.cpp include/*.h`
- **Static analysis**: `clang-tidy src/*.cpp`
- **Build configuration**: Optimized for ARMv7/Cortex-A53 (Pi Zero 2W)

## Project Structure

```
├── src/           # Source files
├── include/       # Header files
├── tests/         # Unit tests
├── scripts/       # USB gadget setup/cleanup scripts
├── build.sh       # Build script
├── CMakeLists.txt # Build configuration
├── vcpkg.json     # Dependencies
└── README.md      # This file
```
