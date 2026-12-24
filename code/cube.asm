#include "ruledef.asm"
#include "fplib.asm"
#include "trig_LUT.asm"

screen_buffer = 0x1000
screen_width = 38
screen_height = 22
angle_change = 5

start:
    initialise_points:
        sti -2 point1 + 1
        sti -2 point1 + 3

        sti 2 point2 + 1
        sti -1 point2 + 3
        ;sti 0x80 point2 + 2

        sti 1 point3 + 1
        sti 1 point3 + 3

        sti -1 point4 + 1
        sti 1 point4 + 3
        
    mainloop:
        cal apply_rotation
        cal apply_scale
        cal apply_translation
        

        cal clear_screen
        cal drawing_routine
        cal display

        inx frame
        ldi angle_change
        adx theta
        jmp mainloop

halt


theta: #res 1
frame: #res 1
point1: #res 4
point2: #res 4
point3: #res 4
point4: #res 4

point_corrected1: #res 4
point_corrected2: #res 4
point_corrected3: #res 4
point_corrected4: #res 4

;prints Acc to terminal as hex
printByte:
    psh
    psh
    rsh
    rsh
    rsh
    rsh
    cal printHex
    printHex:
        ani 0x0f
        cmi 0x0a
        blt .number
        adi 0x07
    .number:
        adi 0x30
        sta terminal
        pop
        ret
;translates each point so 0,0 is at the centre of the screen
apply_translation:
    ;add x offset into each point
    ldi screen_width / 2
    adx point_corrected1 + 1
    adx point_corrected2 + 1
    adx point_corrected3 + 1
    adx point_corrected4 + 1

    ;add y offset into each point
    ldi screen_height / 2
    adx point_corrected1 + 3
    adx point_corrected2 + 3
    adx point_corrected3 + 3
    adx point_corrected4 + 3

    ret
;scales each point by 4
apply_scale:
    ;x points
    slx point_corrected1 
    rlx point_corrected1 + 1
    slx point_corrected1
    rlx point_corrected1 + 1

    slx point_corrected2
    rlx point_corrected2 + 1
    slx point_corrected2
    rlx point_corrected2 + 1

    slx point_corrected3
    rlx point_corrected3 + 1
    slx point_corrected3
    rlx point_corrected3 + 1

    slx point_corrected4
    rlx point_corrected4 + 1
    slx point_corrected4
    rlx point_corrected4 + 1

    ;y points
    slx point_corrected1 + 2
    rlx point_corrected1 + 3
    slx point_corrected1 + 2
    rlx point_corrected1 + 3

    slx point_corrected2 + 2
    rlx point_corrected2 + 3
    slx point_corrected2 + 2
    rlx point_corrected2 + 3

    slx point_corrected3 + 2
    rlx point_corrected3 + 3
    slx point_corrected3 + 2
    rlx point_corrected3 + 3

    slx point_corrected4 + 2
    rlx point_corrected4 + 3
    slx point_corrected4 + 2
    rlx point_corrected4 + 3

    ret

    
;takes each point and rotates them around the origin by theta
apply_rotation:
    ;gets sin of current angle
    ldi lo(sin)
    sta .sin_pointer
    ldi hi(sin)
    sta .sin_pointer + 1
    lda theta
    rsh
    rsh
    rsh
    adx .sin_pointer
    ixc .sin_pointer + 1
    ldr .sin_pointer

    
    
    mov point1 point_corrected1
    mov point2 point_corrected2
    mov point3 point_corrected3
    mov point4 point_corrected4

    mov point1 + 1 point_corrected1 + 1
    mov point2 + 1 point_corrected2 + 1
    mov point3 + 1 point_corrected3 + 1
    mov point4 + 1 point_corrected4 + 1

    mov point1 + 2 point_corrected1 + 2
    mov point2 + 2 point_corrected2 + 2
    mov point3 + 2 point_corrected3 + 2
    mov point4 + 2 point_corrected4 + 2

    mov point1 + 3 point_corrected1 + 3
    mov point2 + 3 point_corrected2 + 3
    mov point3 + 3 point_corrected3 + 3
    mov point4 + 3 point_corrected4 + 3

    ret
    .sin_pointer: #res 2
    .cos_pointer: #res 2

;handles all screen drawing
drawing_routine:
    lda point_corrected1 + 1
    psh
    lda point_corrected1 + 3
    psh
    lda point_corrected2 + 1
    psh
    lda point_corrected2 + 3
    psh
    cal draw_line

    lda point_corrected2 + 1
    psh
    lda point_corrected2 + 3
    psh
    lda point_corrected3 + 1
    psh
    lda point_corrected3 + 3
    psh
    cal draw_line

    lda point_corrected3 + 1
    psh
    lda point_corrected3 + 3
    psh
    lda point_corrected4 + 1
    psh
    lda point_corrected4 + 3
    psh
    cal draw_line

    lda point_corrected4 + 1
    psh
    lda point_corrected4 + 3
    psh
    lda point_corrected1 + 1
    psh
    lda point_corrected1 + 3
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
    .end:
    ret
    .pointer: #res 2
    .x: #res 1
    .y: #res 1

;halts program until any input is given
wait_for_input:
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
    sti "." terminal
    sti " " terminal
    jmp .loopdone
    .pixelon:
    sti "#" terminal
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