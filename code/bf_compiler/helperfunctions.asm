#include "pseudo_instructions.asm"

; helper functions

; copy - copys n bytes from a to b. push in following order: a msb, a lsb, b msb, b lsb, n 
;#bank code
copy:
    pox .length
    pow .target
    pow .source

    .loop:
        ; decrement and check length
        lda .length
        cmi 0
        beq .end
        dex .length
        ; copy
        ldr .source
        str .target
        ;increment pointers
        inw .source
        inw .target
        jmp .loop
    
    .end:
    ret
    
;#bank bss
    .length: #res 1
    .source: #res 2
    .target: #res 2

;#bank code
; print string alternative with the push order switched (MSB first)
printstring_alt:
    pop
    sta .ptr
    pop
    sta .ptr + 1
    .loop:
        ldr .ptr
        biz .done
        sta terminal
        inw .ptr
        jmp .loop
    .done:
        ret
    .ptr: #res 2