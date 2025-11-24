; sock_accept.asm
; Wrapper for accept(fd, addr, addrlen)
; Syscall number = 43
; We call with addr = 0, addrlen = 0 to accept and ignore peer address.
; expects:
;  - RDI = fd
;  - RSI = addr (or 0)
;  - RDX = addrlen (or 0)
BITS 64
GLOBAL accept_sys
SECTION .text

accept_sys:
    mov rax, 43    ; syscall: accept
    syscall
    ret