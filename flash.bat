@echo off
REM ==============================================================================
REM FILE: flash.bat
REM
REM DESCRIPTION:
REM Flash script for RP2350 RISC-V.
REM
REM BRIEF:
REM Rescue-resets the chip to the bootrom, then programs uart.elf via OpenOCD.
REM The rescue step is required when the chip is already running RISC-V
REM firmware: the default rp2350.cfg only defines ARM Cortex-M33 targets,
REM which cannot examine Hazard3 cores. After the rescue reset the cores
REM stop in the bootrom, the ARM targets examine successfully, and the
REM flash programming (which runs on the ARM debug infrastructure) works.
REM From the ARM bootrom state the rescue step is harmless.
REM ==============================================================================

REM Flash firmware via OpenOCD
openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000" -c "init" -c "poll off" -c "rp2350.dap apreg 0x80000 0 0x80000000" -c "rp2350.dap apreg 0x80000 0 0" -c "dap init" -c "poll on" -c "init" -c "program project/uart.elf verify reset exit"
echo Flash done - look for Verified OK above. A core1 DP error during reset is expected (core1 is a RISC-V core).
