.section .data

seg_patterns:
    .byte 0x3F, 0x06, 0x5B, 0x4F, 0x66
    .byte 0x6D, 0x7D, 0x07, 0x7F, 0x6F


.section .text
.global _start

.equ LED_BASE,      0xFF200000
.equ SEG_BASE,      0xFF200020
.equ DELAY_1S_VAL,  1700000

.equ STATE1_LEDS,   0x225
.equ STATE3_LEDS,   0x148
.equ STATE_YELLOW,  0x92


_start:
    LDR R1, =LED_BASE
    LDR R4, =SEG_BASE
    LDR R8, =seg_patterns

    MOV R5, #15
    MOV R6, #3


main_loop:
    LDR R2, =STATE1_LEDS
    STR R2, [R1]

    MOV R0, R5
    BL  _delay

    LDR R2, =STATE_YELLOW
    STR R2, [R1]

    MOV R0, R6
    BL  _delay

    LDR R2, =STATE3_LEDS
    STR R2, [R1]

    MOV R0, R5
    BL  _delay

    LDR R2, =STATE_YELLOW
    STR R2, [R1]

    MOV R0, R6
    BL  _delay

    B   main_loop


_delay:
    PUSH {LR}

_seconds_loop:
    BL  display

    LDR R3, =DELAY_1S_VAL
_busy_wait_loop:
    SUB R3, R3, #1
    CMP R3, #0
    BNE _busy_wait_loop

    SUB R0, R0, #1
    CMP R0, #0
    BGT _seconds_loop

    POP {PC}


display:
    PUSH {LR, R4, R8-R12}

    MOV R9, R0
    MOV R10, #0
    MOV R11, #0

hundreds_loop:
    CMP R9, #100
    BLT tens_loop
    SUB R9, R9, #100
    ADD R11, R11, #1
    B   hundreds_loop

tens_loop:
    CMP R9, #10
    BLT digits_done
    SUB R9, R9, #10
    ADD R10, R10, #1
    B   tens_loop

digits_done:
    LDRB R9,  [R8, R9]
    LDRB R10, [R8, R10]
    LDRB R11, [R8, R11]

    MOV R12, R9
    ORR R12, R12, R10, LSL #8
    ORR R12, R12, R11, LSL #16

    STR R12, [R4]

    POP {PC, R4, R8-R12}
