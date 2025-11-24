; sock_socket.asm
; Thin wrapper around the socket syscall.
; Syscall numbers for x86_64 Linux:
;   socket(domain, type, protocol) -> rax (fd or -errno)
;   syscall number = 41
;
; Calling convention for this wrapper:
; - caller places domain in RDI, type in RSI, protocol in RDX
; - call socket_sys
; - returned fd in RAX
BITS 64
GLOBAL socket_sys
SECTION .text

socket_sys:
    ; rdi = domain (e.g. AF_INET = 2)
    ; rsi = type   (e.g. SOCK_STREAM = 1)
    ; rdx = protocol (usually 0)
    mov rax, 41        ; syscall: socket
    syscall
    ret
