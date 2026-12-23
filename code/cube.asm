#include "ruledef.asm"

screen_buffer = 0x1000
screen_width = 38
screen_height = 22

start:
    
    mainloop:
        cal clear_screen
        cal drawing_routine
        cal display

        inx frame
        cal wait_for_input
        jmp mainloop

halt:
    jmp halt


frame: #res 1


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
;handles all screen drawing
drawing_routine:
    ldi 5
    psh
    ldi 3
    psh
    ldi 14
    psh
    ldi 20
    psh
    cal draw_line
    ldi 14
    psh
    ldi 20
    psh
    ldi 24
    psh
    ldi 8
    psh
    cal draw_line
    ldi 24
    psh
    ldi 8
    psh
    ldi 5
    psh
    ldi 3
    psh
    cal draw_line
    ret

;cal to return the abs value of A
abs:
    pas
    bpo .done
    neg
    .done:
    ret
;sets entire screen buffer to 0
clear_screen:
    ldi lo(screen_buffer)
    sta .pointer
    ldi hi(screen_buffer)
    sta .pointer + 1
    ldi screen_width
    sta .count
    sta .temp
    ldi screen_height
    sta .count + 1
    .loop:
    ldi 0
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

;bressenhams line algorithm plots line from x1,y1 to x2,y2 to the screen: psh x0, y0, x1, y1
draw_line:
    pop
    sta .y1
    pop
    sta .x1
    pop
    sta .y0
    pop
    sta .x0

    lda .x1
    sub .x0
    cal abs
    sta .temp

    lda .y1
    sub .y0
    cal abs

    ;abs(dy) - abs(dx)
    cmp .temp
    bge .draw_line_V

    .draw_line_H:
        ;swap points if x0 > x1
        lda .x1
        cmp .x0
        bge ..calculate_deltas

        lda .x0
        sta .temp
        lda .x1
        sta .x0
        lda .temp
        sta .x1

        lda .y0
        sta .temp
        lda .y1
        sta .y0
        lda .temp
        sta .y1

        ..calculate_deltas:
        lda .x1
        sub .x0
        sta .dx

        lda .y1
        sub .y0
        sta .dy

        ..calculate_dir:
        lda .dy
        bpo ..pos_dir
        ldi -1
        sta .dir
        lda .dy
        neg
        sta .dy
        jmp ..loop_init 
        ..pos_dir:
        ldi 1
        sta .dir

        ..loop_init:
        lda .dx
        biz ..done
        lsh
        sta .double_dx
        lda .x0
        sta .x
        lda .y0
        sta .y
        lda .dy
        lsh
        sta .double_dy
        sub .dx
        sta .p


        ;loop through dx + 1 times
        inx .dx
        ..loop:
        ;plot pixel
        lda .x 
        psh
        lda .y
        psh
        cal plot_pixel

        ;check if p is positive
        lda .p
        bng ..loop_done
        ;logic for if p is positive
        sub .double_dx
        sta .p 
        lda .y 
        add .dir
        sta .y 

        ..loop_done:
        ;increment p
        lda .p
        add .double_dy
        sta .p
        ;count
        inx .x
        dex .dx
        bnz ..loop

        ..done:
        ret
    
    .draw_line_V:
        ;swap points if x0 > x1
        lda .y1
        cmp .y0
        bge ..calculate_deltas

        lda .x0
        sta .temp
        lda .x1
        sta .x0
        lda .temp
        sta .x1

        lda .y0
        sta .temp
        lda .y1
        sta .y0
        lda .temp
        sta .y1

        ..calculate_deltas:
        lda .x1
        sub .x0
        sta .dx

        lda .y1
        sub .y0
        sta .dy

        ..calculate_dir:
        lda .dx
        bpo ..pos_dir
        ldi -1
        sta .dir
        lda .dx
        neg
        sta .dx
        jmp ..loop_init 
        ..pos_dir:
        ldi 1
        sta .dir

        ..loop_init:
        lda .dy
        biz ..done
        lsh
        sta .double_dy
        lda .x0
        sta .x
        lda .y0
        sta .y
        lda .dx
        lsh
        sta .double_dx
        sub .dy
        sta .p


        ;loop through dx + 1 times
        inx .dy
        ..loop:
        ;plot pixel
        lda .x 
        psh
        lda .y
        psh
        cal plot_pixel

        ;check if p is positive
        lda .p
        bng ..loop_done
        ;logic for if p is positive
        sub .double_dy
        sta .p 
        lda .x
        add .dir
        sta .x

        ..loop_done:
        ;increment p
        lda .p
        add .double_dx
        sta .p
        ;count
        inx .y
        dex .dy
        bnz ..loop

        ..done:
        ret

    .x0: #res 1
    .y0: #res 1
    .x1: #res 1
    .y1: #res 1
    .dx: #res 1
    .dy: #res 1
    .double_dx: #res 1
    .double_dy: #res 1
    .x: #res 1
    .y: #res 1
    .p: #res 1
    .temp: #res 1
    .dir: #res 1

;psh x, psh y, plots to screen buffer
plot_pixel:
    pop
    sta .y
    pop
    sta .x

    ldi lo(screen_buffer)
    sta .pointer
    ldi hi(screen_buffer)
    sta .pointer + 1

    lda .y
    biz .done
    ldi 0
    .loop:
    adi screen_width
    ixc .pointer + 1
    dex .y
    bnz .loop
    
    .done:
    add .x 
    ixc .pointer + 1
    sta .pointer

    ldi 1
    str .pointer
    ret
    .pointer: #res 2
    .x: #res 1
    .y: #res 1

;halts program until any input is given
wait_for_input:
    inw prng_seed
    din keyboard
    biz wait_for_input
    ret
;handles all display logic
display:
    ;clears terminal
    sti 12 terminal
    ;prints header
    sti "F" terminal
    sti "r" terminal
    sti "a" terminal
    sti "m" terminal
    sti "e" terminal
    sti ":" terminal
    sti " " terminal
    lda frame
    cal print_num
    sti 0x0a terminal
    cal draw_screen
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

;copies the screen to the terminal
draw_screen:
    ldi lo(screen_buffer)
    sta .pointer
    ldi hi(screen_buffer)
    sta .pointer + 1
    ldi screen_width
    sta .count
    sta .temp
    ldi screen_height
    sta .count + 1
    .loop:
    ldr .pointer
    bnz .pixelon
    ;sti "." terminal
    sti " " terminal
    jmp .loopdone
    .pixelon:
    ;sti "#" terminal
    sti "#" terminal
    .loopdone:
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