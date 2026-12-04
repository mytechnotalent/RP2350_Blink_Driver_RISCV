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
 * @details Sets the stack pointer (sp) to the top of the RAM stack. The
 *          bootrom already loads sp from the IMAGE_DEF entry-point item,
 *          so the frame is balanced before and after the write.
 *
 * @param   None
 * @retval  None
 */
.type Init_Stack, %function
.global Init_Stack
Init_Stack:
.Init_Stack_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save return address
.Init_Stack_Set_SP:
  li    sp, STACK_TOP                                 # set sp to top of RAM stack
.Init_Stack_Pop_Registers:
  lw    ra, 12(sp)                                    # restore return address
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
