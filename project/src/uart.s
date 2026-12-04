/**
 * FILE: uart.s
 *
 * DESCRIPTION:
 * RP2350 UART Functions (RISC-V). Provides UART initialization, transmit
 * and receive functions for UART0 on the RP2350.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 27, 2025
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
 * @brief   Releases UART0 from reset and waits until it is ready.
 *
 * @details Clears the UART0 reset bit in RESETS_RESET and polls the
 *          corresponding bit in RESETS_RESET_DONE until the UART0 block is
 *          no longer in reset. This ensures the UART registers are
 *          accessible before configuring the peripheral.
 *
 * @param   None
 * @retval  None
 */
.type UART_Release_Reset, %function
.global UART_Release_Reset
UART_Release_Reset:
.UART_Release_Reset_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.UART_Release_Reset_Set_RESETS_RESET:
  li    t0, RESETS_RESET                              # load RESETS_RESET address
  lw    t1, 0(t0)                                     # load value inside RESETS_RESET register
  li    t2, (1<<26)                                   # load UART0 reset bit mask
  not   t2, t2                                        # invert mask
  and   t1, t1, t2                                    # clear the UART0 reset bit
  sw    t1, 0(t0)                                     # store value into RESETS_RESET register
.UART_Release_Reset_Set_RESETS_RESET_DONE:
  li    t0, RESETS_RESET_DONE                         # load RESETS_RESET_DONE address
.UART_Release_Reset_Wait_Done:
  lw    t1, 0(t0)                                     # load value inside RESETS_RESET_DONE register
  li    t2, (1<<26)                                   # load UART0 reset done mask
  and   t1, t1, t2                                    # test the UART0 reset done bit
  beqz  t1, .UART_Release_Reset_Wait_Done             # branch until reset is done
.UART_Release_Reset_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   Initializes UART0 (pins, baud divisors, line control and enable).
 *
 * @details Configures IO_BANK0 pins 0 (TX) and 1 (RX) to the UART function
 *          and programs the corresponding pad controls in PADS_BANK0. It
 *          programs the integer and fractional baud divisors (UARTIBRD and
 *          UARTFBRD), configures UARTLCR_H for 8-bit transfers with FIFOs
 *          enabled, and enables the UART (UARTCR: UARTEN + TXE + RXE). The
 *          selected divisors (IBRD = 6, FBRD = 33) are chosen to match the
 *          expected peripheral clock; if the UART peripheral clock differs,
 *          adjust these values accordingly.
 *
 * @param   None
 * @retval  None
 */
.type UART_Init, %function
.global UART_Init
UART_Init:
.UART_Init_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.UART_Init_Set_IO_BANK0:
  li    t0, IO_BANK0_BASE                             # load IO_BANK0 base address
  li    t1, 2                                         # load UART function select value
  sw    t1, 0x04(t0)                                  # store value into GPIO0_CTRL register
  sw    t1, 0x0C(t0)                                  # store value into GPIO1_CTRL register
.UART_Init_Set_PADS_BANK0:
  li    t0, PADS_BANK0_BASE                           # load PADS_BANK0 base address
  li    t1, 0x04                                      # load TX pad configuration value
  sw    t1, 0x04(t0)                                  # store value into GPIO0 pad register
  li    t1, 0x40                                      # load RX pad configuration value
  sw    t1, 0x08(t0)                                  # store value into GPIO1 pad register
.UART_Init_Set_Baud:
  li    t0, UART0_BASE                                # load UART0 base address
  li    t1, 0                                         # load UART disable value
  sw    t1, 0x30(t0)                                  # store value into UARTCR register
  li    t1, 6                                         # load integer baud divisor
  sw    t1, 0x24(t0)                                  # store value into UARTIBRD register
  li    t1, 33                                        # load fractional baud divisor
  sw    t1, 0x28(t0)                                  # store value into UARTFBRD register
.UART_Init_Set_UARTLCR_H:
  li    t1, 0x70                                      # load FIFO enable and 8-bit value
  sw    t1, 0x2C(t0)                                  # store value into UARTLCR_H register
.UART_Init_Enable:
  li    t1, ((3<<8) | 1)                              # load UARTEN, TXE and RXE value
  sw    t1, 0x30(t0)                                  # store value into UARTCR register
.UART_Init_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   UART0 transmit (blocking).
 *
 * @details Waits for the TX FIFO to be not full, then writes the lowest
 *          8 bits of a0 to UART0.
 *
 * @param   a0  byte to transmit (lower 8 bits used)
 * @retval  None
 */
.type UART0_Out, %function
.global UART0_Out
UART0_Out:
.UART0_Out_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.UART0_Out_Set_UART0_BASE:
  li    t0, UART0_BASE                                # load UART0 base address
.UART0_Out_Wait_Not_Full:
  lw    t1, 0x18(t0)                                  # load value inside UARTFR register
  andi  t1, t1, 32                                    # test the TXFF bit
  bnez  t1, .UART0_Out_Wait_Not_Full                  # branch until TX FIFO is not full
.UART0_Out_Write:
  andi  a0, a0, 0xFF                                  # keep lower 8 bits only
  sw    a0, 0x00(t0)                                  # store value into UARTDR register
.UART0_Out_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   UART0 receive (blocking).
 *
 * @details Waits for the RX FIFO to be not empty, then reads a byte from
 *          UART0 into a0.
 *
 * @param   None
 * @retval  a0  received byte (lower 8 bits valid)
 */
.type UART0_In, %function
.global UART0_In
UART0_In:
.UART0_In_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.UART0_In_Set_UART0_BASE:
  li    t0, UART0_BASE                                # load UART0 base address
.UART0_In_Wait_Not_Empty:
  lw    t1, 0x18(t0)                                  # load value inside UARTFR register
  andi  t1, t1, 16                                    # test the RXFE bit
  bnez  t1, .UART0_In_Wait_Not_Empty                  # branch until RX FIFO is not empty
.UART0_In_Read:
  lw    a0, 0x00(t0)                                  # load value inside UARTDR register
  andi  a0, a0, 0xFF                                  # keep lower 8 bits only
.UART0_In_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
