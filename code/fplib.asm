;fixed point 8.8 library, first byte is before decimal point, second byte is after

#ruledef{
    ;copies a to b 
    fp_copy {a: u16}{b: u16} => asm{
        mov {a} {b} 
        mov {a}+1 {b}+1
    }
}