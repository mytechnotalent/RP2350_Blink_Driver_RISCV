## FREE Embedded Hacking Course [HERE](https://github.com/mytechnotalent/Embedded-Hacking)
### VIDEO PROMO [HERE](https://www.youtube.com/watch?v=aD7X9sXirF8)

<br>

# RP2350 Blink Driver RISC-V
An RP2350 Blink driver written entirely in RISC-V Assembler.

<br>

# Install RISC-V Toolchain (Windows / RP2350 Hazard3)
Official Raspberry Pi guidance for RP2350 RISC-V points to pico-sdk-tools prebuilt releases.

## Official References
- RP2350 RISC-V quick start in pico-sdk: [HERE](https://github.com/raspberrypi/pico-sdk#risc-v-support-on-rp2350)
- Tool downloads (official): [HERE](https://github.com/raspberrypi/pico-sdk-tools/releases/tag/v2.0.0-5)

## Install (PowerShell)
```powershell
$url = "https://github.com/raspberrypi/pico-sdk-tools/releases/download/v2.0.0-5/riscv-toolchain-14-x64-win.zip"
$zipPath = "$env:TEMP\riscv-toolchain-14-x64-win.zip"
$dest = "$HOME\riscv-toolchain-14"

Invoke-WebRequest -Uri $url -OutFile $zipPath
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Expand-Archive -LiteralPath $zipPath -DestinationPath $dest -Force
Get-ChildItem -Path $dest | Select-Object Name
```

## Add Toolchain To User PATH (PowerShell)
```powershell
$toolBin = "$HOME\riscv-toolchain-14\bin"
$currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($currentUserPath -notlike "*$toolBin*") {
  [Environment]::SetEnvironmentVariable("Path", "$currentUserPath;$toolBin", "User")
}
```

Close and reopen your terminal after updating PATH.

## Verify Toolchain
```powershell
riscv32-unknown-elf-as --version
riscv32-unknown-elf-ld --version
riscv32-unknown-elf-objcopy --version
```

## Build This Project (Windows)
```powershell
.\build.bat
```

If your toolchain uses a different prefix, pass it explicitly:
```powershell
.\build.bat riscv-none-elf
```

## Build This Project (macOS / Linux)
```bash
./build.sh
```

## LED Wiring (Pico 2 Target)
- GP16 (Pin 21) → 330 Ω resistor → LED anode
- LED cathode → GND (Pin 23)

<br>

# Build
On Windows:
```
.\build.bat
```

On macOS / Linux:
```
./build.sh
```

Source files live in `project/src` and build artifacts are generated in `project`.

## Optional Toolchain Prefix Override
```
.\build.bat riscv-none-elf
```

<br>

# Clean
On Windows:
```
.\clean.bat
```

On macOS / Linux:
```
./clean.sh
```

<br>

# Flash
On Windows:
```
.\flash.bat
```

On macOS / Linux:
```
./flash.sh
```

Or via UF2:
1. Hold BOOTSEL button
2. Plug in USB
3. Copy project/blink.uf2 to RP2350 drive

<br>

# main.s Code
```
/**
 * FILE: main.s
 *
 * DESCRIPTION:
 * RP2350 Bare-Metal Blink Main Application (RISC-V). Main application entry
 * point for the RP2350 RISC-V blink driver. Contains the main loop that
 * toggles GPIO16 to blink an LED.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 2, 2025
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
 * @brief  Entry point for initialization and setup of specific functions.
 *
 *         This function is the entry point for initializing and setting up
 *         specific functions. It configures GPIO16 and then enters a loop
 *         for further execution.
 *
 * @param  None
 * @retval None
 */
.type main, %function
.global main
main:
.GPIO16_Config:
  li    a0, PADS_BANK0_GPIO16_OFFSET                  # load GPIO16 pad offset
  li    a1, IO_BANK0_GPIO16_CTRL_OFFSET               # load GPIO16 control offset
  li    a2, 16                                        # GPIO16
  call  GPIO_Config                                   # call function
.Loop:
  call  Loop                                          # call function

/**
 * @brief   Infinite loop function.
 *
 * @details This function implements an infinite loop that sets and clears
 *          GPIO16 with a 500 ms delay between each state, blinking the LED.
 *
 * @param   None
 * @retval  None
 */
.type Loop, %function
.global Loop
Loop:
  li    a0, 16                                        # GPIO16
  call  GPIO_Set                                      # call function
  li    a0, 500                                       # load 500 ms into a0
  call  Delay_MS                                      # call function
  li    a0, 16                                        # GPIO16
  call  GPIO_Clear                                    # call function
  li    a0, 500                                       # load 500 ms into a0
  call  Delay_MS                                      # call function
  j     Loop                                          # jump to toggle again forever

/**
 * Test data and constants.
 * The .rodata section is used for constants and static data.
 */
.section .rodata                                      # read-only data section

/**
 * Initialized global data.
 * The .data section is used for initialized global or static variables.
 */
.section .data                                        # data section

/**
 * Uninitialized global data.
 * The .bss section is used for uninitialized global or static variables.
 */
.section .bss                                         # BSS section
```

<br>

# License
[Apache License 2.0](https://github.com/mytechnotalent/RP2350_Blink_Driver_RISCV/blob/main/LICENSE)
