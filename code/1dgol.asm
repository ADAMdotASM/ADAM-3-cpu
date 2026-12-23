#include "ruledef.asm"

start:
    wait_for_input:
        inw prng_seed
        din keyboard
        biz wait_for_input
        
    cal clearscreen
        
    array1_prng:
        ldi 60
        sta .count
        ldi lo(array_1) 
        sta .pointer
        ldi hi(array_1) 
        sta .pointer + 1
        .loop:
            ;gets random number and sets top 7 bits to 0
            cal prng
            ani 0x01
            str .pointer
            inw .pointer
            dex .count
            bnz .loop

        jmp main_loop

        .count: #res 1
        .pointer: #res 2


    main_loop:
        ldi 80
        sta .count

        .loop:
            cal printarray1
            cal linelogic
            cal copyarray
            
            dex .count
            bnz .loop
        
        jmp start


        .count: #res 1




array_buffer_l: #res 2
array_1: #res 60
array_buffer_m: #res 2
array_2: #res 60
array_buffer_h: #res 2


;store seed into prng_seed, invoke for a random 8bit number
prng:
    sti 8 prng_count
    lda prng_seed
    .loop:
        rol
        sta prng_seed
        lda prng_seed + 1
        rol
        sta prng_seed + 1
        lda prng_seed
        bnc .skip
        ;0x39 is the spigot tap spots
        xri 0x39
        .skip:
        dex prng_count
        bnz .loop
        sta prng_seed
        ret
    prng_seed: #d8 0x02, 0x05
    prng_count: #res 1

;prints array 1 to the terminal, a 0 becomes a space and a 1 becomes a *
printarray1:
        ldi 60
        sta .count
        ldi lo(array_1) 
        sta .pointer
        ldi hi(array_1) 
        sta .pointer + 1
        .loop:
            ;gets the cell in question
            ldr .pointer
            ;if dead print a space
            bnz .cellisalive
            sti 0x20 terminal
            jmp .next
            .cellisalive:
            sti 0x23 terminal
            .next:
            inw .pointer
            dex .count
            bnz .loop

        sti 0x0a terminal
        ret

        .count: #res 1
        .pointer: #res 2

;copies the contents of array 2 into array 1
copyarray:
    ldi 60
    sta .count
    ldi lo(array_1) 
    sta .pointer1
    ldi hi(array_1) 
    sta .pointer1 + 1
    ldi lo(array_2) 
    sta .pointer2
    ldi hi(array_2) 
    sta .pointer2 + 1

    .loop:
        ldr .pointer2
        str .pointer1
        inw .pointer1
        inw .pointer2
        dex .count
        bnz .loop
    ret

    .count: #res 1
    .pointer1: #res 2
    .pointer2: #res 2

;tf u think it does
clearscreen:
    ldi 0x0a
    sta terminal
    sta terminal
    sta terminal
    sta terminal
    sta terminal
    ret

;fills array 2 with next generation
linelogic:
    ldi 60
    sta .count
    ldi lo(array_1) 
    sta .pointer1
    ldi hi(array_1) 
    sta .pointer1 + 1
    ldi lo(array_2) 
    sta .pointer2
    ldi hi(array_2) 
    sta .pointer2 + 1

    .loop:
        ldi 0
        sta .neighbours

        ;counts alive neighbours to the current cell
        ;neighbour 1
        dew .pointer1
        dew .pointer1
        ldr .pointer1
        add .neighbours
        sta .neighbours
        ;neighbour 2
        inw .pointer1
        ldr .pointer1
        add .neighbours
        sta .neighbours
        ;neighbour 3
        inw .pointer1
        inw .pointer1
        ldr .pointer1
        add .neighbours
        sta .neighbours
        ;neighbour 4
        inw .pointer1
        ldr .pointer1
        add .neighbours
        sta .neighbours
        ;sets pointer 1 back to original cell
        dew .pointer1
        dew .pointer1

        ;sets array 2 to proper value
        lda .neighbours
        ;checks for 2 neighbours
        cmi 2
        bne .trythree
        jmp .cellisalive

        ;checks for three neighbours
        .trythree:
        cmi 3
        bne .tryfour
        ldr .pointer1
        bnz .cellisdead
        jmp .cellisalive

        ;checks for four neighbours
        .tryfour:
        cmi 4
        bne .cellisdead
        ldr .pointer1
        bnz .cellisalive
        jmp .cellisdead

        ;sets cell to dead
        .cellisdead:
        ldi 0
        jmp .next

        ;sets cell to alive
        .cellisalive:
        ldi 1
        jmp .next

        .next:
        ;store cell state to array 2
        str .pointer2
        ;increemnt pointers to look at next cell and count
        inw .pointer1
        inw .pointer2
        dex .count
        bnz .loop
    ret

    .count: #res 1
    .pointer1: #res 2
    .pointer2: #res 2
    .neighbours: #res 1