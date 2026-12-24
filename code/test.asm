#include "ruledef.asm"

start:
    ldi 3
    sta var

    loop:
    adx var
    jmp loop

halt:
    jmp halt

var: #res 2