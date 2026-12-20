# Enigma Machine on the PIC16F84A

**BSCS 3-1 · Group 4 · Computer Organization and Assembly Language**

This three-rotor Enigma simulator uses a ten-state Moore controller written in PIC16F84A assembly. Set a letter with five switches and press ENTER to see the result on five LEDs. Reset to the same starting position to reverse the process.

[Download the project ZIP](https://github.com/adr1el-m/enigma/archive/refs/heads/main.zip) · [Read the report](docs/Simulation%20Report.pdf) · [Open the assembly](simulation/Enigma.asm) · [Recording guide](docs/Recording-Guide.txt)

**For presenters** · [Untimed script with camera cues](docs/Script-Only.md) · [24-minute English video script for all nine members](docs/Video-Script.md) with face-cam introductions and closings, speaker handoffs, timed demo cues and a switch-by-switch reference.

## Run the Proteus simulation

1. Extract the entire ZIP. Open [FSM_G4.DSN](simulation/FSM_G4.DSN) in Proteus ISIS. Keep [Enigma4.hex](simulation/Enigma4.hex) beside it. The firmware is already assembled.
2. If Proteus asks for a program file, double-click U1, select the extracted `Enigma4.hex` and set the clock to **4 MHz**. Press Play.
3. Release ENTER and press and release MCLR on the left to reset to AAA. Set the top switches to **00010** from left to right.
4. Press ENTER below the PIC. Look for green VALID and the bottom blue LED. Read the blue LEDs **from bottom to top** to get **10000**, the letter Q.
5. Release ENTER. Wait until the LEDs go dark, then leave ENTER low for at least 20 ms before pressing again. If you clicked the small red toggle dot, click it again to release.

| C after reset gives Q | An invalid code leaves the rotors unchanged |
|---|---|
| ![Proteus showing VALID and Q](docs/valid.png) | ![Proteus showing ERROR for 11111](docs/invalid.png) |

## Try a complete message

Reset once before each row. Press and release ENTER for each letter without resetting between letters. A is 00000 and Z is 11001. VALID distinguishes a result of A from an idle display.

| Input | Switch settings in order | Expected output |
|---|---|---|
| COAL | `00010` `01110` `00000` `01011` | QIZD |
| QIZD | `10000` `01000` `11001` `00011` | COAL |
| Invalid, then C | `11111` `00010` | ERROR, then Q |

[See all eight Proteus captures](verification/round-trip.png). The top row encodes COAL and the bottom row recovers it after reset.

## Watch all ten states

The register `STATE` at RAM address `0x14` selects the active routine. The final letter is stored at `0x10`. Changing the input switches during the display interval leaves the saved result unchanged.

![Ten-state Moore diagram](docs/states.png)

For the live debugger demo on macOS with MPLAB X v5.35 installed in its default location, run these commands from the extracted repository.

```bash
cd simulation
bash "Show States.command"
```

The helper reads the simulator's RAM and PORTB at 18 checkpoints. On other installations, run the MPLAB X MDB executable with [AllStates.txt](simulation/AllStates.txt) as its command file from the simulation directory. The breakpoints correspond to the supplied HEX. Update them if you change the program layout.

- [State verification](verification/State%20verification.txt) shows the early release, invalid code and valid input paths.
- [MPLAB X trace](verification/MPLAB%20X%20trace.txt) contains the raw debugger readings.
- [PICsim results](verification/PICsim%20results.txt) cover input combinations, timing and reset recovery.
- [Editable Word report](docs/Simulation%20Report.docx) includes the transition table, circuit, program explanation and assembly listing.

## Build the firmware

The controller was revised from assembly reconstructed from the group's prototype HEX. The tested build used gpasm 1.5.2 with `p16f84a.inc` available on the include path. From the simulation folder, run `gpasm -o Enigma4.hex Enigma.asm`. The supplied build uses 405 of 1,024 program words. The results above are from simulation.
