/**
 * FILE: gpio.s
 *
 * DESCRIPTION:
 * RP2350 GPIO Functions (RISC-V). Provides GPIO configuration, set and
 * clear function placeholders.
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
 * @brief   Configures a GPIO pin as a general purpose output.
 *
 * @details Placeholder for future SIO GPIO support.
 *
 * @param   a0  pad register offset
 * @param   a1  control register offset
 * @param   a2  GPIO number
 * @retval  None
 */
.type GPIO_Config, %function
.global GPIO_Config
GPIO_Config:
.GPIO_Config_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.GPIO_Config_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   Sets a GPIO output pin high.
 *
 * @details Placeholder for future SIO GPIO support.
 *
 * @param   a0  GPIO number
 * @retval  None
 */
.type GPIO_Set, %function
.global GPIO_Set
GPIO_Set:
.GPIO_Set_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.GPIO_Set_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   Clears a GPIO output pin low.
 *
 * @details Placeholder for future SIO GPIO support.
 *
 * @param   a0  GPIO number
 * @retval  None
 */
.type GPIO_Clear, %function
.global GPIO_Clear
GPIO_Clear:
.GPIO_Clear_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.GPIO_Clear_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
