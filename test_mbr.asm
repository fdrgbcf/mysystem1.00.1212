format binary
use16
org 0x7C00

start:
    jmp 0x0000:real_start
real_start:
    xor ax,ax
    mov ds,ax
    mov es,ax
    mov ss,ax
    mov sp,0x7C00

    mov ah,0x0E
    mov al,'X'
    mov bh,0
    mov bl,0x07
    int 0x10

    cli
.hang:
    hlt
    jmp .hang

times 510 - ($ - $$) db 0
dw 0xAA55
