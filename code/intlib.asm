;integer maths library, 4 bytes with first being decimal, last bit is sign

#ruledef{
    copy_int {src: u16}{dest: u16} => asm{
        ldw {src}
        stw {dest}
        ldw {src} + 2
        stw {dest} + 2
    }

    inc_int {a: u16} => asm{
        inw {a} 
        bnc next
        inw {a} + 2
        next:
    }

    dec_int {a: u16} => asm{
        dew {a}
        bic next
        dew {a} + 2
        next:
    }

    neg_int {a: u16} => asm{
        ivx {a}
        ivx {a} + 1
        ivx {a} + 2
        ivx {a} + 3
        inc_int {a}
    }
}


