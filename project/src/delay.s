/**
 * FILE: delay.s
 *
 * DESCRIPTION:
 * RP2350 Delay Functions (RISC-V). Provides a millisecond delay function
 * based on the 12 MHz system clock (clk_sys).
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
 * @brief   Millisecond delay.
 *
 * @details The number of milliseconds is passed in a0. The loop count is
 *          milliseconds * 6000 based on the 12 MHz system clock (clk_sys:
 *          XOSC via Init_SYS_Clock) at 2 cycles per loop iteration
 *          (addi + bnez)
 *          on the Hazard3 core.
 *
 * @param   a0  number of milliseconds to wait
 * @retval  None
 */
.type Delay_MS, %function
.global Delay_MS
Delay_MS:
.Delay_MS_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.Delay_MS_Check:
  blez  a0, .Delay_MS_Pop_Registers                   # branch if less or equal to 0
.Delay_MS_Setup:
  li    t0, 6000                                      # load loops per millisecond
  mul   t1, a0, t0                                    # loop count = milliseconds * 6000
.Delay_MS_Loop:
  addi  t1, t1, -1                                    # decrement counter
  bnez  t1, .Delay_MS_Loop                            # branch until zero
.Delay_MS_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
