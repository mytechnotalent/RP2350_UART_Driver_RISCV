/**
 * FILE: vector_table.s
 *
 * DESCRIPTION:
 * RP2350 Vector Table Placeholder (RISC-V). Defines a compatibility vector
 * section so the linker layout remains identical to the ARM project
 * structure.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 27, 2025
 * UPDATE DATE: December 4, 2026
 */

.include "constants.s"

/**
 * Initialize the .vectors section. The .vectors section contains the vector
 * table.
 */
.section .vectors, "ax"                               # vector table section
.align 2                                              # align to 4-byte boundary

/**
 * The RP2350 vector table placeholder.
 */
.type _vectors, %object                               # object type
.global _vectors                                      # export vector table
_vectors:
  .word Reset_Handler                                 # reset handler address placeholder
  .word Default_Trap_Handler                          # default trap handler placeholder
