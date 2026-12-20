## Harvey Buenaventura

> **[Look directly at the camera]**
>
> Good day, Sir Montaril. I’m Harvey Buenaventura from Group 4, BSCS 3-1. Today we’ll show you our Enigma machine.

We built this simulator in assembly language for the PIC16F84A. Watch what happens when we enter the word COAL. We’ll get four different letters, then use those letters to recover the original word.

On the original Enigma, an operator pressed a key and a lamp lit up to indicate another letter. The signal traveled through a set of rotating wheels, called rotors, reached a reflector, and passed back through the rotors. As the wheels moved, the path of the signal changed.

Here’s how we represent that process in Proteus. These five switches let us choose a letter. This button tells the PIC to accept it. The five blue lights on the right display the answer in binary. The PIC keeps track of the three rotor positions in memory.

Starting at A, A, A, we expect COAL to become Q, I, Z, D. After a reset, entering those four letters should bring us back to COAL.

> **[Look directly at the camera]**
>
> Before we try that, how do we know when the lights represent a letter? Yonkan will show us what to look for.

## Yonkan Leosala

> **[Look directly at the camera]**
>
> I’m Yonkan Leosala. The first thing I look for is the green light. Let me show you why it matters.

Our Moore controller keeps the LEDs off while it waits and calculates. In Display, it shows the stored letter and lights VALID. In Reject, it lights only ERROR. Let’s try a letter.

Read the switches from left to right. Their values are sixteen, eight, four, two, and one. We number the letters starting with zero for A. That makes B one and C two. I’ll turn on just the fourth switch. Notice that the output is still blank.

I’ll press ENTER and keep it pressed. Green tells us the result is valid, and the bottom blue LED gives us Q. Now watch the output as I change this last switch. It stays on Q because the PIC already saved the result. I’ll put the switch back.

When I release ENTER, the display clears. Compare that with the letter A. Both have five dark blue LEDs. For A, though, the green VALID light is on.

> **[Look directly at the camera]**
>
> So how does the controller decide when to show a result and when to clear it? Adriel will trace that decision.

## Adriel Magalona

> **[Look directly at the camera]**
>
> I’m Adriel Magalona. Let’s follow one press through our ten control states, starting with what happens when we reset.

The rotors start at A, A, A. In state zero, Arm, the controller waits for ENTER to be released. Once it reads ten consecutive low samples, it moves to state one, Ready.

In Ready, we wait for a press. When ENTER goes high, we move to state two, Confirm. If we detect an early release, we follow this arrow back to Ready. If all ten samples are high, we capture the five switches and move to state three, Validate.

This is where the path splits. Let’s take the left branch first. Codes twenty-six through thirty-one lead directly to state nine, Reject. Only the red light comes on. Notice which box we skipped. We never reached Step, so the rotor positions stay exactly where they were.

Now let’s go back to Validate and try C. Its code is two, so we enter state four, Step. This is where we advance the rotors for this letter. In state five, Forward, we look up the letter through rotors three, two, and one, in that order.

After the third lookup, we enter state six, Reflect. Reflector B pairs the working letter with another letter. In state seven, Reverse, we follow the inverse tables for rotors one, two, and three. We save the answer before entering state eight, Display, where VALID and the result appear together.

Display and Reject both hold their outputs for at least a quarter of a second. They return to Arm only when that interval has passed and ENTER is low.

> **[Look directly at the camera]**
>
> We’ve seen the two routes a press can take. Sean will use the transition table to show exactly what selects each route.

## Sean Andrew Nevado

> **[Look directly at the camera]**
>
> I’m Sean Andrew Nevado. I’ll show you how to read the diagram as a set of decisions the PIC can make.

Let’s start with the Ready row. The first column gives our current state. The second gives the condition. When ENTER is zero, we stay in Ready. When it becomes one, we move to Confirm.

Here, X means the five bits captured after confirmation. Look at these two consecutive codes. One, one, zero, zero, one is twenty-five, the letter Z. That still takes us to Step. Add one and we get twenty-six. That’s outside the alphabet, so we go to Reject.

