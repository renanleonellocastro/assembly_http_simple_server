; net_sockaddr.asm
; Defines a sockaddr_in structure for binding to 0.0.0.0:8080
; Layout (16 bytes total):
;  - uint16 sin_family (AF_INET = 2)         -> 2 bytes (little-endian)
;  - uint16 sin_port   (network byte order)  -> 2 bytes (big-endian)
;  - uint32 sin_addr   (INADDR_ANY = 0)      -> 4 bytes
;  - uint8  sin_zero[8]                      -> 8 bytes padding
;
; We use NASM data and export the address label "sockaddr_in_ptr"
BITS 64
SECTION .data
GLOBAL sockaddr_in_ptr

; sockaddr_in contents:
; family = 2 (AF_INET) -> bytes 0x02,0x00
; port = 8080 -> 0x1F90 in hex. Network order (big-endian) bytes are 0x1F 0x90
sockaddr_in:
    db 0x02, 0x00        ; sin_family = AF_INET (2)
    db 0x1F, 0x90        ; sin_port = 8080 (network byte order)
    dd 0x00000000        ; sin_addr = INADDR_ANY (0.0.0.0)
    times 8 db 0x00      ; sin_zero[8]
; Export pointer to sockaddr_in (so callers can load its address easily)
sockaddr_in_ptr: dq sockaddr_in
