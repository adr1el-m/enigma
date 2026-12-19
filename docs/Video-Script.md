# Enigma Machine on the PIC16F84A
## Group 4 · BSCS 3-1 · 24-minute video script

**Read the quoted paragraphs aloud.** Everything in bold, including timecodes, is a production cue. Show each speaker’s name and section for the first four seconds of their segment. Keep the demo visible during handoffs.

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
- Each 30-second block includes narration and action time. Begin the action as the speaker describes it. Read five-bit strings digit by digit, including leading zeros. Pause on the observed result. If the output differs, stop and repeat that section from its stated starting position.
- For the diagram, use a translucent pointer or highlight overlay. For code, enable line numbers and zoom to the indicated lines. For the debugger, record the entire live run and align the commentary with the rows as they appear. The 24-minute timing is a rehearsal target.
- If recording separately, start Members 2, 5, 8 and 9 with ENTER released and a fresh reset. Stop and restart Proteus before inspecting U1 properties. All times below refer to the combined video.

## 1 · Harvey Buenaventura · Project and objective

**00:00–00:30 · Show the report cover, then reveal the running circuit beside it.**

> Good day po, Sir Montaril. We’re Group 4 from BSCS 3-1. Ang project namin ay ang Enigma Machine, implemented in assembly language gamit ang PIC16F84A. May isang tanong kaming sasagutin sa demo. Paano namin maibabalik ang salitang COAL kung ang lumabas sa machine ay Q, I, Z, D?

**00:30–01:00 · Zoom in on the machine photo on page 1. Move to the rotor path on page 4. Trace the path out and back.**

> Sa original na Enigma, pipindot ka ng letter sa keyboard at may iilaw na ibang letter sa lampboard. Sa loob, dadaan ang signal sa mga rotor, sa reflector, at pabalik sa mga rotor. Habang nagbabago ang posisyon nila, nagbabago rin ang magiging katumbas ng isang letra.

**01:00–01:30 · Show the simulator. Point to the five switches, ENTER and the blue LEDs in that order. Keep ENTER low.**

> Sa version namin, limang switches ang ginagamit para pumili ng letra. Ito sa baba ang ENTER. Sa kanan naman, limang blue LEDs ang nagpapakita ng sagot in binary. Yung paggalaw ng tatlong rotor, ginagawa ng program sa loob ng PIC. Makikita natin mamaya kung saan naka-store ang positions nila.

**01:30–02:00 · Overlay “AAA → COAL → QIZD” and “Reset to AAA → QIZD → COAL”. Leave the two rows visible for three seconds.**

> Ang goal namin ay isang process lang sa bawat accepted press. Kapag invalid ang input, dapat walang gagalaw na rotor. At kapag binalik sa parehong starting position ang machine, dapat mabawi ang original message. Para makita kung paano kinokontrol ang bawat press, ipapakita ni Yonkan ang inputs at outputs natin.

## 2 · Yonkan Leosala · Moore model and signals

**02:00–02:30 · Show S0 through S7, then highlight S8 and S9. Cut to the running circuit at AAA.**

> Moore machine ang ginamit namin. Ang makikita sa LEDs ay nakadepende sa kasalukuyang state at sa result na naka-save sa loob ng PIC. Habang naghihintay o nagko-compute ang machine, patay ang LEDs. Sa Display, lalabas ang saved result. Sa Reject, ERROR lang ang iilaw.

**02:30–03:00 · Set 00010 from left to right. Point to the fourth switch. Keep ENTER released.**

> Tingnan natin ang five switches sa taas. Ang values nila, mula kaliwa, ay sixteen, eight, four, two, at one. Zero ang A, one ang B, at two ang C. Kaya para sa C, itong switch na may value na two lang ang naka-on. Wala pang ilaw sa output.

**03:00–03:30 · Press ENTER and keep it high. Wait for green VALID and the bottom blue LED. Change the rightmost switch to 1, then restore it to 0 while still holding ENTER.**

> Pagpindot ko ng ENTER, umilaw ang green na VALID at ang pinakailalim na blue LED. Ang sagot ay Q. Ngayon, babaguhin ko ang isang input habang hawak pa ang ENTER. Nananatiling Q ang display. Naka-save na kasi ang sagot bago pa tayo pumasok sa display state.

