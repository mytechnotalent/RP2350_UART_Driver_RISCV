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
