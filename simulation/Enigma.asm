; Group 4 | PIC16F84A | 4 MHz | explicit Moore controller
; RB7 ERROR, RB6 VALID, RB5 ENTER, RB4..0 result. MCLR resets to AAA.
; Based on the reconstructed prototype. Watch STATE at RAM 0x14.
        list p=16f84a
        include <p16f84a.inc>
        __config _XT_OSC & _WDT_OFF & _PWRTE_ON & _CP_OFF
        cblock 0x0c
leftpos
midpos
rightpos
symbol
result
idx
inner
ticks
STATE                   ; RAM 0x14, active state number
        endc

S0_ARM          equ 0
S1_READY        equ 1
S2_CONFIRM      equ 2
S3_VALIDATE     equ 3
S4_ADVANCE      equ 4
S5_FORWARD      equ 5
S6_REFLECT      equ 6
S7_REVERSE      equ 7
S8_DISPLAY      equ 8
S9_REJECT       equ 9

        org 0x000
        goto    init
        org     0x004
        goto    init        ; Interrupts unused. Restart if reached.

; Bank 1 selects TRIS. RA4..0 and RB5 are inputs. Interrupts stay off.
init
        clrf    INTCON
        clrf    PORTB       ; Clear latch before enabling outputs.
        bsf     STATUS,RP0
        movlw   0x1f
        movwf   TRISA
        movlw   0x20
        movwf   TRISB
        bcf     STATUS,RP0

; Clear LED latch and start at AAA. Read symbol only after capture.
        clrf    symbol
        clrf    leftpos
        clrf    midpos
        clrf    rightpos
        clrf    result

        clrf    STATE
        goto    dispatch

; W supplies the next state. The table below selects its handler.
set_state
        movwf   STATE
dispatch
        clrf    PCLATH      ; Return from lookup page to page zero.
        movlw   0x0a
        subwf   STATE,W
        btfsc   STATUS,C
        goto    init        ; Recover if STATE is outside 0..9.
        movf    STATE,W
        addwf   PCL,F       ; Skip STATE entries in this table.
        goto    arm             ; S0
        goto    ready           ; S1
        goto    confirm         ; S2
        goto    validate        ; S3
        goto    advance         ; S4
        goto    forward         ; S5
        goto    reflect         ; S6
        goto    reverse         ; S7
        goto    display         ; S8
        goto    reject          ; S9

; S0 Blank LEDs. Restart the release count on a high sample.
arm
        clrf    PORTB
armed
        movlw   0x0a
        movwf   ticks
release_sample
        btfsc   PORTB,5
        goto    arm
        call    delay_ms
        decfsz  ticks,F
        goto    release_sample
        movlw   S1_READY
        goto    set_state

; S1 Wait for ENTER high.
ready
        btfss   PORTB,5
        goto    ready
        movlw   S2_CONFIRM
        goto    set_state

; S2 Require ten high samples about 1 ms apart, then latch RA4..0.
confirm
        movlw   0x0a
        movwf   ticks
press_sample
        btfss   PORTB,5
        goto    cancel_press
        call    delay_ms
        decfsz  ticks,F
        goto    press_sample
        movf    PORTA,W
        andlw   0x1f
        movwf   symbol
        movlw   S3_VALIDATE
        goto    set_state
cancel_press
        movlw   S1_READY
        goto    set_state

; S3 Carry means X >= 26. Reject before any rotor can advance.
validate
        movlw   0x1a
        subwf   symbol,W
        movlw   S4_ADVANCE  ; MOVLW preserves the carry bit.
        btfsc   STATUS,C
        movlw   S9_REJECT
        goto    set_state

; S4 Middle at E steps left and middle. Otherwise test right at V.
advance
        movf    midpos,W
        xorlw   0x04
        btfss   STATUS,Z
        goto    test_right
        incf    leftpos,F
        movlw   0x1a
        subwf   leftpos,W
        btfsc   STATUS,C
        clrf    leftpos
        incf    midpos,F
        movlw   0x1a
        subwf   midpos,W
        btfsc   STATUS,C
        clrf    midpos
        goto    step_right
