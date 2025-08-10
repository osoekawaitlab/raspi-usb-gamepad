cmake_minimum_required(VERSION 3.16)
project(raspi-usb-gamepad VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

# Compiler flags optimized for Raspberry Pi Zero 2W (ARMv7)
set(CMAKE_CXX_FLAGS "-Wall -Wextra -pthread")
set(CMAKE_CXX_FLAGS_DEBUG "-g -O0")
set(CMAKE_CXX_FLAGS_RELEASE "-O2 -DNDEBUG")

# Raspberry Pi Zero 2W specific optimizations
if(CMAKE_SYSTEM_PROCESSOR MATCHES "armv7l")
    set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} -march=armv7-a -mfpu=neon-vfpv4 -mfloat-abi=hard")
endif()

include_directories(include)

# USB OTG version is now the main executable

# USB OTG version (for actual USB gadget usage)
add_executable(${PROJECT_NAME}-usb
    src/usb_main.cpp
    src/usb_gamepad.cpp
)

# Button test version
add_executable(${PROJECT_NAME}-button-test
    src/button_test.cpp
    src/usb_gamepad.cpp
)

# Reset tool
add_executable(${PROJECT_NAME}-reset
    src/gamepad_reset.cpp
    src/usb_gamepad.cpp
)


# Optional: Enable testing if GTest is available
find_package(GTest QUIET)
if(GTest_FOUND)
    enable_testing()
    add_subdirectory(tests)
    message(STATUS "GTest found - building tests")
else()
    message(STATUS "GTest not found - skipping tests")
endif()

find_package(PkgConfig REQUIRED)

# Find Linux input headers (should be available on most Linux systems)
find_path(LINUX_INPUT_INCLUDE_DIR linux/input.h PATHS /usr/include)