; sys_fork.asm
; Simple wrapper for fork() syscall.
; syscall number = 57 on x86_64 Linux
; No args; returns:
;  - in parent: child's pid (>0)
;  - in child: 0
;  - on error: -errno
BITS 64
GLOBAL fork_sys
SECTION .text

fork_sys:
    mov rax, 57     ; syscall: fork
    syscall
    ret
