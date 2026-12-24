; 6k for code
#bankdef code {
	bits = 8
    addr = 0x00000
    addr_end = 0x1800
    outp = 8 * 0x0
}
; 2k for inizialized data
#bankdef data {
	bits = 8
    addr = 0x1800
	addr_end = 0x2000
    outp = 8 * 0x1800
}

; 52k uninizialized data
#bankdef bss {
	bits = 8
    addr = 0x2000
    addr_end = 0xF000
}

; 3.25k stack
#bankdef stack {
	bits = 8
    addr = 0xF000
    addr_end = 0xFD00
}
; io space (theoreticly only until 0xFE00 because of hardware stack)
#bankdef io {
	bits = 8
    addr = 0xFD00
    addr_end = 0x10000
}

#bank code