; sock_setsockopt.asm
; Wrapper for setsockopt syscall.
; setsockopt(fd, level, optname, optval_ptr, optlen)
; Syscall number = 54
;
; For syscalls with >3 args, Linux places the 4th arg in R10, 5th in R8, 6th in R9.
; So this wrapper expects:
; - RDI = fd
; - RSI = level
; - RDX = optname
; - R10 = optval_ptr
; - R8  = optlen
BITS 64
GLOBAL setsockopt_sys
SECTION .text

setsockopt_sys:
    mov rax, 54    ; syscall: setsockopt
    syscall
    ret
