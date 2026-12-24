; Takes a brainfuck program from the user and compiles it into native code
; limitations:
;    - no backspace support, since the program is directly compiled into memory
;    - the space for the compiled program can be changed below
;    - loops can only be nested 128 times, since the loop stack is only 256 bytes
;    - the cells are 8 bit, so 256 values per cell 
;    - the amount of cells can be changed below
;    - the data pointer does not wrap around, so dont move it outside of the data buffer
;
; Written by Oliver S. 2026

available_code_space = 4096        ; change this to change the space available for the compiled program
available_program_data_space = 256 ; change this to change the amount of cells the program can use

#include "../ruledef.asm"
#include "pseudo_instructions.asm"
#include "helperfunctions.asm"


; --- global initzialized variables ----
start_msg:
#d "\ntype in bf program and press enter to run, no backspace support (u have to restart if u make a mistake)\n", 0`8
prog_run_msg:
#d "\nprogram compiled, running now\n", 0`8
prog_return_msg:
#d "\nprogram returned\n", 0`8

; --- global uninitzialized variables ---
; used for compiling
loop_stack_ptr: #res 2
#align 8 * 256
prog_loop_stack: #res 256

; where the compiled code of the program resides
prog_code_buf_ptr: #res 2
prog_code_buf: #res available_code_space
.size = $ - prog_code_buf    ; size of the buffer

; stuff the programm will use at runtime
prog_data_ptr: #res 2
prog_data_buf: #res available_program_data_space
    .size = $ - prog_data_buf


; --- program entry point ---
start:
    ; print start message
    pwi start_msg
    cal printstring_alt

    ; compile the program from user input
    cal get_code
    
    ; prepare data field
    cal prepare_for_run

    ; run the compiled program
    pwi prog_run_msg
    cal printstring_alt
    
    cal prog_code_buf
    
    ; if the program returns, reset
    pwi prog_return_msg
    cal printstring_alt
    
    jmp start


get_code:
    ; initzialize code and loop stack pointer
    sti lo(prog_code_buf), prog_code_buf_ptr
    sti hi(prog_code_buf), prog_code_buf_ptr + 1

    sti 0, loop_stack_ptr
    sti hi(prog_loop_stack), loop_stack_ptr + 1

    .loop:
        ; wait for input
        cal wait_in
        pop

        ; check for the program characters
        cmi "+"
        beq .handle_plus
        cmi "-"
        beq .handle_minus
        cmi ">"
        beq .handle_right
        cmi "<"
        beq .handle_left
        cmi ","
        beq .handle_in
        cmi "."
        beq .handle_out
        cmi "["
        beq .handle_loop_start
        cmi "]"
        beq .handle_loop_end
        cmi "\n"
        beq .handle_end
        jmp .loop



    .handle_plus:
        sta terminal
        ; copy the plus_code block
        pwi plus_code
        phi plus_code.size
        cal copy_code_block
        jmp .loop

    .handle_minus:
        sta terminal
        ; copy the minus_code block
        pwi minus_code
        phi minus_code.size
        cal copy_code_block
        jmp .loop

    .handle_right:
        sta terminal
        ; copy the right_code block
        pwi right_code
        phi right_code.size
        cal copy_code_block
        jmp .loop

    .handle_left:
        sta terminal
        ; copy the left_code block
        pwi left_code
        phi left_code.size
        cal copy_code_block
        jmp .loop

    .handle_in:
        sta terminal
        ; copy the in_code block
        pwi in_code
        phi in_code.size
        cal copy_code_block
        jmp .loop

    .handle_out:
        sta terminal
        ; copy the out_code block
        pwi out_code
        phi out_code.size
        cal copy_code_block
        jmp .loop
        
    .handle_loop_start:
        sta terminal
        ; copy the out_code block
        pwi loop_start_code
        phi loop_start_code.size
        cal copy_code_block

        ; push the next characters instruction address on the stack (msb first)
        lda prog_code_buf_ptr + 1
        str loop_stack_ptr
        inw loop_stack_ptr

        lda prog_code_buf_ptr
        str loop_stack_ptr
        inw loop_stack_ptr

        jmp .loop

    .handle_loop_end:
        sta terminal
        ; copy the out_code block
        pwi loop_end_code
        phi loop_end_code.size
        cal copy_code_block
        ; here is the interesting part
        

        ; get the opening backets address from the stack
        dew loop_stack_ptr
        ldr loop_stack_ptr
        sta .opening_adr

        dew loop_stack_ptr
        ldr loop_stack_ptr
        sta .opening_adr + 1

        ; save current instruction address
        mov prog_code_buf_ptr,     .closing_adr
        mov prog_code_buf_ptr + 1, .closing_adr + 1
        
        ; replace address in closing bracket
        ; replace low byte
        dew .closing_adr
        lda .opening_adr + 1
        str .closing_adr
        
        ; replace high byte
        dew .closing_adr
        lda .opening_adr
        str .closing_adr

        ; now replaceing the address in the opening bracket
        ; replace low byte
        dew .opening_adr
        lda prog_code_buf_ptr + 1
        str .opening_adr

        ; replace high byte
        dew .opening_adr
        lda prog_code_buf_ptr
        str .opening_adr

        jmp .loop

    .handle_end:
        ; add return instruction to the end of the compiled code
        ldi $16
        str prog_code_buf_ptr
        ret

    .opening_adr: #res 2
    .closing_adr: #res 2