**03:30–04:00 · Point to green VALID. Release ENTER and wait for blanking. Briefly show the overlay “VALID + 00000 = A” beside the blank circuit.**

> Bakit kailangan pa ng green LED? Kung A ang sagot, zero lahat ng data bits. Kapag may VALID, A ang babasahin natin. Kapag patay pati VALID at ERROR, gaya ngayon, walang ipinapakitang sagot. Susundan naman ni Adriel kung paano tayo nakarating sa display at paano bumabalik sa paghihintay.

## 3 · Adriel Magalona · Ten control states

**04:00–04:30 · Open the full diagram. Follow Reset → S0 → S1. Highlight the loop at S0 before moving on.**

> Dito sa diagram, bawat box ay isang control state. Magsimula tayo sa reset. Nasa AAA ang rotors at nasa S0, or Arm, ang controller. Kung nakapindot pa ang ENTER, dito muna tayo. Kapag sampung sunod na low samples ang nabasa, saka tayo lilipat sa S1, or Ready.

**04:30–05:00 · Trace S1 → S2 → S1 once. Repeat S1 → S2 and continue to S3.**

> Sa Ready, naghihintay lang tayo ng press. Kapag high ang ENTER, papasok tayo sa S2, or Confirm. Kung bumaba agad ang signal habang nagche-check, babalik tayo sa Ready. Pero kung pumasa sa sampung high samples, kukunin ng PIC ang five-bit input at dadalhin iyon sa S3, or Validate.

**05:00–05:30 · From S3 highlight the left arrow to S9. Follow its top return path to S0. Keep S4 unhighlighted.**

> Sa S3 naghihiwalay ang dalawang possible na ruta. Unahin natin ang invalid. Kapag twenty-six hanggang thirty-one ang code, diretso tayo sa S9, or Reject. Red ERROR lang ang iilaw. Pansinin na hindi natin dinaanan ang Step. Kaya pagbalik sa Arm, pareho pa rin ang rotor positions.

**05:30–06:00 · Return the pointer to S3. Highlight 0–25 → S4 → S5. Trace the small loop at S5 twice.**

> Balikan natin ang S3. Kung valid ang code, gaya ng C, papasok tayo sa S4. Dito lang nag-a-advance ang rotors para sa letter na iyon. Sa S5, or Forward, tatlong lookup ang gagawin, mula rotor three, papuntang two, hanggang one. Pagkatapos ng ikatlong lookup, saka tayo aalis sa S5.

**06:00–06:30 · Follow S5 → S6 → S7 → S8. Highlight the loop at S7. Overlay “III → II → I → B → I⁻¹ → II⁻¹ → III⁻¹”.**

> Sa S6, papalitan ng reflector B ang working letter gamit ang katapat nito sa table. Sa S7, pabalik na ang daan. Una ang inverse ng rotor one, kasunod ang two, at huli ang three. Isi-save ang final value bago pumasok sa S8, kung saan sabay na makikita ang VALID at ang sagot.

**06:30–07:00 · Highlight both Hold loops. Trace each return separately to S0. End with the diagram beside the transition table.**

> Pareho ang rule para makaalis sa Display at Reject. Kailangan tapos na ang minimum display time at released na ang ENTER. Kapag kulang ang isa, mananatili ang ilaw. S8 at S9 ang dalawang posibleng dulo ng isang press. Ipapakita ni Sean kung paano basahin ang mga condition na ito sa table.

## 4 · Sean Andrew Nevado · Transition table

**07:00–07:30 · Report page 3. Highlight the four column headers, then the two possible outcomes in the S1 row.**

> Basahin natin ang table mula kaliwa. Nasaan tayo ngayon? Ano ang condition? Saan tayo susunod? At ano ang ginagawa ng machine? Halimbawa, nasa S1 tayo. Kapag zero ang ENTER, S1 pa rin ang next state. Kapag naging one, lilipat sa S2 para i-check kung tuloy-tuloy ang press.

**07:30–08:00 · Highlight S2 and S3. Show “11001 = 25 = Z” and “11010 = 26 = invalid” on separate lines.**

> Ang X dito ay ang code na kinuha pagkatapos ng confirmation. Tingnan natin ang dalawang magkasunod na value. Ang binary na one, one, zero, zero, one ay twenty-five, kaya valid pa ang Z. Dagdagan natin ng isa. Twenty-six na iyon, kaya S9 ang next state.

