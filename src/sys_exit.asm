; sys_exit.asm
; Wrapper for exit(status)
; Syscall number = 60
; expects:
;  - RDI = status
BITS 64
GLOBAL exit_sys
SECTION .text

exit_sys:
    mov rax, 60    ; syscall: exit
    syscall
    ; no return
