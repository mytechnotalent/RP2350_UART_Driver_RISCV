/**
 * FILE: reset_handler.s
 *
 * DESCRIPTION:
 * RP2350 Reset Handler (RISC-V). Entry point after reset. Performs the
 * initialization sequence including stack setup, trap vector setup,
 * oscillator configuration, subsystem initialization and UART setup before
 * calling the main application.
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
 * @brief   Reset handler for the RP2350.
 *
 * @details Entry point after reset. Initializes the stack, the trap vector,
 *          the external crystal oscillator, the peripheral clock, the
 *          subsystems and UART0, enables coprocessor access, then calls
 *          main.
 *
 * @param   None
 * @retval  None
 */
.type Reset_Handler, %function
.global Reset_Handler
Reset_Handler:
.Reset_Handler_Init_Stack:
  call  Init_Stack                                    # call function
.Reset_Handler_Init_Trap_Vector:
  call  Init_Trap_Vector                              # call function
.Reset_Handler_Init_XOSC:
  call  Init_XOSC                                     # call function
.Reset_Handler_Enable_XOSC_Peri_Clock:
  call  Enable_XOSC_Peri_Clock                        # call function
.Reset_Handler_Init_SYS_Clock:
  call  Init_SYS_Clock                                # call function
.Reset_Handler_Init_Subsystem:
  call  Init_Subsystem                                # call function
.Reset_Handler_UART_Release_Reset:
  call  UART_Release_Reset                            # call function
.Reset_Handler_UART_Init:
  call  UART_Init                                     # call function
.Reset_Handler_Enable_Coprocessor:
  call  Enable_Coprocessor                            # call function
.Reset_Handler_Call_Main:
  call  main                                          # call main
.size Reset_Handler, . - Reset_Handler

/**
 * @brief   Default trap handler.
 *
 * @details Locks the core in an infinite loop when an unexpected trap
 *          occurs.
 *
 * @param   None
 * @retval  None
 */
.type Default_Trap_Handler, %function
.global Default_Trap_Handler
Default_Trap_Handler:
  j     Default_Trap_Handler                          # lock here on unexpected trap

/**
 * @brief   Initializes the trap vector.
 *
 * @details Sets mtvec to the default trap handler in direct mode.
 *
 * @param   None
 * @retval  None
 */
.type Init_Trap_Vector, %function
.global Init_Trap_Vector
Init_Trap_Vector:
.Init_Trap_Vector_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save ra
.Init_Trap_Vector_Set_MTVEC:
  la    t0, Default_Trap_Handler                      # load trap handler address
  csrw  mtvec, t0                                     # store trap handler into mtvec
.Init_Trap_Vector_Pop_Registers:
  lw    ra, 12(sp)                                    # restore ra
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
