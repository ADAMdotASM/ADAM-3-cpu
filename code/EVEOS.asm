#include "ruledef.asm"

msg:
#d "", 0x00
start_msg:
#d "\n --- EVE-OS ---\n", 0x00
help_msg:
#d "\n\nCommands:\nEsc: Restart\n", 0x00

input_buffer: #res 256

start:
    cal clear_terminal
    ldi lo(start_msg)
    psh
    ldi hi(start_msg)
    psh
    cal print_string
    main_loop:
        cal input_handler
        cal input_parser

        jmp main_loop
    

;psh null term pointer, prints
print_string:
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
;puts input into a buffer and handles commands
input_handler:
    ;initialise pointer
    ldi lo(input_buffer)
    sta .pointer
    ldi hi(input_buffer)
    sta .pointer + 1
    .loop:
    ;draw cursor
    sti 0x5f terminal
    ;loops until a character is entered
    .input_loop:
    din keyboard
    biz .input_loop
    ;erase cursor
    sti 0x08 terminal
    
    ;check for special chars
    ;check for enter
    cmi 0x0a
    beq .done
    ;check for escape
    cmi 0x1b
    beq error_handler
    ;check for backspace
    cmi 0x08
    bne .next1
    sti 0x08 terminal
    dew .pointer
    jmp .loop
    .next1:

    sta terminal
    str .pointer
    inw .pointer
    jmp .loop
    .done:
    ldi 0
    str .pointer
    sti 0x0a terminal
    ret

    .pointer: #res 2

;parses most recent line entered
input_parser:
    ret
;clears terminal
clear_terminal:
    ;saves a form feed to term: 0x0c
    sti 12 terminal
    ret
;invoke if ever an error, restarts the cpu without changing ram
error_handler:
    sti 0 0x0000
    jmp 0x0000