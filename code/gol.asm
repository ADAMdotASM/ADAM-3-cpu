#include "ruledef.asm"

array1 = 0x1000
array2 = 0x2000
screenwidth = 60
screenheight = 20

start:
    initial_state:
        cal wait_for_input
        cal input_handler
    mainloop:
        cal print_array
        cal array_logic
        cal copy_array
        inx epoch
        jmp mainloop
halt:
    jmp halt

epoch: #res 1

;copies array 2 into array 1
copy_array:
    ldi lo(array2)
    psh
    ldi hi(array2)
    psh
    ldi lo(array1)
    psh
    ldi hi(array1)
    psh
    ldi screenwidth
    psh
    ldi screenheight
    psh
    cal copy_block
    ret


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

;halts program until any input is given
wait_for_input:
    inw prng_seed
    din keyboard
    biz wait_for_input
    ret
;gets user input to determine first state
input_handler:
    ldi lo(array1)
    sta .pointer
    ldi hi(array1)
    sta .pointer + 1
    ldi screenheight
    sta .count + 1
    ldi screenwidth
    sta .count
    sta .temp
    .loop:
    cal prng
    ani 0x01
    str .pointer

    inw .pointer
    dex .count
    bnz .loop
    lda .temp
    sta .count
    dex .count + 1
    bnz .loop

    ret
    .count: #res 2
    .pointer: #res 2
    .temp: #res 1
    ret
;prints A to term as base 10
print_num:
    psh
    inx .counter2
    ldi 0 
    sta .counter
    pop
    .loop:
    cmi 10
    blt .done
    adi -10
    inx .counter
    jmp .loop
        
    .done:
    adi 0x30
    psh
    
    lda .counter
    bnz print_num

    .loop2:
    pop
    sta terminal
    dex .counter2
    bnz .loop2
    ret

    .counter: #res 1
    .counter2: #d8 0

;carries out all game logic on each cell and stores to array 2
array_logic:
    ldi screenwidth
    sta .count
    sta .temp
    ldi screenheight
    sta .count + 1

    ldi lo(array1)
    sta .pointerA
    ldi hi(array1)
    sta .pointerA + 1
    ldi lo(array2)
    sta .pointerB
    ldi hi(array2)
    sta .pointerB + 1

    .loop:
    ;saves state of each cell in next epoch to array 2
    ;save current cell state for future check
    ldr .pointerA
    sta .current_cell_state
    ;point at top row of neighbours
    lda .pointerA
    ;adi -59
    adi -(screenwidth - 1)
    sta .pointerA
    dxc .pointerA + 1

    ldr .pointerA
    add .neighbours
    sta .neighbours
    dew .pointerA
    ldr .pointerA
    add .neighbours
    sta .neighbours
    dew .pointerA
    ldr .pointerA
    add .neighbours
    sta .neighbours

    ;point at middle row
    lda .pointerA
    ;adi 62
    adi screenwidth + 2
    sta .pointerA
    ixc .pointerA + 1

    ldr .pointerA
    add .neighbours
    sta .neighbours
    dew .pointerA
    dew .pointerA
    ldr .pointerA
    add .neighbours
    sta .neighbours
    
    ;point at bottom row
    lda .pointerA
    ;adi 62
    adi screenwidth + 2
    sta .pointerA
    ixc .pointerA + 1

    ldr .pointerA
    add .neighbours
    sta .neighbours
    dew .pointerA
    ldr .pointerA
    add .neighbours
    sta .neighbours
    dew .pointerA
    ldr .pointerA
    add .neighbours
    sta .neighbours

    ;pointer A back to original cell + 1
    lda .pointerA
    ;adi -58
    adi -(screenwidth-2)
    sta .pointerA
    dxc .pointerA + 1
    
    ;determines whether alive or dead next epoch
    lda .neighbours
    cmi 3
    beq .cellisalive
    cmi 2
    bne .cellisdead
    lda .current_cell_state
    bnz .cellisalive

    .cellisdead:
    ldi 0
    jmp .loopdone


    .cellisalive:
    ldi 1

    .loopdone:
    ;stores cell state to array b
    str .pointerB
    ;reset neighbour count to 0
    ldi 0
    sta .neighbours
    ;increments pointer B to look at nmext cell
    inw .pointerB
    ;loops using a 2 byte counter and a temp byte
    dex .count
    bnz .loop
    lda .temp
    sta .count
    dex .count + 1
    bnz .loop

    ret

    .count: #res 2
    .pointerA: #res 2
    .pointerB: #res 2
    .temp: #res 1
    .neighbours: #res 1
    .current_cell_state: #res 1

;handles printing of array 1 to terminal
print_array:
    ;saves a form feed to term: 0x0c
    sti 12 terminal
    ;line feed
    ldi 0x0a
    sta terminal
    ;prints epoch number
    sti "E" terminal
    sti "p" terminal
    sti "o" terminal
    sti "c" terminal
    sti "h" terminal
    sti ":" terminal
    sti " " terminal
    lda epoch
    cal print_num
    ;line feed
    ldi 0x0a
    sta terminal
    sta terminal

    ;prints array 1
    ldi lo(array1)
    psh
    ldi hi(array1)
    psh
    ldi screenwidth
    psh
    ldi screenheight
    psh
    cal print_block

    ret

;prints a fixed length of data from src to terminal: psh ptr to source,  psh length (word)
print_block:
    pop
    sta .count + 1
    pop
    sta .count
    sta .temp
    pop
    sta .pointer + 1
    pop
    sta .pointer

    .loop:
    ;get current and print
    ldr .pointer
    bnz .cellisalive
    ldi "."
    jmp .loopclose
    .cellisalive:
    ldi "@"
    .loopclose:
    ;loops using a 2 byte counter and a temp byte
    sta terminal
    inw .pointer
    dex .count
    bnz .loop
    lda .temp
    sta .count
    sti 0x0a terminal
    dex .count + 1
    bnz .loop

    ret
    .count: #res 2
    .pointer: #res 2
    .temp: #res 1

;copies a fixed length of data from src to dest: psh ptr to src, psh ptr to dest, psh length (word)
copy_block:
    pop
    sta .count + 1
    pop
    sta .count
    sta .temp

    pop
    sta .pointerB + 1
    pop
    sta .pointerB

    pop
    sta .pointerA + 1
    pop
    sta .pointerA

    .loop:
    ldr .pointerA
    str .pointerB
    inw .pointerA
    inw .pointerB

    dex .count
    bnz .loop
    lda .temp
    sta .count
    dex .count + 1
    bnz .loop

    ret
    .count: #res 2
    .temp: #res 1
    .pointerA: #res 2
    .pointerB: #res 2