format binary
use16
org 0x7C00
start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov [boot_drive], dl

    ;清屏
    mov ax, 0x0600
    xor bh, bh
    mov cx, 0
    mov dx, 0x184F
    int 0x10

    mov si, s_welcome
    call print16

wait_enter:
    xor ah, ah
    int 0x16
    cmp al, 0x0D
    jne wait_enter

load_system:
    ;读取 stage2 CHS(0,0,2) 1扇区 → 0x8000
    mov ax, 0x0800
    mov es, ax
    xor bx, bx
    mov ax, 0x0201
    mov ch, 0
    mov dh, 0
    mov cl, 2
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    ;读取 kernel CHS(0,0,3) 6扇区 →0x10000
    mov ax, 0x1000
    mov es, ax
    xor bx, bx
    mov ax, 0x0206
    mov ch, 0
    mov dh, 0
    mov cl, 3
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    ;加载GDT，开启保护模式，跳stage2 start 0x802E
    cli
    lgdt [0x8000]
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp 0x08:0x802E

disk_error:
    mov si, s_err
    call print16
    jmp $

print16:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0E
    xor bh, bh
    int 0x10
    jmp print16
.done: ret

boot_drive db 0
s_welcome db "MixedOS Boot (CHS), press Enter",13,10,0
s_err     db "Disk Read Error!",13,10,0

times 510 - ($ - $$) db 0
dw 0xAA55