In the two lookup states, the letter k counts completed lookups in one direction. After the first and second, we’re still in the same state. See these three groups of calls? Their order tells us how far we’ve gone. The third group finishes the pass.

D tells us whether the minimum display time has passed. Even if I release ENTER early, the lights stay on until D becomes one. Then we can return to Arm.

> **[Look directly at the camera]**
>
> We’ve treated ENTER as a zero or a one. Jeeros will show us where that signal comes from on the circuit.

## Jeeros Karl Sabio

> **[Look directly at the camera]**
>
> I’m Jeeros Karl Sabio. Let’s follow the signals from the switches into the PIC and back out to the LEDs.

This is U1, our PIC16F84A. The Program File points to Enigma four dot hex, our assembled firmware. The clock is set to four megahertz. Our button checks and display delays use that setting.

I’ll start the simulation. The five switches connect to PORTA. Follow this wire from the leftmost switch to R A four, physical pin three. The rightmost switch connects to R A zero, pin seventeen. Following the wires helps us match the switch order to the bits the PIC reads.

Here’s ENTER, below the PIC. It connects to R B five, pin eleven. With the button released, this ten-kilohm resistor, R nine, pulls the input down to zero. Pressing the button brings it high. That’s why we reserve one pin on PORTB for input, even though it also drives the lights.

The reset button on the left works the other way around. R one normally holds the master clear pin high. Watch pin four as I press the button. It goes low. When I release it, the program starts again with all three rotors at A, regardless of the switch settings.

I’ll enter C so we can trace the outputs while they’re active. The green LED, D six, connects to R B six on pin twelve. The red ERROR LED connects to R B seven on pin thirteen. Each LED has its own two-hundred-and-twenty-ohm resistor to limit current.

Read the blue LEDs from the bottom up. The bottom one connects to R B four and is worth sixteen. The top one is worth one. That single light at the bottom gives us Q.

> **[Look directly at the camera]**
>
> How does the PIC know which pins to read and which to drive? Dean will show us the instructions.

## Dean James Salvacion

> **[Look directly at the camera]**
>
> I’m Dean James Salvacion. Let’s see how our assembly program sets up those pins and chooses the next state.

This block reserves memory for our rotor positions, working letter, result, counters and lookup index. STATE occupies hexadecimal address one four. These ten names represent states zero through nine.

At reset, the PIC starts at address zero. This first jump takes us to the initialization routine. We clear the interrupt control register and the output latch before enabling the outputs. Then we set the R P zero bit in STATUS to select bank one, where the direction registers are located.

In a direction register, one means input and zero means output. The five low bits of TRIS A are ones for our switches. In TRIS B, only bit five is set for ENTER. Back in bank zero, we clear the three positions and STATE. That gives us A, A, A and Arm.

Each time we change states, we put the next number in the working register, W. This instruction copies it into STATE. The dispatcher selects page zero and checks the range. Watch what happens for three. Adding three to the program counter skips three entries, landing on the fourth jump, Validate.

In Ready, this bit test skips the jump back to Ready when ENTER is high. Confirm then takes ten samples about a millisecond apart. A low sample cancels the press. After ten high samples, we read PORTA once, keep its five low bits and store the value in symbol.

Validate subtracts twenty-six from the code. For two, the subtraction needs a borrow, so carry is clear and we keep Step. For thirty-one, carry is set, so we select Reject instead.

> **[Look directly at the camera]**
>
> Our C passed validation. Joshua will follow that value through the rotors and show us how it becomes Q.

## Joshua De Mesa

> **[Look directly at the camera]**
>
> I’m Joshua De Mesa. Let’s work out the first letter by hand so we can predict what the LEDs should show.

The rotors are one, two, and three from left to right. We start at A, A, A. Before the first lookup, the right rotor advances to B. That gives us the first row here.

When do the other rotors move? If the right rotor starts at V, the middle rotor advances too. If the middle starts at E, both the left and middle advance with the right. In this separate example, the middle goes from D to E, then immediately to F. That’s double stepping.