**08:00–08:30 · Point to k in S5 and S7. Show the three forward CALL groups at lines 167–185 alongside the table.**

> Sa dalawang lookup state, may maliit na k sa table. Bilang ito ng natapos na lookup sa isang direction. Pagkatapos ng una at pangalawa, nasa parehong state pa rin tayo. Tingnan ang tatlong magkakasunod na call group sa code. Yung pagkakasunod nila ang ginagamit natin para malaman kung pang-ilan na tayo.

**08:30–09:00 · Highlight D and ENTER in S8 and S9. Show “D = 0, ENTER = 0 → hold” then “D = 1, ENTER = 0 → S0”.**

> Kapag one ang D, tapos na ang minimum display interval. Kung zero pa ang D, mananatili ang ilaw kahit binitiwan ko na ang button. Kapag one na ang D at zero ang ENTER, babalik na sa S0. Para makita kung saan nanggagaling ang signals na ito, punta tayo kay Jeeros sa Proteus.

## 5 · Jeeros Karl Sabio · Proteus circuit and pin mapping

**09:00–09:30 · With simulation stopped, open U1. Highlight PIC16F84A, the end of the Program File path and 4 MHz. Close without editing.**

> Ito ang actual circuit namin sa Proteus. Sa gitna, si U1 ang PIC16F84A. Sa Program File, makikita ang Enigma4 dot hex. Ito ang assembled program na tatakbo sa PIC. Four megahertz ang clock setting, kaya dito naka-base ang timing ng button checks at ang tagal ng display.

**09:30–10:00 · Start Play. Follow the leftmost and rightmost switch wires. Overlay “RA4 → RA0  |  pins 3, 2, 1, 18, 17”.**

> Nasa PORTA ang limang input bits. Sundan natin itong wire mula sa pinakakaliwa. Papunta ito sa RA4, physical pin three. Yung pinakadulo sa kanan naman ay RA0, pin seventeen. Kahit magkaiba ang pagkakasunod sa drawing ng PIC, mula kaliwa pakanan pa rin natin babasahin ang switches.

**10:00–10:30 · Trace the lower button to RB5, pin 11, and R9 to ground. Keep it released.**

> Ito ang ENTER button. Nakakonekta ito sa RB5, pin eleven. Kapag released, itong ten-kiloohm resistor na R9 ang humihila sa input pababa sa logic zero. Kapag pinindot, nagiging high ang RB5. Ito ang dahilan kung bakit may isang input tayo sa PORTB kahit nandito rin ang mga LED.

**10:30–11:00 · Point to R1 and MCLR, pin 4. With ENTER low, press and release reset. Show the pin level changing.**

> Sa kaliwa, baligtad ang active level ng reset. Si R1 ang nagpapanatiling high sa MCLR habang normal ang takbo. Pagpindot ko rito, magiging low ang pin four. Pagkatapos kong bitawan, magsisimula ulit ang program sa AAA. Puwede nating gawin ito kahit ano pa ang nakaset sa limang switches.

**11:00–11:30 · Set 00010. Press ENTER. Point to RB6, pin 12, and RB7, pin 13. Trace one 220 Ω resistor.**

> Subukan natin ulit ang C para makita ang connections habang may output. Yung green na D6 ang VALID mula sa RB6. Yung red na D7 ang ERROR mula sa RB7. Bawat LED may sariling two-hundred-twenty-ohm resistor para limitahan ang current. Sa ngayon, green ang nakailaw at patay ang red.

**11:30–12:00 · Trace RB4, pin 10, to D1. Sweep upward to RB0, pin 6. Release ENTER, wait for blanking and cut to the code.**

> Dito madalas mabaliktad ang pagbasa. Nasa ibaba ang RB4, yung bit na may value na sixteen. Sa itaas naman ang RB0, na may value na one. Kaya itong isang blue LED sa ibaba ay sixteen, or Q. Paano natin sinabi sa PIC kung alin ang input at output? Ipapakita ni Dean sa assembly.

## 6 · Dean James Salvacion · Assembly initialization and dispatch

