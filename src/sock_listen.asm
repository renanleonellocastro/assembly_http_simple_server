; sock_listen.asm
; Wrapper for listen(fd, backlog)
; Syscall number = 50
; expects:
;  - RDI = fd
;  - RSI = backlog
BITS 64
GLOBAL listen_sys
SECTION .text

listen_sys:
    mov rax, 50    ; syscall: listen
    syscall
    ret