test_right
        movf    rightpos,W
        xorlw   0x15
        btfss   STATUS,Z
        goto    step_right
        incf    midpos,F
        movlw   0x1a
        subwf   midpos,W
        btfsc   STATUS,C
        clrf    midpos

; Always advance right. Each increment wraps 26 back to zero.
step_right
        incf    rightpos,F
        movlw   0x1a
        subwf   rightpos,W
        btfsc   STATUS,C
        clrf    rightpos
        movlw   S5_FORWARD
        goto    set_state

; S5 Forward through III, II, I. Each call group is one lookup.
forward
        movf    rightpos,W
        call    add_offset
        call    fwd3
        movwf   symbol
        movf    rightpos,W
        call    remove_offset
        movf    midpos,W
        call    add_offset
        call    fwd2
        movwf   symbol
        movf    midpos,W
        call    remove_offset
        movf    leftpos,W
        call    add_offset
        call    fwd1
        movwf   symbol
        movf    leftpos,W
        call    remove_offset
        movlw   S6_REFLECT
        goto    set_state

; S6 Reflect the working symbol through B.
reflect
        movf    symbol,W
        call    mirror
        movwf   symbol
        movlw   S7_REVERSE
        goto    set_state

; S7 Return through inverse I, II, III.
reverse
        movf    leftpos,W
        call    add_offset
        call    rev1
        movwf   symbol
        movf    leftpos,W
        call    remove_offset
        movf    midpos,W
        call    add_offset
        call    rev2
        movwf   symbol
        movf    midpos,W
        call    remove_offset
        movf    rightpos,W
        call    add_offset
        call    rev3
        movwf   symbol
        movf    rightpos,W
        call    remove_offset
        movf    symbol,W
        movwf   result      ; S8 uses only the stored result.
        movlw   S8_DISPLAY
        goto    set_state

; S8 Set VALID and keep it until dwell and release.
display
        movf    result,W
        andlw   0x1f
        iorlw   0x40
        movwf   PORTB
valid_on
        call    dwell
wait_valid
        btfsc   PORTB,5
        goto    wait_valid
        movlw   S0_ARM
        goto    set_state

; S9 ERROR only. Preserve positions and apply the same hold rule.
reject
        movlw   0x80
        movwf   PORTB
error_on
        call    dwell
wait_error
        btfsc   PORTB,5
        goto    wait_error
        movlw   S0_ARM
        goto    set_state

; Add the position modulo 26. Return the index in W.
add_offset
        addwf   symbol,F
        movlw   0x1a
        subwf   symbol,W
        btfsc   STATUS,C
        movwf   symbol
        movf    symbol,W
        return

; Subtract the position. Restore the range on borrow.
remove_offset
        subwf   symbol,F
        btfsc   STATUS,C
        return
        movlw   0x1a
        addwf   symbol,F
        return

; About 1 ms per call at 4 MHz.
delay_ms
        movlw   0xf9
        movwf   inner
delay_loop
        nop
        decfsz  inner,F
        goto    delay_loop
        return

; 250 calls guarantee at least 250 ms of visible output.
dwell
        movlw   0xfa
        movwf   ticks
dwell_loop
        call    delay_ms
        decfsz  ticks,F
        goto    dwell_loop
        return

        org 0x100

; All seven tables select page 1 and return one literal per index.
fwd1
        movwf   idx
        movlw   0x01
        movwf   PCLATH
        movf    idx,W
        addwf   PCL,F
        retlw   0x04
        retlw   0x0a
        retlw   0x0c
        retlw   0x05
        retlw   0x0b
        retlw   0x06
        retlw   0x03
        retlw   0x10
        retlw   0x15
        retlw   0x19
        retlw   0x0d
        retlw   0x13
        retlw   0x0e
        retlw   0x16
        retlw   0x18
        retlw   0x07
        retlw   0x17
        retlw   0x14
        retlw   0x12
        retlw   0x0f
        retlw   0x00
        retlw   0x08
        retlw   0x01
        retlw   0x11
        retlw   0x02
        retlw   0x09
