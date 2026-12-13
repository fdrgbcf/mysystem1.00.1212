format binary
use32
org 0x8000

gdt_ptr:
    dw gdt_end - gdt - 1
    dd gdt
gdt:
    dq 0
    dq 0x00CF9A000000FFFF  ;0x08 32bit code
    dq 0x00CF92000000FFFF  ;0x10 data
    dq 0x00AF9A000000FFFF  ;0x18 64bit code
    dq 0x00CF92000000FFFF  ;0x20 64bit data
gdt_end:

start:
    cli
    ; 初始化页表 0x9000，不会触碰0x7E00的E820数据
    mov edi, 0x9000
    xor eax, eax
    mov ecx, 1024
    rep stosd

    mov dword [0x9000], 0x9103
    mov dword [0x9100], 0x9203
    mov dword [0x9200], 0x00000083
    mov dword [0x9208], 0x00200083

    mov eax, cr4
    or eax, 0x20
    mov cr4, eax

    mov eax, 0x9000
    mov cr3, eax

    mov ecx, 0xC0000080
    rdmsr
    or eax, 0x100
    wrmsr

    mov eax, cr0
    or eax, 0x80000000
    mov cr0, eax

    jmp 0x18:0x10000

times 512 - ($ - $$) db 0
