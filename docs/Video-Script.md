# Enigma Machine on the PIC16F84A
## Group 4 · BSCS 3-1 · 24-minute English video script

**Read only the quoted lines.** Each speaker appears full screen at the beginning and end of their section. The camera time is included in the 24 minutes.

### Camera and editing plan

1. **Face cam opening · 10 seconds.** Frame yourself from the chest up, place the camera at eye level and look into the lens. Show your name and role for the first four seconds. Introduce yourself before sharing your screen.
2. **Screen recording.** Cut to the demonstration on the first screen cue. Keep your narration going. Leave the diagram, code and LEDs unobstructed. Pause long enough for viewers to read each result.
3. **Face cam closing · 12 seconds.** Return to the same framing. Look into the lens, finish your point and introduce the next presenter by name. Cut directly from your face to theirs. Mico closes the video on camera.
4. **Editing.** Record two extra seconds of silence before and after each camera clip. Trim those handles in the final edit. If you record separately, use the same eye level and audio volume across the nine clips.

| Final edit | Speaker | Screen |
|---|---|---|
| 00:00–02:00 | Harvey Buenaventura | [Title and prototype](Simulation%20Report.pdf) |
| 02:00–04:00 | Yonkan Leosala | [Moore model](states.png) and live switches |
| 04:00–07:00 | Adriel Magalona | [State diagram](states.png) with highlighted paths |
| 07:00–09:00 | Sean Andrew Nevado | [Transition table, page 3](Simulation%20Report.pdf#page=3) |
| 09:00–12:00 | Jeeros Karl Sabio | [Proteus circuit](../simulation/FSM_G4.DSN) and pins |
| 12:00–15:00 | Dean James Salvacion | [Initialization and dispatcher](../simulation/Enigma.asm#L7-L75) |
| 15:00–18:00 | Joshua De Mesa | [Rotor lookup example, page 4](Simulation%20Report.pdf#page=4) |
| 18:00–21:00 | Aaron Kerk Mendoza | [Live round trip](../verification/round-trip.png) |
| 21:00–24:00 | Mico Von Adriel Dela Rosa | [Live state verification](../simulation/Show%20States.command), reset and results |

### Before recording

- Use the same [firmware](../simulation/Enigma4.hex) throughout. Extract the whole repository. Open the DSN beside the HEX and check U1 at 4 MHz. Keep the switches, both buttons and all seven LEDs in frame. Use a large cursor. Record the live runs separately if needed.
- Producers can use the [valid](valid.png) and [invalid](invalid.png) captures to check framing. Show the live circuit whenever the script calls for a click. A red control dot toggles its button. Click again to release. Check the pin color before continuing.
- Timecodes include narration, clicks and pauses. Begin the action as the speaker describes it. Read five-bit strings digit by digit, including leading zeros. Pause on the observed result. If the output differs, stop and repeat that section from its stated starting position.
- For the diagram, use a translucent pointer or highlight overlay. For code, enable line numbers and zoom to the indicated lines. For the debugger, record the entire live run and align the commentary with the rows as they appear. The 24-minute timing is a rehearsal target.
- If recording separately, start Members 2, 5, 8 and 9 with ENTER released and a fresh reset. Inspect U1 properties with the simulation stopped. All times below refer to the combined video.

## 1 · Harvey Buenaventura · Project and objective

**00:00–00:10 · FACE CAM · Opening**

> Good day, Sir Montaril. I’m Harvey Buenaventura from Group 4, BSCS 3-1. Today we’ll show you our Enigma machine.

**00:10–00:30 · SCREEN · Show the report cover, then reveal the running circuit beside it.**

> We built this simulator in assembly language for the PIC16F84A. Watch what happens when we enter the word COAL. We’ll get four different letters, then use those letters to recover the original word.

**00:30–01:00 · SCREEN · Zoom in on the machine photo on page 1. Move to the rotor path on page 4. Trace the path out and back.**

> On the original Enigma, an operator pressed a key and a lamp lit up to indicate another letter. The signal traveled through a set of rotating wheels, called rotors, reached a reflector, and passed back through the rotors. As the wheels moved, the path of the signal changed.

**01:00–01:30 · SCREEN · Show the simulator. Point to the five switches, ENTER and the blue LEDs in that order. Keep ENTER low.**

> Here’s how we represent that process in Proteus. These five switches let us choose a letter. This button tells the PIC to accept it. The five blue lights on the right display the answer in binary. The PIC keeps track of the three rotor positions in memory.

**01:30–01:48 · SCREEN · Overlay “AAA → COAL → QIZD” and “Reset to AAA → QIZD → COAL”. Leave the two rows visible for three seconds.**

> Starting at A, A, A, we expect COAL to become Q, I, Z, D. After a reset, entering those four letters should bring us back to COAL.

**01:48–02:00 · FACE CAM · Closing and handoff to Yonkan Leosala**

> Before we try that, how do we know when the lights represent a letter? Yonkan will show us what to look for.

## 2 · Yonkan Leosala · Moore model and signals

**02:00–02:10 · FACE CAM · Opening**

> I’m Yonkan Leosala. The first thing I look for is the green light. Let me show you why it matters.

**02:10–02:30 · SCREEN · Show S0 through S7, then highlight S8 and S9. Cut to the running circuit at AAA.**

> Our Moore controller keeps the LEDs off while it waits and calculates. In Display, it shows the stored letter and lights VALID. In Reject, it lights only ERROR. Let’s try a letter.

**02:30–03:00 · SCREEN · Set 00010 from left to right. Point to the fourth switch. Keep ENTER released.**

> Read the switches from left to right. Their values are sixteen, eight, four, two, and one. We number the letters starting with zero for A. That makes B one and C two. I’ll turn on just the fourth switch. Notice that the output is still blank.

**03:00–03:30 · SCREEN · Press ENTER and keep it high. Wait for green VALID and the bottom blue LED. Change the rightmost switch to 1, then restore it to 0 while still holding ENTER.**

> I’ll press ENTER and keep it pressed. Green tells us the result is valid, and the bottom blue LED gives us Q. Now watch the output as I change this last switch. It stays on Q because the PIC already saved the result. I’ll put the switch back.

**03:30–03:48 · SCREEN · Point to green VALID. Release ENTER and wait for blanking. Briefly show the overlay “VALID + 00000 = A” beside the blank circuit.**

> When I release ENTER, the display clears. Compare that with the letter A. Both have five dark blue LEDs. For A, though, the green VALID light is on.

**03:48–04:00 · FACE CAM · Closing and handoff to Adriel Magalona**

> So how does the controller decide when to show a result and when to clear it? Adriel will trace that decision.

## 3 · Adriel Magalona · Ten control states

**04:00–04:10 · FACE CAM · Opening**

> I’m Adriel Magalona. Let’s follow one press through our ten control states, starting with what happens when we reset.

**04:10–04:30 · SCREEN · Open the full diagram. Follow Reset → S0 → S1. Highlight the loop at S0 before moving on.**

> The rotors start at A, A, A. In state zero, Arm, the controller waits for ENTER to be released. Once it reads ten consecutive low samples, it moves to state one, Ready.

**04:30–05:00 · SCREEN · Trace S1 → S2 → S1 once. Repeat S1 → S2 and continue to S3.**

> In Ready, we wait for a press. When ENTER goes high, we move to state two, Confirm. If we detect an early release, we follow this arrow back to Ready. If all ten samples are high, we capture the five switches and move to state three, Validate.

**05:00–05:30 · SCREEN · From S3 highlight the left arrow to S9. Follow its top return path to S0. Keep S4 unhighlighted.**

> This is where the path splits. Let’s take the left branch first. Codes twenty-six through thirty-one lead directly to state nine, Reject. Only the red light comes on. Notice which box we skipped. We never reached Step, so the rotor positions stay exactly where they were.

**05:30–06:00 · SCREEN · Return the pointer to S3. Highlight 0–25 → S4 → S5. Trace the small loop at S5 twice.**

> Now let’s go back to Validate and try C. Its code is two, so we enter state four, Step. This is where we advance the rotors for this letter. In state five, Forward, we look up the letter through rotors three, two, and one, in that order.

**06:00–06:30 · SCREEN · Follow S5 → S6 → S7 → S8. Highlight the loop at S7. Overlay “III → II → I → B → I⁻¹ → II⁻¹ → III⁻¹”.**

> After the third lookup, we enter state six, Reflect. Reflector B pairs the working letter with another letter. In state seven, Reverse, we follow the inverse tables for rotors one, two, and three. We save the answer before entering state eight, Display, where VALID and the result appear together.

**06:30–06:48 · SCREEN · Highlight both Hold loops. Trace each return separately to S0. End with the diagram beside the transition table.**

> Display and Reject both hold their outputs for at least a quarter of a second. They return to Arm only when that interval has passed and ENTER is low.

**06:48–07:00 · FACE CAM · Closing and handoff to Sean Andrew Nevado**

> We’ve seen the two routes a press can take. Sean will use the transition table to show exactly what selects each route.

## 4 · Sean Andrew Nevado · Transition table

**07:00–07:10 · FACE CAM · Opening**

> I’m Sean Andrew Nevado. I’ll show you how to read the diagram as a set of decisions the PIC can make.

**07:10–07:30 · SCREEN · Report page 3. Highlight the four column headers, then the two possible outcomes in the S1 row.**

> Let’s start with the Ready row. The first column gives our current state. The second gives the condition. When ENTER is zero, we stay in Ready. When it becomes one, we move to Confirm.

**07:30–08:00 · SCREEN · Highlight S2 and S3. Show “11001 = 25 = Z” and “11010 = 26 = invalid” on separate lines.**

> Here, X means the five bits captured after confirmation. Look at these two consecutive codes. One, one, zero, zero, one is twenty-five, the letter Z. That still takes us to Step. Add one and we get twenty-six. That’s outside the alphabet, so we go to Reject.

**08:00–08:30 · SCREEN · Point to k in S5 and S7. Show the three forward CALL groups at lines 167–185 alongside the table.**

> In the two lookup states, the letter k counts completed lookups in one direction. After the first and second, we’re still in the same state. See these three groups of calls? Their order tells us how far we’ve gone. The third group finishes the pass.

**08:30–08:48 · SCREEN · Highlight D and ENTER in S8 and S9. Show “D = 0, ENTER = 0 → hold” then “D = 1, ENTER = 0 → S0”.**

> D tells us whether the minimum display time has passed. Even if I release ENTER early, the lights stay on until D becomes one. Then we can return to Arm.

**08:48–09:00 · FACE CAM · Closing and handoff to Jeeros Karl Sabio**

> We’ve treated ENTER as a zero or a one. Jeeros will show us where that signal comes from on the circuit.

## 5 · Jeeros Karl Sabio · Proteus circuit and pin mapping

**09:00–09:10 · FACE CAM · Opening**

> I’m Jeeros Karl Sabio. Let’s follow the signals from the switches into the PIC and back out to the LEDs.

**09:10–09:30 · SCREEN · With simulation stopped, open U1. Highlight PIC16F84A, the end of the Program File path and 4 MHz. Close without editing.**

> This is U1, our PIC16F84A. The Program File points to Enigma four dot hex, our assembled firmware. The clock is set to four megahertz. Our button checks and display delays use that setting.

**09:30–10:00 · SCREEN · Start Play. Follow the leftmost and rightmost switch wires. Overlay “RA4 → RA0  |  pins 3, 2, 1, 18, 17”.**

> I’ll start the simulation. The five switches connect to PORTA. Follow this wire from the leftmost switch to R A four, physical pin three. The rightmost switch connects to R A zero, pin seventeen. Following the wires helps us match the switch order to the bits the PIC reads.

**10:00–10:30 · SCREEN · Trace the lower button to RB5, pin 11, and R9 to ground. Keep it released.**

> Here’s ENTER, below the PIC. It connects to R B five, pin eleven. With the button released, this ten-kilohm resistor, R nine, pulls the input down to zero. Pressing the button brings it high. That’s why we reserve one pin on PORTB for input, even though it also drives the lights.

**10:30–11:00 · SCREEN · Point to R1 and MCLR, pin 4. With ENTER low, press and release reset. Show the pin level changing.**

> The reset button on the left works the other way around. R one normally holds the master clear pin high. Watch pin four as I press the button. It goes low. When I release it, the program starts again with all three rotors at A, regardless of the switch settings.

**11:00–11:30 · SCREEN · Set 00010. Press ENTER. Point to RB6, pin 12, and RB7, pin 13. Trace one 220 Ω resistor.**

> I’ll enter C so we can trace the outputs while they’re active. The green LED, D six, connects to R B six on pin twelve. The red ERROR LED connects to R B seven on pin thirteen. Each LED has its own two-hundred-and-twenty-ohm resistor to limit current.

**11:30–11:48 · SCREEN · Trace RB4, pin 10, to D1. Sweep upward to RB0, pin 6. Release ENTER, wait for blanking and hold on the blank display.**

> Read the blue LEDs from the bottom up. The bottom one connects to R B four and is worth sixteen. The top one is worth one. That single light at the bottom gives us Q.

**11:48–12:00 · FACE CAM · Closing and handoff to Dean James Salvacion**

> How does the PIC know which pins to read and which to drive? Dean will show us the instructions.

## 6 · Dean James Salvacion · Assembly initialization and dispatch

**12:00–12:10 · FACE CAM · Opening**

> I’m Dean James Salvacion. Let’s see how our assembly program sets up those pins and chooses the next state.

**12:10–12:30 · SCREEN · Open [Enigma.asm, lines 4–29](../simulation/Enigma.asm#L4-L29). Highlight the RAM block, then the ten EQU definitions.**

> This block reserves memory for our rotor positions, working letter, result, counters and lookup index. STATE occupies hexadecimal address one four. These ten names represent states zero through nine.

**12:30–13:00 · SCREEN · Lines 31–44. Highlight the reset vector, GOTO init, CLRF PORTB, then the bank switch.**

> At reset, the PIC starts at address zero. This first jump takes us to the initialization routine. We clear the interrupt control register and the output latch before enabling the outputs. Then we set the R P zero bit in STATUS to select bank one, where the direction registers are located.

**13:00–13:30 · SCREEN · Lines 39–53. Overlay “TRISA = 00011111” and “TRISB = 00100000”. Highlight the set bits, then CLRF STATE.**

> In a direction register, one means input and zero means output. The five low bits of TRIS A are ones for our switches. In TRIS B, only bit five is set for ENTER. Back in bank zero, we clear the three positions and STATE. That gives us A, A, A and Arm.

**13:30–14:00 · SCREEN · Lines 56–75. Trace MOVWF STATE → CLRF PCLATH → range check → ADDWF PCL,F. Count from zero to the fourth GOTO.**

> Each time we change states, we put the next number in the working register, W. This instruction copies it into STATE. The dispatcher selects page zero and checks the range. Watch what happens for three. Adding three to the program counter skips three entries, landing on the fourth jump, Validate.

**14:00–14:30 · SCREEN · Lines 94–117. Point to BTFSS, DECFSZ and the single read of PORTA. Follow cancel_press back to S1.**

> In Ready, this bit test skips the jump back to Ready when ENTER is high. Confirm then takes ten samples about a millisecond apart. A low sample cancels the press. After ten high samples, we read PORTA once, keep its five low bits and store the value in symbol.

**14:30–14:48 · SCREEN · Lines 120–126. Show the carry flag comparison using 2 and 31. Leave S4_ADVANCE selected.**

> Validate subtracts twenty-six from the code. For two, the subtraction needs a borrow, so carry is clear and we keep Step. For thirty-one, carry is set, so we select Reject instead.

**14:48–15:00 · FACE CAM · Closing and handoff to Joshua De Mesa**

> Our C passed validation. Joshua will follow that value through the rotors and show us how it becomes Q.

## 7 · Joshua De Mesa · Rotor movement and worked example

**15:00–15:10 · FACE CAM · Opening**

> I’m Joshua De Mesa. Let’s work out the first letter by hand so we can predict what the LEDs should show.

**15:10–15:30 · SCREEN · Show page 4, first row, with [advance through step_right](../simulation/Enigma.asm#L128-L164). Highlight AAA → AAB.**

> The rotors are one, two, and three from left to right. We start at A, A, A. Before the first lookup, the right rotor advances to B. That gives us the first row here.

**15:30–16:00 · SCREEN · Highlight the two turnover tests at lines 129–148. Show “ADV → AEW → BFX” as a separate illustration. Return to AAB.**

> When do the other rotors move? If the right rotor starts at V, the middle rotor advances too. If the middle starts at E, both the left and middle advance with the right. In this separate example, the middle goes from D to E, then immediately to F. That’s double stepping.

**16:00–16:30 · SCREEN · Split view of lines 167–173 and [fwd3, lines 354–362](../simulation/Enigma.asm#L354-L362). Highlight the fourth RETLW, 0x07. Write “2 + 1 = 3 → 7 − 1 = 6 → G”.**

> Back to C. Its index is two. The right rotor is at B, so we add one. That gives us index three. Counting from zero, we need the fourth entry in the rotor three table. It returns seven. Subtract the offset of one and we get six, the letter G.

**16:30–17:00 · SCREEN · Follow lines 174–195 alongside the first row of the report. Reveal G → R → U, then U → C under Reflector B.**

> Both remaining rotors are at A, so their offsets are zero. We can follow the first row directly. Rotor two changes G to R. Rotor one changes R to U. Then we call the mirror routine. Reflector B pairs U with C. We still have three lookups to go.

**17:00–17:30 · SCREEN · Highlight rev1, rev2 and rev3 at lines 198–218. Trace C → Y → V → Q. Show result at 0x10 and IORLW 0x40 at lines 223–227.**

> On the way back, the inverse tables take C to Y, then V, then Q. We save sixteen in the result register. In Display, this instruction sets the VALID bit alongside those five data bits. We can now predict two lights, green VALID and the lowest blue LED.

**17:30–17:48 · SCREEN · Keep the first row visible. Draw the return from Q to C at AAB. Keep the Q and C entries highlighted.**

> With the rotors in that same position, Q follows the path back to C. The reflector works in pairs, and the return tables undo the forward mappings.

**17:48–18:00 · FACE CAM · Closing and handoff to Aaron Kerk Mendoza**

> Can we repeat the same positions for four letters in a row? Aaron will put that prediction to the test in Proteus.

## 8 · Aaron Kerk Mendoza · Live Proteus round trip

**18:00–18:10 · FACE CAM · Opening**

> I’m Aaron Kerk Mendoza. I’ll enter COAL, reset the machine, and use the four answers to recover our original word.

**18:10–18:30 · SCREEN · Show the live Proteus window. Release ENTER, pulse MCLR low and release. Set 00010. Press ENTER and hold on VALID + 10000. Start an empty result strip and add Q only after the LEDs light.**

> I’ll reset with ENTER released and set C. Zero, zero, zero, one, zero. Press ENTER. Green and the bottom blue light give us Q.

**18:30–19:00 · SCREEN · Release, let the display clear, then wait a beat. Set 01110 and press. Show 01000. Release and wait again. Set 00000 and press. Show 11001. Update Q → QI → QIZ.**

> For O, I’ll turn on the three middle switches. Press ENTER. The second light from the bottom gives us I. Now I’ll release and set all five switches to zero for A. Press again. Twenty-five gives us Z.

**19:00–19:30 · SCREEN · Release and wait. Set 01011, press and hold. Show VALID + 00011. Complete the strip “COAL → QIZD”. Release and wait.**

> For our last letter, L, I’ll set zero, one, zero, one, one. Watch the top two blue lights when I press ENTER. Their values are two and one. Together that’s three, the letter D. We’ve entered COAL and received Q, I, Z, D without resetting between letters.

**19:30–20:00 · SCREEN · With ENTER low, press and release MCLR once. Show “AAA” as an overlay. Set 10000, press and hold on VALID + 00010. Start a second strip with C.**

> Now I’ll release ENTER and reset. This brings us back to the same starting position, so the first step takes us to A, A, B again. I’ll enter Q, one followed by four zeros. Press ENTER. The output is zero, zero, zero, one, zero. We’ve recovered C.

**20:00–20:30 · SCREEN · Release and wait. Enter 01000, hold on 01110 and add O. Release and wait. Enter 11001 and hold on VALID + 00000. Add A. Zoom on VALID.**

> For I, I’ll switch on just the second bit from the left. Press ENTER. The three middle lights give us O. Next is Z. Watch the green light. All five blue lights are off, but VALID is on. That means our result is zero, the letter A.

**20:30–20:48 · SCREEN · Release and wait. Enter 00011 and hold on VALID + 01011. Show both completed strips for four seconds. Release ENTER.**

> For D, I’ll turn on the two rightmost switches and press ENTER. Eight plus two plus one gives us eleven, or L.

**20:48–21:00 · FACE CAM · Closing and handoff to Mico Von Adriel Dela Rosa**

> We got COAL back. Mico will now show us what happens inside the PIC when a press is interrupted or a code is invalid.

## 9 · Mico Von Adriel Dela Rosa · Verification and conclusion

**21:00–21:10 · FACE CAM · Opening**

> I’m Mico Von Adriel Dela Rosa. I’ll test those two cases and check whether we reached all ten states.

**21:10–21:30 · SCREEN · Live Proteus. Reset with ENTER low. Enter 11111, hold on ERROR, release and wait. Without reset enter 00010. Hold on VALID + 10000.**

> After reset, I’ll turn on all five switches and press ENTER. Only ERROR lights up. I’ll release and enter C without resetting. We still get Q, just as we did on the first press.

**21:30–22:00 · SCREEN · Keep ENTER high with Q visible. Toggle the last switch once. Show Q holding. Press MCLR, then release MCLR while ENTER stays high. Show blank LEDs. Release ENTER, restore 00010 and press again to show Q. Release.**

> I’ll keep ENTER high and change the last switch. Q stays on. Now I’ll press and release reset while still holding ENTER. The display stays blank because Arm is waiting for a release. I’ll release ENTER, restore C and press again. There’s Q. We’re ready for the debugger.

**22:00–22:30 · SCREEN · Switch to Terminal in the repository root. Start the two commands below. Use a wide window so each row fits. Keep the live run in view. If startup takes longer, trim only the idle wait.**

```bash
cd simulation
bash "Show States.command"
```

> This is a separate run in the MPLAB X Simulator with the same HEX file. The script drives the input pins and reads memory at each breakpoint. The first column shows STATE at hexadecimal address one four. On the right we can see ENTER, VALID, ERROR and the five data bits.

**22:30–23:00 · SCREEN · Once the rows appear, highlight “Reset and early release” and “Invalid code 11111”. Point to 02 → 01 and 03 → 09.**

> Let’s read the first group. Zero, one, two, then back to one. We released ENTER early, so the controller never reached Validate. In the second group, we reached three and went straight to nine. Look across that row. ERROR is one, VALID is zero and the data bits are all zero.

**23:00–23:30 · SCREEN · Highlight “C 00010 after rejection” through the PASS line. Point to the STATE 08 row, then the two rows below it. Read the checkpoint total only when PASS is visible.**

> After that rejection, C takes us through Confirm, Validate, Step, Forward, Reflect and Reverse. Here’s state eight. VALID is one and the data bits give us sixteen, or Q. After release, we return to Arm and Ready. Across these three tests, we reached all ten states and passed eighteen checkpoints.

**23:30–23:48 · SCREEN · Show the [PICsim results](../verification/PICsim%20results.txt) lines for 32 codes and reset from S0–S9. Finish on the [round-trip captures](../verification/round-trip.png). Return to Mico at 23:48.**

> In separate PICsim tests, we checked all thirty-two input codes and verified reset from every state. Here are the two Proteus runs, one above the other.

**23:48–24:00 · FACE CAM · Closing · Hold eye contact through the final frame**

> We started with COAL, turned it into Q, I, Z, D, and recovered COAL after reset. That concludes Group 4’s demonstration. Thank you, Sir Montaril.

---

### Off-camera reference for the operator

Use the blue LEDs **bottom to top**. Every valid row requires green VALID and red ERROR off. Release ENTER after each reading. Wait for blanking and at least 20 ms of low ENTER before the next press. A brief spoken pause is enough during a real-time run.

| Take | Letter | Switches | Blue LEDs | Readout | Running text |
|---|---|---|---|---|---|
| Reset to AAA | C | 00010 | 10000 | Q | Q |
| Continue | O | 01110 | 01000 | I | QI |
| Continue | A | 00000 | 11001 | Z | QIZ |
| Continue | L | 01011 | 00011 | D | QIZD |
| Reset to AAA | Q | 10000 | 00010 | C | C |
| Continue | I | 01000 | 01110 | O | CO |
| Continue | Z | 11001 | 00000 | A | COA |
| Continue | D | 00011 | 01011 | L | COAL |

If a letter is entered twice, reset and redo that four-letter pass. For the invalid test, expect red ERROR alone for 11111. Enter C next without resetting. If the debugger does not finish with PASS, check the [raw trace](../verification/MPLAB%20X%20trace.txt) and confirm the supplied HEX is loaded before recording again.

**Final review** · Check that each presenter appears on camera twice, all eight handoffs connect and all nine voices are audible, screenshots are distinguishable from live runs, the reset between passes is visible and the closing frame lands at 24:00. Upload the finished video to Drive and check the instructor’s viewing access. Share the link only.
