#include "ruledef.asm"

start:
    ldi 0
    loop:
    sta terminal
    inc
    bnc loop

halt:
    jmp halt