; copies a code block to the program code buffer. push in the following order: code block msb, code block lsb, size of the code block
copy_code_block:
    pox .length
    ; copy block
    phw prog_code_buf_ptr
    phx .length
    cal copy
    ; advance prog code buffer pointer
    lda prog_code_buf_ptr
    add .length
    sta prog_code_buf_ptr
    bnc .end
    inx prog_code_buf_ptr + 1
    .end:
    ret

    .length: #res 1


; here are the code blocks the compiled program will be made of 
; each character will be translated into one of these blocks
plus_code:
    ldr prog_data_ptr
    inc
    str prog_data_ptr
    .size = $ - plus_code

minus_code:
    ldr prog_data_ptr
    dec
    str prog_data_ptr
    .size = $ - minus_code

right_code:
    inw prog_data_ptr
    .size = $ - right_code

left_code:
    dew prog_data_ptr
    .size = $ - left_code

in_code:
    cal wait_in
    pop
    str prog_data_ptr
    .size = $ - in_code

out_code:
    ldr prog_data_ptr
    sta terminal
    .size = $ - out_code

loop_start_code:
    ldr prog_data_ptr
    cmi 0
    beq 0xFFFF ; placeholder, gets replaced when closing bracket is found
    .size = $ - loop_start_code
    
loop_end_code:
    ldr prog_data_ptr
    cmi 0
    bne 0xFFFF ; will be filled in with opening bracket address
    .size = $ - loop_end_code

; zeros the data field and sets data pointer to 0
prepare_for_run:
    ; zero out the data buffer
    sti lo(prog_data_buf), prog_data_ptr
    sti hi(prog_data_buf), prog_data_ptr + 1

    .loop:
        ldi 0
        str prog_data_ptr
        inw prog_data_ptr

        ; have we reached the end of the buffer?
        lda prog_data_ptr + 1
        cmi hi(prog_data_buf + prog_data_buf.size)
        bne .loop
        lda prog_data_ptr
        cmi lo(prog_data_buf + prog_data_buf.size)
        bne .loop

    ; prepare the data buffer pointer for the program
    sti lo(prog_data_buf), prog_data_ptr
    sti hi(prog_data_buf), prog_data_ptr + 1

    ret

; waits for byte from input, returns on stack
wait_in:
    din keyboard
    cmi 0
    beq wait_in
    psh
    ret