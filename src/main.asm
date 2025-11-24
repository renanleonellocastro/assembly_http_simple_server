; main.asm
; Accept loop with fork-per-connection and non-blocking reaping of children.
;
; High-level:
;  - create server socket
;  - setsockopt SO_REUSEADDR
;  - bind/listen
;  - loop:
;      client = accept(...)
;      if client < 0: continue
;      pid = fork()
;      if pid == 0:        ; child
;          handler_send(client)
;          exit(0)
;      else                ; parent
;          close(client)
;          wait4(-1, NULL, WNOHANG, NULL)  ; reap any finished children (non-blocking)
;          continue
;
; Notes:
;  - This is intentionally simple and easy to read.
;  - Uses pure syscalls wrappers (one function per file).
BITS 64
EXTERN socket_sys
EXTERN setsockopt_sys
EXTERN bind_sys
EXTERN listen_sys
EXTERN accept_sys
EXTERN close_sys
EXTERN exit_sys
EXTERN handler_send
EXTERN sockaddr_in_ptr
EXTERN fork_sys
EXTERN wait4_sys

SECTION .text
GLOBAL _start

_start:
    ; ---------- 1) create server socket ----------
    mov rdi, 2          ; AF_INET
    mov rsi, 1          ; SOCK_STREAM
    xor rdx, rdx        ; protocol = 0
    call socket_sys
    cmp rax, 0
    js .fatal_no_socket
    mov r12, rax        ; server_fd -> r12 (callee-saved register)

    ; ---------- 2) setsockopt(SO_REUSEADDR) ----------
    mov rdi, r12        ; fd
    mov rsi, 1          ; SOL_SOCKET
    mov rdx, 2          ; SO_REUSEADDR
    ; 4th arg -> R10, 5th arg -> R8 (syscall calling convention)
    sub rsp, 8
    mov dword [rsp], 1  ; optval = 1
    mov r10, rsp
    mov r8, 4
    call setsockopt_sys
    add rsp, 8
    ; ignore setsockopt errors for simplicity

    ; ---------- 3) bind ----------
    mov rdi, r12
    lea rsi, [rel sockaddr_in_ptr]
    mov rsi, [rsi]      ; rsi = address of sockaddr_in
    mov rdx, 16         ; sizeof(sockaddr_in)
    call bind_sys
    cmp rax, 0
    js .cleanup_and_fail

    ; ---------- 4) listen ----------
    mov rdi, r12
    mov rsi, 128        ; backlog
    call listen_sys
    cmp rax, 0
    js .cleanup_and_fail

    ; ---------- 5) accept loop ----------
.accept_loop:
    ; accept(server_fd, NULL, NULL)
    mov rdi, r12
    xor rsi, rsi
    xor rdx, rdx
    call accept_sys
    ; on success: rax = client_fd >= 0
    cmp rax, 0
    jl .accept_error    ; if negative, just loop (transient errors)
    mov r13, rax        ; client_fd -> r13

    ; ---------- fork per connection ----------
    call fork_sys
    ; fork_sys returns in rax: 0 in child, >0 in parent, <0 error
    cmp rax, 0
    je .child_branch
    jl .parent_fork_error

    ; Parent branch (rax>0):
.parent_branch:
    ; parent: close client socket and reap any finished children
    mov rdi, r13
    call close_sys

    ; Non-blocking reap: wait4(-1, NULL, WNOHANG, NULL)
    ; pid = -1 -> wait for any child
    mov rdi, -1
    xor rsi, rsi        ; status_ptr = NULL
    mov rdx, 1          ; options = WNOHANG (1)
    xor r10, r10        ; rusage_ptr = NULL
    call wait4_sys
    ; ignore return value (0 if none, >0 reaped, -errno on error)

    jmp .accept_loop

.child_branch:
    ; Child process:
    ; r13 = client_fd
    mov rdi, r13
    call handler_send   ; writes response and closes client socket internally

    ; In child: exit(0)
    xor rdi, rdi
    call exit_sys

    ; Should not reach here
    hlt

.accept_error:
    ; For transient accept errors, we simply sleep briefly or continue.
    ; For simplicity, just continue accepting.
    jmp .accept_loop

.parent_fork_error:
    ; Fork failed in parent, close client and continue
    mov rdi, r13
    call close_sys
    jmp .accept_loop

.cleanup_and_fail:
    ; Attempt to close server fd if present
    mov rdi, r12
    call close_sys
    ; exit with status 1
    mov rdi, 1
    call exit_sys

.fatal_no_socket:
    ; cannot create socket -> exit(1)
    mov rdi, 1
    call exit_sys
