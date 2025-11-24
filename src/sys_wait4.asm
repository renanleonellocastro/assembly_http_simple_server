; sys_wait4.asm
; Wrapper for wait4(pid, status_ptr, options, rusage_ptr)
; Syscall number = 61
; We'll call with:
;   pid = -1        (wait for any child)
;   status_ptr = 0  (we don't collect status)
;   options = 1     (WNOHANG) -> non-blocking
;   rusage_ptr = 0
;
; Conventions:
;   rdi = pid
;   rsi = status_ptr
;   rdx = options
;   r10 = rusage_ptr
; returns pid of reaped child (>0), 0 if none (WNOHANG), or -errno
BITS 64
GLOBAL wait4_sys
SECTION .text

wait4_sys:
    mov rax, 61     ; syscall: wait4
    syscall
    ret