fwd2
        movwf   idx
        movlw   0x01
        movwf   PCLATH
        movf    idx,W
        addwf   PCL,F
        retlw   0x00
        retlw   0x09
        retlw   0x03
        retlw   0x0a
        retlw   0x12
        retlw   0x08
        retlw   0x11
        retlw   0x14
        retlw   0x17
        retlw   0x01
        retlw   0x0b
        retlw   0x07
        retlw   0x16
        retlw   0x13
        retlw   0x0c
        retlw   0x02
        retlw   0x10
        retlw   0x06
        retlw   0x19
        retlw   0x0d
        retlw   0x0f
        retlw   0x18
        retlw   0x05
        retlw   0x15
        retlw   0x0e
        retlw   0x04
fwd3
        movwf   idx
        movlw   0x01
        movwf   PCLATH
        movf    idx,W
        addwf   PCL,F
        retlw   0x01
        retlw   0x03
        retlw   0x05
        retlw   0x07
        retlw   0x09
        retlw   0x0b
        retlw   0x02
        retlw   0x0f
        retlw   0x11
        retlw   0x13
        retlw   0x17
        retlw   0x15
        retlw   0x19
        retlw   0x0d
        retlw   0x18
        retlw   0x04
        retlw   0x08
        retlw   0x16
        retlw   0x06
        retlw   0x00
        retlw   0x0a
        retlw   0x0c
        retlw   0x14
        retlw   0x12
        retlw   0x10
        retlw   0x0e
mirror
        movwf   idx
        movlw   0x01
        movwf   PCLATH
        movf    idx,W
        addwf   PCL,F
        retlw   0x18
        retlw   0x11
        retlw   0x14
        retlw   0x07
        retlw   0x10
        retlw   0x12
        retlw   0x0b
        retlw   0x03
        retlw   0x0f
        retlw   0x17
        retlw   0x0d
        retlw   0x06
        retlw   0x0e
        retlw   0x0a
        retlw   0x0c
        retlw   0x08
        retlw   0x04
        retlw   0x01
        retlw   0x05
        retlw   0x19
        retlw   0x02
        retlw   0x16
        retlw   0x15
        retlw   0x09
        retlw   0x00
        retlw   0x13
rev1
        movwf   idx
        movlw   0x01
        movwf   PCLATH
        movf    idx,W
        addwf   PCL,F
        retlw   0x14
        retlw   0x16
        retlw   0x18
        retlw   0x06
        retlw   0x00
        retlw   0x03
        retlw   0x05
        retlw   0x0f
        retlw   0x15
        retlw   0x19
        retlw   0x01
        retlw   0x04
        retlw   0x02
        retlw   0x0a
        retlw   0x0c
        retlw   0x13
        retlw   0x07
        retlw   0x17
        retlw   0x12
        retlw   0x0b
        retlw   0x11
        retlw   0x08
        retlw   0x0d
        retlw   0x10
        retlw   0x0e
        retlw   0x09
rev2
        movwf   idx
        movlw   0x01
        movwf   PCLATH
        movf    idx,W
        addwf   PCL,F
        retlw   0x00
        retlw   0x09
        retlw   0x0f
        retlw   0x02
        retlw   0x19
        retlw   0x16
        retlw   0x11
        retlw   0x0b
        retlw   0x05
        retlw   0x01
        retlw   0x03
        retlw   0x0a
        retlw   0x0e
        retlw   0x13
        retlw   0x18
        retlw   0x14
        retlw   0x10
        retlw   0x06
        retlw   0x04
        retlw   0x0d
        retlw   0x07
        retlw   0x17
        retlw   0x0c
        retlw   0x08
        retlw   0x15
        retlw   0x12
rev3
        movwf   idx
        movlw   0x01
        movwf   PCLATH
        movf    idx,W
        addwf   PCL,F
        retlw   0x13
        retlw   0x00
        retlw   0x06
        retlw   0x01
        retlw   0x0f
        retlw   0x02
        retlw   0x12
        retlw   0x03
        retlw   0x10
        retlw   0x04
        retlw   0x14
        retlw   0x05
        retlw   0x15
        retlw   0x0d
        retlw   0x19
        retlw   0x07
        retlw   0x18
        retlw   0x08
        retlw   0x17
        retlw   0x09
        retlw   0x16
        retlw   0x0b
        retlw   0x11
        retlw   0x0a
        retlw   0x0e
        retlw   0x0c
        end
