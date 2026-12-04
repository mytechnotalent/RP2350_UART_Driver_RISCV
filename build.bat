@echo off
setlocal
REM ==============================================================================
REM FILE: build.bat
REM
REM DESCRIPTION:
REM Build script for RP2350 RISC-V.
REM
REM BRIEF:
REM Automates the process of assembling, linking, and generating UF2 firmware.
REM
REM AUTHOR: Kevin Thomas
REM CREATION DATE: October 5, 2025
REM UPDATE DATE: December 4, 2026
REM ==============================================================================

REM Print building message
echo Building...

REM Change to project directory
cd project

REM Set toolchain prefix
set TOOLCHAIN_PREFIX=riscv32-unknown-elf
if not "%1"=="" set TOOLCHAIN_PREFIX=%1

REM Auto-detect local toolchain path when not already on PATH
where %TOOLCHAIN_PREFIX%-as >nul 2>nul
if errorlevel 1 (
    if defined RISCV_TOOLCHAIN_BIN (
        if exist "%RISCV_TOOLCHAIN_BIN%\%TOOLCHAIN_PREFIX%-as.exe" set "PATH=%RISCV_TOOLCHAIN_BIN%;%PATH%"
    )
)
where %TOOLCHAIN_PREFIX%-as >nul 2>nul
if errorlevel 1 (
    if exist "%USERPROFILE%\OneDrive\Documents\riscv-toolchain-14\bin\%TOOLCHAIN_PREFIX%-as.exe" set "PATH=%USERPROFILE%\OneDrive\Documents\riscv-toolchain-14\bin;%PATH%"
)
where %TOOLCHAIN_PREFIX%-as >nul 2>nul
if errorlevel 1 (
    if exist "%USERPROFILE%\Documents\riscv-toolchain-14\bin\%TOOLCHAIN_PREFIX%-as.exe" set "PATH=%USERPROFILE%\Documents\riscv-toolchain-14\bin;%PATH%"
)
where %TOOLCHAIN_PREFIX%-as >nul 2>nul
if errorlevel 1 (
    echo.
    echo ERROR: %TOOLCHAIN_PREFIX%-as not found.
    echo Set RISCV_TOOLCHAIN_BIN or install toolchain under:
    echo   %USERPROFILE%\OneDrive\Documents\riscv-toolchain-14\bin
    echo   %USERPROFILE%\Documents\riscv-toolchain-14\bin
    echo.
    goto error
)

REM Assemble source files
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/vector_table.s -o vector_table.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/reset_handler.s -o reset_handler.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/stack.s -o stack.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/xosc.s -o xosc.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/reset.s -o reset.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/coprocessor.s -o coprocessor.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/uart.s -o uart_module.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/gpio.s -o gpio.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/delay.s -o delay.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/main.s -o main.o
if errorlevel 1 goto error
%TOOLCHAIN_PREFIX%-as -g -march=rv32imac_zicsr -mabi=ilp32 -I src src/image_def.s -o image_def.o
if errorlevel 1 goto error

REM Link object files
%TOOLCHAIN_PREFIX%-ld -g -T src/linker.ld vector_table.o reset_handler.o stack.o xosc.o reset.o coprocessor.o uart_module.o gpio.o delay.o main.o image_def.o -o uart.elf
if errorlevel 1 goto error

REM Create raw binary from ELF
%TOOLCHAIN_PREFIX%-objcopy -O binary uart.elf uart.bin
if errorlevel 1 goto error

REM Create UF2 image for RP2350
python ..\uf2conv.py -b 0x10000000 -f 0xe48bff5a -o uart.uf2 uart.bin
if errorlevel 1 goto error

REM Print success message and flashing instructions
echo.
echo =================================
echo SUCCESS! Created uart.uf2
echo =================================
echo.
echo To flash via UF2:
echo   1. Hold BOOTSEL button
echo   2. Plug in USB
echo   3. Copy project\uart.uf2 to RP2350 drive
echo.
echo To flash via OpenOCD (debug probe):
echo   .\flash.bat
echo.
echo Optional explicit toolchain prefix:
echo   .\build.bat riscv-none-elf
echo.
goto end

REM Error handling
:error
echo.
echo BUILD FAILED!
echo.
:end
cd ..
endlocal
