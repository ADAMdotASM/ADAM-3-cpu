#include "ruledef.asm"

start_msg:
#d "Wolfram's Elementary Automata\nEnter Rule (0-255):  ", 0x00
end_msg:
#d "\n\nPrint Complete, press any key to restart", 0x00
error_msg:
#d "\n\nError, please enter a valid rule\n(Please press any key to continue)", 0x00

start:
    cal clearscreen

    ldi lo(start_msg)
    psh
    ldi hi(start_msg)
    psh
    cal printstring

    intial_line:
        ;clear array 1 to clear previous session
        ldi 0
        psh
        ldi lo(array_1)
        psh
        ldi hi(array_1)
        psh
        ldi 60
        psh
        cal set_region
        ;set middle cell only to alive
        ldi 1
        sta array_1 + 30

    getrule:
        cal getnum
        sta rule

    sti 0x0a terminal

    
    main_loop: 
        ldi 30
        sta .count
        .loop:
            cal printarray1
            cal linelogic
            cal copyarray
            
            dex .count
            bnz .loop
        
    ldi lo(end_msg)
    psh
    ldi hi(end_msg)
    psh
    cal printstring
    cal wait_for_input
    jmp initialiseCPU


    .count: #res 1



rule: #res 1
array_buffer_l: #res 2
array_1: #res 60
array_buffer_m: #res 2
array_2: #res 60
array_buffer_h: #res 2

;sets a region of mem to first psh, psh lo(A), hi(A), length
set_region:
    pop
    sta .count
    pop
    sta .pointer + 1
    pop
    sta .pointer
    pop
    sta .loop + 1
    .loop:
        ldi 0
        str .pointer
        inw .pointer
        dex .count
        bne .loop
    ret
    .count: #res 1
    .pointer: #res 2

;gets byte input from user as decimal
getnum:
    ldi 0
    psh
    sta .val_return
    sta .digits_temp
    sta .digits_temp + 1
    sta .digits_temp + 2
    ldi 5
    sta .count
    ldi lo(.digits_temp)
    sta .pointer
    ldi hi(.digits_temp)
    sta .pointer + 1
    .inputloop:
        din keyboard
        biz .inputloop
        psh
        sta terminal
        cmi 0x0a
        bne .inputloop
    pop
    ;get last digit typed
    .convert_to_num_loop:
        pop
        biz .convert_digits
        cmi 0x3a
        bge .somethingbad
        cmi 0x30
        blt .somethingbad
        ;convert ascii code to num
        adi -48
        str .pointer
        inw .pointer
        dex .count
        bnz .convert_to_num_loop

    .convert_digits:
        ;digit
        lda .digits_temp 
        sta .val_return
        ;tens
        lda .digits_temp + 1
        lsh
        lsh
        lsh
        add .digits_temp + 1
        add .digits_temp + 1
        add .val_return
        sta .val_return
        ;hundreds
        lda .digits_temp + 2
        biz .done
        cmi 1
        bne .trytwo
        lda .val_return
        adi 100
        sta .val_return
        jmp .done
        .trytwo:
        cmi 2
        bne .somethingbad
        lda .val_return
        adi 200
        sta .val_return


    .done:
        lda .val_return
        ret
    .somethingbad:
        cal error_handler
        ret
    .count: #res 1
    .digits_temp: #res 3
    .val_return: #res 1
    .pointer: #res 2
    .temp: #res 1


;psh error code, corrects
error_handler:
    ldi lo(error_msg)
    psh
    ldi hi(error_msg)
    psh
    cal printstring
    cal wait_for_input
    sti 0 0x0000
    jmp initialiseCPU
    ret
;halts program until any input is given
wait_for_input:
    din keyboard
    biz wait_for_input
    ret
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
;prints array 1 to the terminal, a 0 becomes a space and a 1 becomes a *
printarray1:
        sti "!" terminal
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
            sti 0x2a terminal
            .next:
            inw .pointer
            dex .count
            bnz .loop

        sti "!" terminal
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
    ;saves a form feed to term: 0x0c
    sti 12 terminal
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
            ;stores the neighbourhood state as a number from 0-7, stores to .neighbours
            ;if cell alive, causes carry, 1 is shifted into bottom of neighbours
            .left_cell:
            dew .pointer1
            ldr .pointer1
            adi 255
            lda .neighbours
            rol
            sta .neighbours
            .middle_cell:
            inw .pointer1
            ldr .pointer1
            adi 255
            lda .neighbours
            rol
            sta .neighbours
            .right_cell:
            inw .pointer1
            ldr .pointer1
            adi 255
            lda .neighbours
            rol
            sta .neighbours

            ;takes the state of the neighbours and shifts an initial 1 that many times
            ldi 1
            .loopinner:
                pax .neighbours
                biz .determine_cell_state
                dex .neighbours
                lsh 
                jmp .loopinner
            
            .determine_cell_state:
            and rule
            biz .cellisdead
            ldi 1
            jmp .next
            .cellisdead:
            ldi 0    
            .next:
            ;store cell state to array 2
            str .pointer2
            ;increemnt pointers to look at next cell and count
            inw .pointer2
            dex .count
            bnz .loop
        ret

        .count: #res 1
        .pointer1: #res 2
        .pointer2: #res 2
        .neighbours: #res 1