**12:00–12:30 · Open [Enigma.asm, lines 4–29](../simulation/Enigma.asm#L4-L29). Highlight the RAM block, then the ten EQU definitions.**

> Ito ang assembly source na ginamit para mabuo ang HEX file. Sa block na ito, naglaan tayo ng memory para sa rotor positions, working letter, result, counters at STATE. Ang address ng STATE ay one-four in hexadecimal. Yung mga pangalan sa ibaba, mula S0_ARM hanggang S9_REJECT, ay constants na may values zero hanggang nine.

**12:30–13:00 · Lines 31–44. Highlight the reset vector, GOTO init, CLRF PORTB, then the bank switch.**

> Pagkatapos ng reset, sa address zero magsisimula ang PIC. Yung GOTO init ang magdadala sa atin dito. Kino-clear muna ang interrupt control at ang output latch para zero ang paunang value. Pagkatapos, ang BSF STATUS, RP0 ang lilipat sa bank one, kung saan maa-access natin ang direction registers.

**13:00–13:30 · Lines 39–53. Overlay “TRISA = 00011111” and “TRISB = 00100000”. Highlight the set bits, then CLRF STATE.**

> Sa TRIS registers, one ang input at zero ang output. Sa TRISA, naka-one ang limang bit para sa switches. Sa TRISB, bit five lang ang one para sa ENTER. Pagbalik sa bank zero, kino-clear natin ang tatlong position register. Zero ang A, kaya AAA ang simula. Zero rin ang STATE, kaya Arm ang unang routine.

**13:30–14:00 · Lines 56–75. Trace MOVWF STATE → CLRF PCLATH → range check → ADDWF PCL,F. Count from zero to the fourth GOTO.**

> Kapag may bagong state, ilalagay muna ang number sa working register na W. Isusulat iyon ng MOVWF sa STATE. Sa dispatcher, ibinabalik natin sa page zero ang jump table at chine-check kung hanggang nine lang ang value. Halimbawa, three ang STATE. Lalaktawan ang unang tatlong entry, kaya GOTO validate ang tatakbo.

**14:00–14:30 · Lines 94–117. Point to BTFSS, DECFSZ and the single read of PORTA. Follow cancel_press back to S1.**

> Sa Ready, tine-test ng BTFSS ang bit five ng PORTB. Kung high, lalaktawan ang GOTO ready. Sa Confirm, may sampung samples na may halos isang millisecond na pagitan. Kapag may low sample, cancel ang press. Kapag kumpleto, saka babasahin ang PORTA at itatago ang limang bit sa symbol.

**14:30–15:00 · Lines 120–126. Show the carry flag comparison using 2 and 31. Leave S4_ADVANCE selected.**

> Dito, ibinabawas ng SUBWF ang twenty-six sa code, at sa W lang napupunta ang difference. Kapag two ang input, may borrow, kaya clear ang carry at S4 ang pipiliin. Kapag thirty-one, set ang carry, kaya S9 ang papalit. Sundan natin yung valid na C kasama si Joshua.

## 7 · Joshua De Mesa · Rotor movement and worked example

**15:00–15:30 · Show page 4, first row, with [advance through step_right](../simulation/Enigma.asm#L128-L164). Highlight AAA → AAB.**

> Para sundan ang C, isipin nating bagong reset ang machine. Ang rotors natin mula kaliwa ay one, two, at three. Parehong AAA ang starting positions at ang ring settings. Bago mag-lookup, gagalaw muna ang right rotor mula A papuntang B. Kaya AAB ang nakalagay sa unang row ng example.

**15:30–16:00 · Highlight the two turnover tests at lines 129–148. Show “ADV → AEW → BFX” as a separate illustration. Return to AAB.**

> Kailan naman gagalaw ang iba? Kapag nasa V ang right rotor bago ang step, sasabay ang middle. Kapag nasa E ang middle, gagalaw ang left at middle kasama ng right. Sa example na ito, mula D naging E ang middle, tapos naging F agad sa susunod na press. Ito ang double stepping.

**16:00–16:30 · Split view of lines 167–173 and [fwd3, lines 354–362](../simulation/Enigma.asm#L354-L362). Highlight the fourth RETLW, 0x07. Write “2 + 1 = 3 → 7 − 1 = 6 → G”.**

> Balik tayo sa C. Two ang index niya. Dahil nasa B ang right rotor, magdadagdag tayo ng one. Index three ang hahanapin sa table ng rotor three. Dahil zero ang simula ng bilang, fourth entry ito. Seven ang ibinabalik ng RETLW. Ibawas natin yung one na offset. Six ang natira, kaya G.

**16:30–17:00 · Follow lines 174–195 alongside the first row of the report. Reveal G → R → U, then U → C under Reflector B.**

> Sa middle at left rotor, zero pa ang offset dahil nasa A pareho. Yung G, magiging R sa rotor two. Mula R, magiging U sa rotor one. Tapos tatawagin ang mirror routine para sa reflector B. Ang katapat ng U ay C. May tatlong lookup pa tayo bago makuha ang final output.

**17:00–17:30 · Highlight rev1, rev2 and rev3 at lines 198–218. Trace C → Y → V → Q. Show result at 0x10 and IORLW 0x40 at lines 223–227.**

> Sa reverse path, ang C ay magiging Y, pagkatapos V, at sa huling rotor, Q. Isi-save ang sixteen sa result register. Sa Display, isasama ng IORLW ang bit para sa VALID. Kaya green at yung bottom blue LED ang sabay na iilaw. Ito ang mismong pattern na nakita natin kanina.

**17:30–18:00 · Keep the first row visible. Draw the return from Q to C at AAB. Cut to a blank Proteus display with ENTER released.**

> Bakit puwedeng gamitin ang parehong program pabalik? Magkapares ang mappings ng reflector, at inverse ng forward tables ang mga table sa pabalik na daan. Kaya sa parehong rotor position, kung C ang naging Q, Q naman ang magiging C. Kailangan lang maulit ang parehong sequence ng positions. Ipapakita ni Aaron kung paano.

## 8 · Aaron Kerk Mendoza · Live Proteus round trip

**18:00–18:30 · Keep Proteus on screen throughout. Release ENTER, pulse MCLR low and release. Set 00010. Press ENTER and hold on VALID + 10000. Start an empty result strip and add Q only after the LEDs light.**

> Nasa Proteus na tayo. Released ang ENTER, at ire-reset ko muna para siguradong AAA ang starting position. Unang letra natin, C. Zero, zero, zero, one, zero. Press ENTER. Green ang VALID. Mula sa ibaba, one, zero, zero, zero, zero. Sixteen iyon, kaya Q ang unang isusulat natin.

**18:30–19:00 · Release, let the display clear, then wait a beat. Set 01110 and press. Show 01000. Release and wait again. Set 00000 and press. Show 11001. Update Q → QI → QIZ.**

> Next, O. Tatlong one sa gitna. Pag-ENTER, yung pangalawa mula sa ibaba ang iilaw. Eight ang value, kaya I. Release ulit. Para sa A, zero lahat ng switches. Press ENTER. Ang output ay one, one, zero, zero, one. Twenty-five iyon, kaya Z. Meron na tayong Q, I, Z.

**19:00–19:30 · Release and wait. Set 01011, press and hold. Show VALID + 00011. Complete the strip “COAL → QIZD”. Release and wait.**

> Last letter, L. Zero, one, zero, one, one. Kapag pinindot ko ang ENTER, yung dalawang blue LED sa itaas ang iilaw. Two plus one equals three, kaya D. Kumpleto na ang unang run. Mula sa C, O, A, L, nakuha natin ang Q, I, Z, D. Walang reset sa pagitan ng apat na letra.

**19:30–20:00 · With ENTER low, press and release MCLR once. Show “AAA” as an overlay. Set 10000, press and hold on VALID + 00010. Start a second strip with C.**

> Ngayon lang tayo magre-reset. Kung itinuloy natin agad, sa susunod na rotor position tayo magsisimula. Gusto nating maulit yung unang step mula AAA papuntang AAB. Ipasok natin ang Q, one followed by four zeros. Press ENTER. Ang lumabas ay zero, zero, zero, one, zero. Nabalik na ang C.

**20:00–20:30 · Release and wait. Enter 01000, hold on 01110 and add O. Release and wait. Enter 11001 and hold on VALID + 00000. Add A. Zoom on VALID.**

> Para sa I, itong second switch mula kaliwa lang ang naka-on. Press ENTER. Ang output ay zero, one, one, one, zero. O iyon. Sunod, Z. Pag-ENTER, tingnan ninyo ang green LED. Patay ang lahat ng blue, pero naka-on ang VALID. Ito mismo yung case na zero ang sagot, kaya A.

**20:30–21:00 · Release and wait. Enter 00011 and hold on VALID + 01011. Show both completed strips for four seconds. Release ENTER.**

> Huling input, D. Yung dalawang switch sa kanan ang naka-on. Press ENTER. Mula sa ibaba, zero, one, zero, one, one. Eight plus two plus one, eleven, kaya L. Nakuha natin ulit ang COAL. Para makita naman yung mga state na mabilis dumaan sa loob ng PIC, ipapasa ko kay Mico.

## 9 · Mico Von Adriel Dela Rosa · Verification and conclusion

**21:00–21:30 · Live Proteus. Reset with ENTER low. Enter 11111, hold on ERROR, release and wait. Without reset enter 00010. Hold on VALID + 10000.**

> Pagkatapos ng reset, subukan natin ang invalid input. Lahat ng switches, one. Pag-ENTER, ERROR lang ang naka-on. Release. Ngayon, walang reset, ipapasok ko ang C. Q pa rin ang lumabas. Hindi kasi nag-step ang rotors sa invalid input.

**21:30–22:00 · Keep ENTER high with Q visible. Toggle the last switch once. Show Q holding. Press MCLR, then release MCLR while ENTER stays high. Show blank LEDs. Release ENTER, restore 00010 and press again to show Q. Release.**

> Habang naka-hold ang ENTER, papalitan ko ang huling switch. Q pa rin. Ire-reset ko habang hawak ang ENTER. Pagbitaw sa reset, blank ang display. Naghihintay ang Arm ng release. Bitawan ang ENTER, ibalik ang C, saka pindutin ulit. Ayan, Q na ulit.

**22:00–22:30 · Switch to Terminal in the repository root. Start the two commands below. Use a wide window so each row fits. Keep the live run in view. If startup takes longer, trim only the idle wait.**

```bash
cd simulation
bash "Show States.command"
```

> Ngayon, hiwalay na run ito sa MPLAB X Simulator gamit ang parehong HEX. Ang script ang magse-set ng inputs at magbabasa ng RAM sa bawat breakpoint. Sa unang column, makikita ang STATE sa RAM address one-four in hex. Sa kanan, makikita ang ENTER, VALID, ERROR at ang limang data bits.

**22:30–23:00 · Once the rows appear, highlight “Reset and early release” and “Invalid code 11111”. Point to 02 → 01 and 03 → 09.**

> Basahin natin ang unang grupo. Zero, one, two, tapos balik sa one. Maagang binitiwan ang ENTER, kaya walang Validate at walang output. Sa second test, umabot tayo sa three, tapos dumiretso sa nine. Makikita rito na one ang ERROR, zero ang VALID, at zero rin ang lahat ng data bits.

**23:00–23:30 · Highlight “C 00010 after rejection” through the PASS line. Point to the STATE 08 row, then the two rows below it. Read the checkpoint total only when PASS is visible.**

> Para sa C, mula Confirm at Validate, dinaanan natin ang Step, Forward, Reflect at Reverse. Sa state eight, one ang VALID at sixteen ang data, kaya Q. Pag-release, bumalik sa zero at one. Sa tatlong test na ito, kumpleto ang ten states at pumasa ang eighteen checkpoints.

**23:30–24:00 · Show the [PICsim results](../verification/PICsim%20results.txt) lines for 32 codes and reset from S0–S9. Finish on the [round-trip captures](../verification/round-trip.png). Hold the closing frame until 24:00.**

> Sa hiwalay na PICsim tests, na-check din ang lahat ng thirty-two input codes at ang reset mula sa bawat state. Sa live demo, nakita natin kung paano tinatanggihan ang invalid input at paano nabawi ang COAL mula sa Q, I, Z, D. Kami po ang Group 4. Maraming salamat po, Sir.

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

**Final review** · Check that all nine voices are audible, screenshots are distinguishable from live runs, the reset between passes is visible and the closing frame lands at 24:00. Upload the finished video to Drive and check the instructor’s viewing access. Share the link only.
