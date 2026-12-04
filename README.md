## FREE Embedded Hacking Course [HERE](https://github.com/mytechnotalent/Embedded-Hacking)
### VIDEO PROMO [HERE](https://www.youtube.com/watch?v=aD7X9sXirF8)

<br>

# RP2350 UART Driver RISC-V
An RP2350 UART driver written entirely in RISC-V Assembler.

<br>

# Install RISC-V Toolchain (Windows / RP2350 Hazard3)
Official Raspberry Pi guidance for RP2350 RISC-V points to pico-sdk-tools prebuilt releases.

## Official References
- RP2350 RISC-V quick start in pico-sdk: [HERE](https://github.com/raspberrypi/pico-sdk#risc-v-support-on-rp2350)
- Tool downloads (official): [HERE](https://github.com/raspberrypi/pico-sdk-tools/releases/tag/v2.0.0-5)

## Install (PowerShell)
```powershell
$url = "https://github.com/raspberrypi/pico-sdk-tools/releases/download/v2.0.0-5/riscv-toolchain-14-x64-win.zip"
$zipPath = "$env:TEMP\riscv-toolchain-14-x64-win.zip"
$dest = "$HOME\riscv-toolchain-14"

Invoke-WebRequest -Uri $url -OutFile $zipPath
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Expand-Archive -LiteralPath $zipPath -DestinationPath $dest -Force
Get-ChildItem -Path $dest | Select-Object Name
```

## Add Toolchain To User PATH (PowerShell)
```powershell
$toolBin = "$HOME\riscv-toolchain-14\bin"
$currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($currentUserPath -notlike "*$toolBin*") {
  [Environment]::SetEnvironmentVariable("Path", "$currentUserPath;$toolBin", "User")
}
```

Close and reopen your terminal after updating PATH.

## Verify Toolchain
```powershell
riscv32-unknown-elf-as --version
riscv32-unknown-elf-ld --version
riscv32-unknown-elf-objcopy --version
```

## Build This Project
Windows:
```powershell
.\build.bat
```

macOS / Linux:
```bash
./build.sh
```

If your toolchain uses a different prefix, pass it explicitly:
```powershell
.\build.bat riscv-none-elf
```

## UART Terminal Setup (PuTTY)
- Speed: 115200
- Data bits: 8
- Stop bits: 1
- Parity: None
- Flow control: None

## UART Wiring (Pico 2 Target)
- GP0 = UART0 TX (target output)
- GP1 = UART0 RX (target input)
- GND must be common between target and USB-UART adapter/debug probe
- Cross wiring is required: adapter TX -> GP1, adapter RX -> GP0

<br>

# Build
Windows:
```
.\build.bat
```

macOS / Linux:
```
./build.sh
```

## Optional Toolchain Prefix Override
```
.\build.bat riscv-none-elf
```

<br>

# Clean
Windows:
```
.\clean.bat
```

macOS / Linux:
```
./clean.sh
```

<br>

# Flash
Windows:
```
.\flash.bat
```

macOS / Linux:
```
./flash.sh
```

Or via UF2:
1. Hold BOOTSEL button
2. Plug in USB
3. Copy project/uart.uf2 to RP2350 drive

<br>

# main.s Code
```
/**
 * FILE: main.s
 *
 * DESCRIPTION:
 * RP2350 Bare-Metal UART Main Application (RISC-V). Main application entry
 * point for the RP2350 RISC-V UART driver. Contains the main loop that
 * echoes UART input to output.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 2, 2025
 * UPDATE DATE: December 4, 2026
 */

.include "constants.s"

/**
 * Initialize the .text section.
 * The .text section contains executable code.
 */
.section .text                                        # code section
.align 2                                              # align to 4-byte boundary

/**
 * @brief  Entry point for initialization and setup of specific functions.
 *
 *         This function is the entry point for initializing and setting up
 *         specific functions. It enters the main loop that echoes UART
 *         input to output.
 *
 * @param  None
 * @retval None
 */
.type main, %function
.global main
main:
  li    s11, 0                                        # clear CR flag (s11 is not clobbered by UART0_In/UART0_Out)
.Loop:
  call  Loop                                          # call function

/**
 * @brief   Infinite loop function.
 *
 * @details This function implements an infinite loop that reads a byte from
 *          UART0 and writes it back to UART0, echoing input to output.
 *          Backspace (0x08) and DEL (0x7F) are not echoed directly; instead
 *          the erase sequence BS, space, BS is sent so the terminal removes
 *          the last character from the display. CR (0x0D) and LF (0x0A) are
 *          echoed as CRLF so the terminal moves to a new line; an LF that
 *          immediately follows a CR is swallowed so a CRLF pair produces a
 *          single line break. The previous-byte-was-CR state is kept in s11.
 *
 * @param   None
 * @retval  None
 */
.type Loop, %function
.global Loop
Loop:
  call  UART0_In                                      # call function, byte in a0
.Loop_Check_CR_Pair:
  beqz  s11, .Loop_Check_Backspace                    # branch if no pending CR
  li    t0, 10                                        # load LF value
  bne   a0, t0, .Loop_Clear_CR_Flag                   # branch if not the LF half of a CRLF pair
  li    s11, 0                                        # clear CR flag
  j     Loop                                          # swallow LF, CRLF already sent for the CR
.Loop_Clear_CR_Flag:
  li    s11, 0                                        # clear CR flag
.Loop_Check_Backspace:
  li    t0, 8                                         # load BS value
  beq   a0, t0, .Loop_Erase_Char                      # branch if BS
  li    t0, 127                                       # load DEL value
  beq   a0, t0, .Loop_Erase_Char                      # branch if DEL (sent by most terminals for Backspace)
  li    t0, 13                                        # load CR value
  beq   a0, t0, .Loop_Output_CR                       # branch if CR (sent by terminals for Enter)
  li    t0, 10                                        # load LF value
  beq   a0, t0, .Loop_Output_LF                       # branch if LF on its own
  call  UART0_Out                                     # call function
  j     Loop                                          # branch to echo again forever
.Loop_Output_CR:
  li    s11, 1                                        # set CR flag so a following LF is swallowed
  j     .Loop_Send_CRLF                               # branch to send CRLF
.Loop_Output_LF:
  li    s11, 0                                        # clear CR flag
.Loop_Send_CRLF:
  li    a0, 13                                        # load CR
  call  UART0_Out                                     # call function
  li    a0, 10                                        # load LF
  call  UART0_Out                                     # call function
  j     Loop                                          # branch to echo again forever
.Loop_Erase_Char:
  li    a0, 8                                         # load BS
  call  UART0_Out                                     # call function
  li    a0, 32                                        # load space
  call  UART0_Out                                     # call function
  li    a0, 8                                         # load BS
  call  UART0_Out                                     # call function
  j     Loop                                          # branch to echo again forever

/**
 * Test data and constants.
 * The .rodata section is used for constants and static data.
 */
.section .rodata                                      # read-only data section

/**
 * Initialized global data.
 * The .data section is used for initialized global or static variables.
 */
.section .data                                        # data section

/**
 * Uninitialized global data.
 * The .bss section is used for uninitialized global or static variables.
 */
.section .bss                                         # BSS section
```

<br>

# License
[Apache License 2.0](https://github.com/mytechnotalent/RP2350_UART_Driver_RISCV/blob/main/LICENSE)
