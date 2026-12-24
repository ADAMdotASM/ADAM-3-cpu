#once

; not yet implemented instructions
#ruledef {
    phi {value: i8} => asm {
        ldi {value}
        psh
    }
    phx {address: u16} => asm {
        lda {address}
        psh
    }
    pox {address: u16} => asm  {
        pop
        sta {address}
    }
}
#ruledef {
    pwi {value: i16} => asm {
        ; since the stack grows towards lower memory addresses, pushing the MSB first will lead to the word being stored LSB first. 
        phi hi({value})
        phi lo({value})
    }
    phw {address: u16} => asm {
        ; since the stack grows towards lower memory addresses, pushing the MSB first will lead to the word being stored LSB first. 
        phx {address} + 1
        phx {address}
    }
    pow {address: u16} => asm {
        pox {address}
        pox {address} + 1
    }
}

; existing instructions with alternative syntax
#ruledef {
    mov {src: u16},{dest: u16} => 0x2c @ $le(src) @ $le(dest)
    sti {value: i8},{dest: u16} => 0x1c @ value @ $le(dest)
}