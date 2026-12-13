 format binary
use16
org 0x7C00

start:
    jmp 0x0000:real_start
real_start:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    mov ah, 0x0E
    mov al, 'X'
    mov bh, 0
    mov bl, 0x07
    int 0x10

    ; 读取第 2 扇区到 0x8000
    mov ax, 0x0800
    mov es, ax
    xor bx, bx

    mov ax, 0x0201
    mov ch, 0
    mov dh, 0
    mov cl, 2
    int 0x13

    jc disk_error

    mov ah, 0x0E
    mov al, 'O'
    int 0x10

    jmp hang

disk_error:
    mov ah, 0x0E
    mov al, 'E'
    int 0x10

    mov al, [err_code]
    call print_hex

hang:
    cli
.hang2:
    hlt
    jmp .hang2

print_hex:
    push ax
    shr al, 4
    and al, 0x0F
    cmp al, 10
    jb .n1
    add al, 'A' - 10
    jmp .p1
.n1:
    add al, '0'
.p1:
    mov ah, 0x0E
    mov bh, 0
    int 0x10

    pop ax
    and al, 0x0F
    cmp al, 10
    jb .n2
    add al, 'A' - 10
    jmp .p2
.n2:
    add al, '0'
.p2:
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    ret

err_code db 0

times 510 - ($ - $$) db 0
dw 0xAA55