Back to C. Its index is two. The right rotor is at B, so we add one. That gives us index three. Counting from zero, we need the fourth entry in the rotor three table. It returns seven. Subtract the offset of one and we get six, the letter G.

Both remaining rotors are at A, so their offsets are zero. We can follow the first row directly. Rotor two changes G to R. Rotor one changes R to U. Then we call the mirror routine. Reflector B pairs U with C. We still have three lookups to go.

On the way back, the inverse tables take C to Y, then V, then Q. We save sixteen in the result register. In Display, this instruction sets the VALID bit alongside those five data bits. We can now predict two lights, green VALID and the lowest blue LED.

With the rotors in that same position, Q follows the path back to C. The reflector works in pairs, and the return tables undo the forward mappings.

> **[Look directly at the camera]**
>
> Can we repeat the same positions for four letters in a row? Aaron will put that prediction to the test in Proteus.

## Aaron Kerk Mendoza

> **[Look directly at the camera]**
>
> I’m Aaron Kerk Mendoza. I’ll enter COAL, reset the machine, and use the four answers to recover our original word.

I’ll reset with ENTER released and set C. Zero, zero, zero, one, zero. Press ENTER. Green and the bottom blue light give us Q.

For O, I’ll turn on the three middle switches. Press ENTER. The second light from the bottom gives us I. Now I’ll release and set all five switches to zero for A. Press again. Twenty-five gives us Z.

For our last letter, L, I’ll set zero, one, zero, one, one. Watch the top two blue lights when I press ENTER. Their values are two and one. Together that’s three, the letter D. We’ve entered COAL and received Q, I, Z, D without resetting between letters.

Now I’ll release ENTER and reset. This brings us back to the same starting position, so the first step takes us to A, A, B again. I’ll enter Q, one followed by four zeros. Press ENTER. The output is zero, zero, zero, one, zero. We’ve recovered C.

For I, I’ll switch on just the second bit from the left. Press ENTER. The three middle lights give us O. Next is Z. Watch the green light. All five blue lights are off, but VALID is on. That means our result is zero, the letter A.

For D, I’ll turn on the two rightmost switches and press ENTER. Eight plus two plus one gives us eleven, or L.

> **[Look directly at the camera]**
>
> We got COAL back. Mico will now show us what happens inside the PIC when a press is interrupted or a code is invalid.

## Mico Von Adriel Dela Rosa

> **[Look directly at the camera]**
>
> I’m Mico Von Adriel Dela Rosa. I’ll test those two cases and check whether we reached all ten states.

After reset, I’ll turn on all five switches and press ENTER. Only ERROR lights up. I’ll release and enter C without resetting. We still get Q, just as we did on the first press.

I’ll keep ENTER high and change the last switch. Q stays on. Now I’ll press and release reset while still holding ENTER. The display stays blank because Arm is waiting for a release. I’ll release ENTER, restore C and press again. There’s Q. We’re ready for the debugger.

This is a separate run in the MPLAB X Simulator with the same HEX file. The script drives the input pins and reads memory at each breakpoint. The first column shows STATE at hexadecimal address one four. On the right we can see ENTER, VALID, ERROR and the five data bits.

Let’s read the first group. Zero, one, two, then back to one. We released ENTER early, so the controller never reached Validate. In the second group, we reached three and went straight to nine. Look across that row. ERROR is one, VALID is zero and the data bits are all zero.

After that rejection, C takes us through Confirm, Validate, Step, Forward, Reflect and Reverse. Here’s state eight. VALID is one and the data bits give us sixteen, or Q. After release, we return to Arm and Ready. Across these three tests, we reached all ten states and passed eighteen checkpoints.

In separate PICsim tests, we checked all thirty-two input codes and verified reset from every state. Here are the two Proteus runs, one above the other.

> **[Look directly at the camera]**
>
> We started with COAL, turned it into Q, I, Z, D, and recovered COAL after reset. That concludes Group 4’s demonstration. Thank you, Sir Montaril.
