/**
 * FILE: xosc.s
 *
 * DESCRIPTION:
 * RP2350 External Crystal Oscillator (XOSC) Functions (RISC-V). Provides
 * functions to initialize the external crystal oscillator and enable the
 * XOSC peripheral clock.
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
 * @brief   Initializes the XOSC and waits until it is stable.
 *
 * @details Configures the startup delay and the 1-15 MHz frequency range
 *          of the external crystal oscillator (the board crystal is
 *          12 MHz), then waits for the STABLE bit in XOSC_STATUS.
 *
 * @param   None
 * @retval  None
 */
.type Init_XOSC, %function
.global Init_XOSC
Init_XOSC:
.Init_XOSC_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.Init_XOSC_Set_XOSC_STARTUP:
  li    t0, XOSC_STARTUP                              # load XOSC_STARTUP address
  li    t1, 0x00C4                                    # load 50000 cycle startup delay
  sw    t1, 0(t0)                                     # store value into XOSC_STARTUP register
.Init_XOSC_Set_XOSC_CTRL:
  li    t0, XOSC_CTRL                                 # load XOSC_CTRL address
  li    t1, 0x00FABAA0                                # load 1-15 MHz frequency range value
  sw    t1, 0(t0)                                     # store value into XOSC_CTRL register
.Init_XOSC_Set_XOSC_STATUS:
  li    t0, XOSC_STATUS                               # load XOSC_STATUS address
.Init_XOSC_Wait_Stable:
  lw    t1, 0(t0)                                     # load value inside XOSC_STATUS register
  bgez  t1, .Init_XOSC_Wait_Stable                    # branch until stable
.Init_XOSC_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   Enables the XOSC peripheral clock.
 *
 * @details Sets the ENABLE bit and the peripheral clock AUXSRC field to
 *          XOSC_CLKSRC in CLK_PERI_CTRL.
 *
 * @param   None
 * @retval  None
 */
.type Enable_XOSC_Peri_Clock, %function
.global Enable_XOSC_Peri_Clock
Enable_XOSC_Peri_Clock:
.Enable_XOSC_Peri_Clock_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.Enable_XOSC_Peri_Clock_Set_CLK_PERI_CTRL:
  li    t0, CLK_PERI_CTRL                             # load CLK_PERI_CTRL address
  lw    t1, 0(t0)                                     # load value inside CLK_PERI_CTRL register
  li    t2, (1<<11)                                   # load ENABLE bit mask
  or    t1, t1, t2                                    # set the ENABLE bit
  ori   t1, t1, 128                                   # set the AUXSRC field to XOSC_CLKSRC
  sw    t1, 0(t0)                                     # store value into CLK_PERI_CTRL register
.Enable_XOSC_Peri_Clock_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   Sets clk_sys to the 12 MHz XOSC clock (clk_ref).
 *
 * @details Switches clk_sys to clk_ref (glitchless), switches
 *          clk_ref to XOSC directly (SRC=2, glitchless), and sets
 *          the clk_sys divisor to 1. The CPU therefore always
 *          runs at 12 MHz regardless of boot path (normal boot
 *          leaves clk_sys on PLL_USB at 48 MHz on ARM; rescue
 *          boot leaves it on the reference clock).
 *
 * @param   None
 * @retval  None
 */
.type Init_SYS_Clock, %function
.global Init_SYS_Clock
Init_SYS_Clock:
.Init_SYS_Clock_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.Init_SYS_Clock_Switch_Sys_To_Ref:
  li    t0, CLK_SYS_CTRL                              # load CLK_SYS_CTRL address
  lw    t1, 0(t0)                                     # load value inside CLK_SYS_CTRL register
  li    t2, ~1                                        # load mask to clear SRC bit
  and   t1, t1, t2                                    # clear SRC (select clk_ref)
  sw    t1, 0(t0)                                     # store value into CLK_SYS_CTRL register
  li    t0, CLK_SYS_SELECTED                          # load CLK_SYS_SELECTED address
.Init_SYS_Clock_Wait_Sys_Ref:
  lw    t1, 0(t0)                                     # load value inside CLK_SYS_SELECTED register
  andi  t1, t1, 1                                     # test the clk_ref selected bit
  beqz  t1, .Init_SYS_Clock_Wait_Sys_Ref              # branch until clk_ref is selected
.Init_SYS_Clock_Switch_Ref_To_XOSC:
  li    t0, CLK_REF_CTRL                              # load CLK_REF_CTRL address
  lw    t1, 0(t0)                                     # load value inside CLK_REF_CTRL register
  li    t2, ~3                                        # load mask to clear SRC field
  and   t1, t1, t2                                    # clear SRC field
  ori   t1, t1, 2                                     # select XOSC_CLKSRC directly as clk_ref
  sw    t1, 0(t0)                                     # store value into CLK_REF_CTRL register
  li    t0, CLK_REF_SELECTED                          # load CLK_REF_SELECTED address
.Init_SYS_Clock_Wait_Ref_XOSC:
  lw    t1, 0(t0)                                     # load value inside CLK_REF_SELECTED register
  andi  t1, t1, 4                                     # test the XOSC selected bit
  beqz  t1, .Init_SYS_Clock_Wait_Ref_XOSC             # branch until XOSC is selected
.Init_SYS_Clock_Set_Div:
  li    t0, CLK_SYS_DIV                               # load CLK_SYS_DIV address
  li    t1, 0x00010000                                # divisor integer part 1, fraction 0
  sw    t1, 0(t0)                                     # store value into CLK_SYS_DIV register
.Init_SYS_Clock_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
