#!/bin/bash

#
# FILE: build.sh
#
# DESCRIPTION:
# Build script for RP2350 RISC-V.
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

# Change to project directory
cd "$(dirname "$0")/project"

echo "Building..."

# Assemble source files
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/vector_table.s -o vector_table.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/reset_handler.s -o reset_handler.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/stack.s -o stack.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/xosc.s -o xosc.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/reset.s -o reset.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/coprocessor.s -o coprocessor.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/uart.s -o uart_module.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/gpio.s -o gpio.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/delay.s -o delay.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/main.s -o main.o
riscv64-unknown-elf-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/image_def.s -o image_def.o

# Link object files
riscv64-unknown-elf-ld -g -m elf32lriscv -T src/linker.ld vector_table.o reset_handler.o stack.o xosc.o reset.o coprocessor.o uart_module.o gpio.o delay.o main.o image_def.o -o uart.elf

# Create raw binary from ELF
riscv64-unknown-elf-objcopy -O binary uart.elf uart.bin

# Create UF2 image for RP2350
# -b 0x10000000 : base address
# -f 0xe48bff5a : RP2350 RISC-V family ID
python3 ../uf2conv.py -b 0x10000000 -f 0xe48bff5a -o uart.uf2 uart.bin

echo ""
echo "================================="
echo "SUCCESS! Created uart.uf2"
echo "================================="
echo ""
echo "To flash via UF2:"
echo "  1. Hold BOOTSEL button"
echo "  2. Plug in USB"
echo "  3. Copy uart.uf2 to RP2350 drive"
echo ""
echo "To flash via OpenOCD (debug probe):"
echo "  openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c \"adapter speed 5000\" -c \"program uart.elf verify reset exit\""
echo ""
