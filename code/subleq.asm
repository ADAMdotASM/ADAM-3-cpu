#include "ruledef.asm"

start:
    cal initialise
    waitforstart:
        din keyboard
        cmi 0x0a
        bne waitforstart
    mainloop:
        ;psh A
        ldr PC
        psh
        inx PC
        ;psh B
        ldr PC
        psh
        inx PC
        ;psh C
        ldr PC
        psh
        inx PC

        ;perform subleq
        cal subleq
        
        ;loop
        jmp mainloop


halt:
    jmp halt


PC: #res 2

initialise:
    ;begin PC at 0x00
    ldi 0
    sta PC
    ldi 4
    sta PC + 1

    ;sets pointer to right page
    sta Aptr + 1
    sta Bptr + 1
    
    ret

;psh A, B, C, performs subleq and returns the next jump address
subleq:
    pop
    sta tempC
    pop
    sta Bptr
    pop
    sta Aptr

    ldr Aptr
    sta tempA
    ldr Bptr
    sub tempA
    str Bptr

    beq .jumpneeded
    bng .jumpneeded

    ret
    
    .jumpneeded:
    lda tempC 
    sta PC
    ret

    Aptr: #res 2
    Bptr: #res 2
    tempC: #res 1
    tempA: #res 1