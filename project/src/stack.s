/**
 * FILE: stack.s
 *
 * DESCRIPTION:
 * RP2350 Stack Initialization (RISC-V). Provides stack pointer
 * initialization for RISC-V startup.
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
 * @brief   Initializes the stack pointer.
 *
 * @details Sets the stack pointer (sp) to the top of the RAM stack. No
 *          stack frame may be allocated before writing sp, as the write
 *          would discard it and the saved return address would be lost.
 *
 * @param   None
 * @retval  None
 */
.type Init_Stack, %function
.global Init_Stack
Init_Stack:
.Init_Stack_Set_SP:
  li    sp, STACK_TOP                                 # set sp to top of RAM stack
  ret                                                 # return to caller
