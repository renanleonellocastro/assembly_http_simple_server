; io_close.asm
; Wrapper for close(fd)
; Syscall number = 3
; expects:
;  - RDI = fd
BITS 64
GLOBAL close_sys
SECTION .text

close_sys:
    mov rax, 3     ; syscall: close
    syscall
    ret
