/**
 * FILE: reset.s
 *
 * DESCRIPTION:
 * RP2350 Reset Controller Functions (RISC-V). Provides functions to
 * initialize subsystems by clearing their reset bits in the Reset
 * controller.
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
 * @brief   Initializes the IO_BANK0 subsystem.
 *
 * @details Clears the IO_BANK0 and PADS_BANK0 reset bits in RESETS_RESET
 *          and waits for the corresponding done bits in RESETS_RESET_DONE.
 *
 * @param   None
 * @retval  None
 */
.type Init_Subsystem, %function
.global Init_Subsystem
Init_Subsystem:
.Init_Subsystem_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.Init_Subsystem_Set_RESETS_RESET:
  li    t0, RESETS_RESET                              # load RESETS_RESET address
  lw    t1, 0(t0)                                     # load value inside RESETS_RESET register
  li    t2, (1<<6)                                    # load IO_BANK0 reset bit mask
  not   t2, t2                                        # invert mask
  and   t1, t1, t2                                    # clear the IO_BANK0 reset bit
  li    t2, (1<<9)                                    # load PADS_BANK0 reset bit mask
  not   t2, t2                                        # invert mask
  and   t1, t1, t2                                    # clear the PADS_BANK0 reset bit
  sw    t1, 0(t0)                                     # store value into RESETS_RESET register
.Init_Subsystem_Set_RESETS_RESET_DONE:
  li    t0, RESETS_RESET_DONE                         # load RESETS_RESET_DONE address
.Init_Subsystem_Wait_Done:
  lw    t1, 0(t0)                                     # load value inside RESETS_RESET_DONE register
  andi  t2, t1, (1<<6)                                # test the IO_BANK0 reset done bit
  beqz  t2, .Init_Subsystem_Wait_Done                 # branch until reset is done
  andi  t2, t1, (1<<9)                                # test the PADS_BANK0 reset done bit
  beqz  t2, .Init_Subsystem_Wait_Done                 # branch until reset is done
.Init_Subsystem_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
