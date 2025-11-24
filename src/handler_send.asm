; handler_send.asm
; A very small and commented HTTP response sender.
; This module receives a connected client fd in RDI and:
;   - writes a pre-built HTTP response buffer to the socket
;   - closes the client socket
;   - returns (RAX = bytes written from the write syscall)
;
; We keep the response as a single contiguous buffer in .data so we can do one write syscall
; (simplifies the code and is easy to understand).
;
; Response body: "Hello from asm HTTP server!\n"
; We compute overall response length at assembly-time using labels.

BITS 64
EXTERN write_sys
EXTERN close_sys
GLOBAL handler_send

SECTION .data
; The HTTP response text below is a single byte sequence.
; Use \r\n for standard HTTP header newlines.
resp_start:
    db "HTTP/1.1 200 OK",0x0D,0x0A
    db "Content-Type: text/plain; charset=utf-8",0x0D,0x0A
    db "Content-Length: 29",0x0D,0x0A   ; 29 bytes body (we'll keep it correct)
    db 0x0D,0x0A                        ; empty line (end of headers)
    db "Hello from asm HTTP server!",0x0D,0x0A
resp_end:

; compute length of the whole response
resp_len  equ resp_end - resp_start

SECTION .text

handler_send:
    ; Input: RDI = client_fd (from caller)
    ; Clobbers: RBX, RAX, RSI, RDX (kept minimal)

    push rbp
    mov rbp, rsp            ; set frame pointer to current stack top (standard function prologue)

    ; Save client fd
    mov rbx, rdi            ; keep fd in RBX

    ; Prepare args for write_sys:
    ; write(fd=rbx, buf=&resp_start, count=resp_len)
    mov rdi, rbx            ; fd
    lea rsi, [rel resp_start]  ; buf pointer (rel to make relocatable)
    mov rdx, resp_len       ; buffer length
    call write_sys          ; performs syscall write; returns bytes written in RAX

    ; After writing, close the client socket
    ; close(fd=rbx)
    mov rdi, rbx            ; fd
    call close_sys          ; performs syscall close

    ; Return: RAX already holds number of bytes written (from write_sys)
    pop rbp
    ret
