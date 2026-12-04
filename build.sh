#!/bin/bash

#
# FILE: build.sh
#
# DESCRIPTION:
# Build script for RP2350 RISC-V Blink.
#
# BRIEF:
# Automates the process of assembling, linking, and generating UF2 firmware.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 4, 2026
# UPDATE DATE: December 4, 2026
#

# Exit on any error
set -e

# Toolchain prefix
TOOLCHAIN_PREFIX=/usr/local/bin/riscv64-unknown-elf

# Change to project directory
cd "$(dirname "$0")/project"

echo "Building..."

# Assemble source files
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/vector_table.s -o vector_table.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/reset_handler.s -o reset_handler.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/stack.s -o stack.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/xosc.s -o xosc.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/reset.s -o reset.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/coprocessor.s -o coprocessor.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/gpio.s -o gpio.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/delay.s -o delay.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/main.s -o main.o
$TOOLCHAIN_PREFIX-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/image_def.s -o image_def.o

# Link object files
$TOOLCHAIN_PREFIX-ld -g -m elf32lriscv -T src/linker.ld vector_table.o reset_handler.o stack.o xosc.o reset.o coprocessor.o gpio.o delay.o main.o image_def.o -o blink.elf

# Create raw binary from ELF
$TOOLCHAIN_PREFIX-objcopy -O binary blink.elf blink.bin

# Create UF2 image for RP2350
# -b 0x10000000 : base address
# -f 0xe48bff5a : RP2350 RISC-V family ID
python3 ../uf2conv.py -b 0x10000000 -f 0xe48bff5a -o blink.uf2 blink.bin

echo ""
echo "================================="
echo "SUCCESS! Created blink.uf2"
echo "================================="
echo ""
echo "To flash via UF2:"
echo "  1. Hold BOOTSEL button"
echo "  2. Plug in USB"
echo "  3. Copy blink.uf2 to RP2350 drive"
echo ""
echo "To flash via OpenOCD (debug probe):"
echo "  openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c \"adapter speed 5000\" -c \"program blink.elf verify reset exit\""
echo ""
