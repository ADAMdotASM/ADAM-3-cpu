#include "ruledef.asm"

msg:
#d "Hellord!", 0x00

start:
    ldi lo(msg)
    psh
    ldi hi(msg)
    psh
    jsr printstring

halt:
    jmp halt

;psh null term pointer, prints
printstring:
    pop
    sta .ptr + 1
    pop
    sta .ptr
    .loop:
        ldr .ptr
        biz .done
        sta terminal
        inw .ptr
        jmp .loop
    .done:
        ret
    .ptr: #res 2