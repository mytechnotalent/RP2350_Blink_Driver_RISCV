/**
 * FILE: gpio.s
 *
 * DESCRIPTION:
 * RP2350 GPIO Functions (RISC-V). Provides GPIO configuration, set and
 * clear functions using the memory-mapped SIO registers.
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
 * @details The pad register offset is passed in a0, the control register
 *          offset in a1 and the GPIO number in a2. The pad is configured
 *          with OD clear, IE set and ISO clear, FUNCSEL is set to 0x05
 *          (SIO) and output enable is driven through the SIO GPIO_OE_SET
 *          register.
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
  sw    ra, 12(sp)                                    # save return address
.GPIO_Config_Set_Pad:
  li    t0, PADS_BANK0_BASE                           # load PADS_BANK0 base address
  add   t0, t0, a0                                    # add the pad register offset
  lw    t1, 0(t0)                                     # load value inside pad register
  li    t2, ~(1<<7)                                   # load mask to clear the OD bit
  and   t1, t1, t2                                    # clear the OD bit
  ori   t1, t1, (1<<6)                                # set the IE bit
  li    t2, ~(1<<8)                                   # load mask to clear the ISO bit
  and   t1, t1, t2                                    # clear the ISO bit
  sw    t1, 0(t0)                                     # store value into pad register
.GPIO_Config_Set_CTRL:
  li    t0, IO_BANK0_BASE                             # load IO_BANK0 base address
  add   t0, t0, a1                                    # add the control register offset
  lw    t1, 0(t0)                                     # load value inside control register
  andi  t1, t1, ~0x1F                                 # clear the FUNCSEL field
  ori   t1, t1, 0x05                                  # set FUNCSEL to SIO
  sw    t1, 0(t0)                                     # store value into control register
.GPIO_Config_Enable_OE:
  li    t0, SIO_GPIO_OE_SET                           # load SIO GPIO_OE_SET address
  li    t1, 1                                         # load output enable value
  sll   t1, t1, a2                                    # shift to GPIO position
  sw    t1, 0(t0)                                     # store value into GPIO_OE_SET register
.GPIO_Config_Pop_Registers:
  lw    ra, 12(sp)                                    # restore return address
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   Sets a GPIO output pin high.
 *
 * @details The GPIO number is passed in a0. The corresponding output bit
 *          is driven high through the SIO GPIO_OUT_SET register.
 *
 * @param   a0  GPIO number
 * @retval  None
 */
.type GPIO_Set, %function
.global GPIO_Set
GPIO_Set:
.GPIO_Set_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save return address
.GPIO_Set_High:
  li    t0, SIO_GPIO_OUT_SET                          # load SIO GPIO_OUT_SET address
  li    t1, 1                                         # load output high value
  sll   t1, t1, a0                                    # shift to GPIO position
  sw    t1, 0(t0)                                     # store value into GPIO_OUT_SET register
.GPIO_Set_Pop_Registers:
  lw    ra, 12(sp)                                    # restore return address
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller

/**
 * @brief   Clears a GPIO output pin low.
 *
 * @details The GPIO number is passed in a0. The corresponding output bit
 *          is driven low through the SIO GPIO_OUT_CLR register.
 *
 * @param   a0  GPIO number
 * @retval  None
 */
.type GPIO_Clear, %function
.global GPIO_Clear
GPIO_Clear:
.GPIO_Clear_Push_Registers:
  addi  sp, sp, -16                                   # allocate stack frame
  sw    ra, 12(sp)                                    # save return address
.GPIO_Clear_Low:
  li    t0, SIO_GPIO_OUT_CLR                          # load SIO GPIO_OUT_CLR address
  li    t1, 1                                         # load bit-to-clear value (GPIO_OUT_CLR acts on 1 bits)
  sll   t1, t1, a0                                    # shift to GPIO position
  sw    t1, 0(t0)                                     # store value into GPIO_OUT_CLR register
.GPIO_Clear_Pop_Registers:
  lw    ra, 12(sp)                                    # restore return address
  addi  sp, sp, 16                                    # deallocate stack frame
  ret                                                 # return to caller
