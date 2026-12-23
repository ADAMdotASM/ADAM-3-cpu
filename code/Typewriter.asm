#include "ruledef.asm"
#include "charset.asm"

cursorx: #res 1
cursory: #res 1

start:
    sti 0 cursorx
    sti 0 cursory
    ;jsr clear_screen

    mainloop:
        ;draw cursor
        ldi 0x3f
        cal printchar
        waitforinput:
            din keyboard
            biz waitforinput
            sta input
        checkforcommands:
            ;check for enter
            cmi 0x0a
            bne .next1
            ldi 0x20
            cal printchar 
            sti 0 cursorx
            inx cursory
            jmp mainloop
            .next1:
            ;check for backspace
            cmi 0x08
            bne .next2
            ldi 0x20
            cal printchar
            dex cursorx
            cal printchar 
            jmp mainloop
            .next2:
        
        lda input
        cal printchar
        
        incrementcursor:
        inx cursorx
        lda cursorx
        cmi 16
        blt mainloop
        sti 0 cursorx
        inx cursory
        jmp mainloop

    input: #res 1

halt:
    jmp halt

;load char code, prints at cursor
printchar:
        sta .char
        lda cursorx
        psh
        lda cursory
        psh
        lda .char
        adi -32
        lsh
        lsh
        lsh
        add .ptr
        sta .temp1
        ldi 0
        adc .ptr+1
        sta .temp2
        lda .temp1
        psh
        lda .temp2
        psh
        jsr drawtile
        ret

        .char: #res 1
        .ptr: #d8 lo(tiledata_space), hi(tiledata_space)
        .temp1: #res 1
        .temp2: #res 1

clear_screen:
    ldi 128
    sta .count1
    sta .count2
    .loop2:
    mov .count2 screeny
    .loop1:
    mov .count1 screenx
    sti 0 screendraw
    dex .count1
    bnz .loop1
    dex .count2
    bnz .loop2
    ret
    .count1: #res 1
    .count2: #res 1

;psh x tile, psh y tile, psh pointer for image data
drawtile:
    pop
    sta .ptr+1
    pop
    sta .ptr
    pop
    lsh
    lsh
    lsh
    sta screeny
    pop
    lsh
    lsh
    lsh
    sta screenx
    sta .xtemp

    ldi 8 
    sta .line_count
    .loop_line:
        ldi 8
        sta .pixel_count
        mov .xtemp screenx
        ldr .ptr
        .loop_pixel:
            lsh
            bnc .white
            sti 1 screendraw
            jmp .next_pixel
        .white:
            sti 0 screendraw
        .next_pixel:
            inx screenx
            dex .pixel_count
            bnz .loop_pixel
        inw .ptr
        inx screeny
        dex .line_count
        bnz .loop_line
    ret
    .ptr: #res 2
    .pixel_count: #res 1
    .line_count: #res 1
    .xtemp: #res 1




