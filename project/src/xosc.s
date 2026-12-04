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
 *          of the external crystal oscillator, producing an actual 14.5 MHz
 *          clock, then waits for the STABLE bit in XOSC_STATUS.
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
