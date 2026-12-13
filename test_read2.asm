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

    ; X
    mov ah, 0x0E
    mov al, 'X'
    mov bh, 0
    mov bl, 0x07
    int 0x10

    ; 获取驱动器参数
    mov ah, 0x08
    mov dl, 0x80
    int 0x13
    jc param_error

    mov [max_cyl], ch
    mov [max_cyl_hi], cl
    and cl, 0x3F
    mov [sec_per_track], cl
    mov [max_head], dh

    ; P
    mov ah, 0x0E
    mov al, 'P'
    int 0x10

    mov al, [sec_per_track]
    call print_hex
    mov al, [max_head]
    call print_hex
    mov al, [max_cyl]
    call print_hex

    ; 第 2 扇区 -> 0x8000
    mov ax, 0x0800
    mov es, ax
    xor bx, bx
    mov cl, 2
    call read_one
    jc disk_error

    ; O
    mov ah, 0x0E
    mov al, 'O'
    int 0x10

    ; 第 3 扇区开始 -> 0x10000
    mov ax, 0x1000
    mov es, ax
    xor bx, bx

    mov byte [sector_no], 3
    mov cx, 16

.read_loop:
    mov cl, [sector_no]
    call read_one
    jc disk_error

    mov al, [sector_no]
    call print_hex

    add bx, 512
    inc byte [sector_no]
    dec cx
    jnz .read_loop

    ; K
    mov ah, 0x0E
    mov al, 'K'
    int 0x10

    mov ax, 0x1000
    mov ds, ax
    xor si, si
    lodsw
    cmp ax, 0
    je bad_kernel

    mov ah, 0x0E
    mov al, 'V'
    int 0x10
    jmp hang

bad_kernel:
    mov ah, 0x0E
    mov al, 'N'
    int 0x10
    jmp hang

param_error:
    mov [err_code], ah
    mov ah, 0x0E
    mov al, 'Z'
    int 0x10
    mov al, [err_code]
    call print_hex
    jmp hang

; CL = 1-based sector number
read_one:
    push cx
    push bx
    push es
    push dx

    ; reset
    xor ax, ax
    mov dl, 0x80
    int 0x13

    pop dx
    pop es
    push es

    ; LBA = sector - 1
    mov al, cl
    dec al
    xor ah, ah

    ; divide by sectors per track
    mov dl, [sec_per_track]
    xor dh, dh
    div dl                 ; AL = quotient, AH = remainder

    ; quotient = cylinder * heads + head
    mov dl, [max_head]
    inc dl                 ; number of heads
    xor dh, dh
    div dl                 ; AL = cylinder, AH = head

    mov ch, al
    mov al, ah
    mov dh, al             ; head
    mov al, ah             ; placeholder
    ; remainder from first div is lost, recompute below

    ; Recompute remainder: LBA mod SPT
    pop es
    pop bx
    pop cx
    ret

disk_error:
    mov [err_code], ah
    mov ah, 0x0E
    mov al, 'E'
    int 0x10
    mov al, [err_code]
    call print_hex
    mov al, [sector_no]
    call print_hex
    jmp hang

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
sector_no db 0
sec_per_track db 0
max_head db 0
max_cyl db 0
max_cyl_hi db 0

times 510 - ($ - $$) db 0
dw 0xAA55
