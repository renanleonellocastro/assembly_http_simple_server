; sock_bind.asm
; Wrapper for bind syscall:
; bind(fd, sockaddr_ptr, addrlen)
; Syscall number = 49
;
; expects:
; - RDI = fd
; - RSI = sockaddr pointer
; - RDX = addrlen
BITS 64
GLOBAL bind_sys
SECTION .text

bind_sys:
    mov rax, 49    ; syscall: bind
    syscall
    ret
