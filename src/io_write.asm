; io_write.asm
; Wrapper for write(fd, buf, count)
; Syscall number = 1
; expects:
;  - RDI = fd
;  - RSI = buf
;  - RDX = count
BITS 64
GLOBAL write_sys
SECTION .text

write_sys:
    mov rax, 1     ; syscall: write
    syscall
    ret
