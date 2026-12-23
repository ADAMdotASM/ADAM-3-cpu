#include "ruledef.asm"

start:
    cal printfizz
    cal printbuzz
    sti ":" terminal
    sti 0x0a terminal

    sti 5 countouter
    loopouter:
        sti 1 maincount
    mainloop:
        sti 0 flag_printnumber
        checkthree:
        lda maincount
        psh
        ldi 3
        psh
        cal modulo
        pas
        bnz checkfive
        cal printfizz
        sti 1 flag_printnumber
        checkfive:
        lda maincount
        psh
        ldi 5
        psh
        cal modulo
        pas
        bnz isnumber
        cal printbuzz
        jmp numdone
        isnumber:
        lda flag_printnumber
        bnz numdone
        lda maincount
        cal printnum
        numdone:
        sti 0x0a terminal
        inx maincount
        lda maincount
        cmi 100
        bne mainloop
        dex countouter
        bnz loopouter
        jmp halt

        maincount: #res 1
        flag_printnumber: #res 1
        countouter: #res 1


printfizz:
    sti "F" terminal
    sti "i" terminal
    sti "z" terminal
    sti "z" terminal
    ret

printbuzz:
    sti "B" terminal
    sti "u" terminal
    sti "z" terminal
    sti "z" terminal
    ret

;prints A to term as base 10
printnum:
    inx printnum_counter2
    sti 0 printnum_counter
    .loop:
        cmi 10
        blt .done
        adi -10
        inx printnum_counter
        jmp .loop
        
    .done:
        adi 0x30
        psh
    
    lda printnum_counter
    bnz printnum

    .loop2:
        pop
        sta terminal
        dex printnum_counter2
        bnz .loop2
    ret

    printnum_counter: #res 1
    printnum_counter2: #d8 0


;psh A, B: returns A % B
modular_divide:
    pop
    sta .temp
    pop


    .temp: #res 1

halt:
    jmp halt