format binary
use64
org 0x10000
start:
    mov rdi, 0xB8000
    mov rcx, 80 * 25
    xor rax, rax
    rep stosb

    mov rdi, 0xB8000
    call print
    db 'Mounted: None',10,0
    call print
    db 'Mixed System',10,0
    call print
    db 'Type help',10,0
main_loop:
    call print
    db '> ',0
    call read_line
    cmp byte [input_buffer], 0
    je main_loop

    call compare_help
    jc do_help
    call compare_system
    jc do_system
    call compare_ver
    jc do_ver
    call compare_info
    jc do_info
    call compare_mem
    jc do_mem
    call compare_echo
    jc do_echo
    call compare_cls
    jc do_cls
    call compare_clear
    jc do_clear
    call compare_music
    jc do_music
    call compare_about
    jc do_about
    call compare_test
    jc do_test
    call compare_shutdown
    jc do_shutdown
    call compare_restart
    jc do_restart
    call compare_mode
    jc do_mode

    call print
    db 'Unknown command',10,0
    jmp main_loop

; ========= mode 模拟沙盒 =========
do_mode:
    mov rsi, input_buffer
    add rsi, 5
    cmp byte [rsi], 0
    je .mode_err
    cmp byte [rsi], '1'
    je .mode_16
    cmp byte [rsi], '3'
    je .mode_32
    jmp .mode_err
.mode_16:
    call print
    db 'Switching to 16?bit compat sandbox...',10
    db 'Type "exit" to return to 64?bit.',10,0
    jmp sandbox_loop
.mode_32:
    call print
    db 'Switching to 32?bit compat sandbox...',10
    db 'Type "exit" to return to 64?bit.',10,0
    jmp sandbox_loop
.mode_err:
    call print
    db 'Usage: mode 16 / mode 32',10,0
    jmp main_loop

sandbox_loop:
    call print
    db '[sandbox] > ',0
    call read_line
    cmp byte [input_buffer], 0
    je sandbox_loop

    mov rsi, input_buffer
    mov rdi, s_exit
    call strcmp
    jc .exit_sandbox

    call print
    db 'Sandbox executing: ',0
    mov rsi, input_buffer
    call print_str
    call print
    db 10,0
    jmp sandbox_loop
.exit_sandbox:
    call print
    db 'Returning to 64?bit main system...',10,0
    jmp main_loop

; ========= Shell命令处理 =========
do_help:
    call print
    db 'Commands:',10
    db 'help      show help',10
    db 'system    system list',10
    db 'ver       version',10
    db 'info      kernel info',10
    db 'mem       memory info (E820)',10
    db 'echo      echo text',10
    db 'cls       clear screen',10
    db 'clear     clear screen',10
    db 'music     test sound',10
    db 'about     about system',10
    db 'test      simple test',10
    db 'mode 16   emulate 16?bit mode',10
    db 'mode 32   emulate 32?bit mode',10
    db 'restart   reboot',10
    db 'shutdown  power off(qemu?only)',10
    jmp main_loop

do_system:
    call print
    db 'System commands:',10
    db 'help, system, ver, info',10
    db 'mem, echo, cls, clear',10
    db 'music, about, test',10
    db 'mode 16, mode 32',10
    db 'restart, shutdown',10
    jmp main_loop

do_ver:
    call print
    db 'Mixed System 1.0',10
    db 'Kernel: 64?bit Long Mode',10,0
    jmp main_loop

do_info:
    call print
    db 'Name: Mixed System',10
    db 'Mode: Long Mode',10
    db 'Video: VGA Text',10
    db 'Filesystem: None',10,0
    jmp main_loop

do_mem:
    call print
    db 'E820 Memory Map (Base | Length | Type)',10, 0
    mov rsi, 0x7E00
    mov cx, [0x7DFC]
    test cx, cx
    jz .no_mem
.loop_mem:
    mov rdi, rsi
    mov rax, [rdi]
    call print_hex64
    mov rsi, .msg_sep
    call print_str
    mov rsi, rdi
    add rsi, 8
    mov rax, [rsi]
    call print_hex64
    mov rsi, .msg_sep
    call print_str
    mov rsi, rdi
    add rsi, 16
    mov eax, [rsi]
    call print_hex64
    mov rsi, .msg_nl
    call print_str
    mov rsi, rdi
    add rsi, 24
    dec cx
    jnz .loop_mem
    jmp main_loop
.no_mem:
    call print
    db 'No E820 data.',10,0
    jmp main_loop
.msg_sep db ' | ',0
.msg_nl  db 10,0

do_echo:
    mov rsi, input_buffer
    add rsi, 5
    call print_str
    call print
    db 10,0
    jmp main_loop

do_cls:
    mov rdi, 0xB8000
    mov rcx, 80 * 25
    xor rax, rax
    rep stosb
    jmp main_loop
do_clear:
    jmp do_cls

do_music:
    call print
    db 'Audio not ready',10,0
    jmp main_loop

do_about:
    call print
    db 'Mixed System',10
    db 'Small bare?metal system',10
    db 'Stage1 + Stage2 + Kernel',10,0
    jmp main_loop

do_test:
    call print
    db 'Test OK',10,0
    jmp main_loop

do_shutdown:
    mov dx, 0x604
    mov ax, 0x2000
    out dx, ax
    mov dx, 0x1004
    mov ax, 0x2000
    out dx, ax
    mov dx, 0xB004
    mov ax, 0x2000
    out dx, ax
    call print
    db 'Shutdown failed or unsupported.',10,0
    jmp main_loop

do_restart:
    mov dx, 0x64
    mov al, 0xFE
    out dx, al
    lgdt [0x0000]
    jmp $

; ========= IO输出函数 =========
print:
    pop rsi
.loop:
    lodsb
    test al, al
    jz .done
    call putchar
    jmp .loop
.done:
    push rsi
    ret

print_str:
.loop:
    lodsb
    test al, al
    jz .done
    call putchar
    jmp .loop
.done:
    ret

putchar:
    cmp al, 10
    je .newline
    cmp al, 13
    je .return
    mov ah, 0x0F
    mov [rdi], ax
    add rdi, 2
    ret
.newline:
    mov ax, di
    sub ax, 0xB800
    xor dx, dx
    mov cx, 160
    div cx
    inc ax
    mul cx
    add ax, 0xB800
    mov di, ax
    cmp di, 0xB800 + 80*25*2
    jb .done
    mov rsi, 0xB800 + 160
    mov rdi, 0xB800
    mov rcx, 80 * 24
    rep movsb
    mov rcx, 80
    mov ax, 0x0720
    rep stosw
    sub rdi, 160
.done:
    ret
.return:
    ret

print_hex64:
    mov rcx, 16
.loop:
    rol rax, 4
    mov rdx, rax
    and rdx, 0x0F
    cmp rdx, 10
    jb .digit
    add rdx, 'A' - 10
    jmp .print
.digit:
    add rdx, '0'
.print:
    push rax
    mov ax, dx
    call putchar
    pop rax
    dec rcx
    jnz .loop
    ret

read_line:
    mov rsi, input_buffer
    xor rcx, rcx
.loop:
    call wait_key
    cmp al, 0x0D
    je .enter
    cmp al, 0x08
    je .backspace
    cmp rcx, 255
    jae .loop
    mov [rsi], al
    inc rsi
    inc rcx
    call putchar
    jmp .loop
.backspace:
    test rcx, rcx
    jz .loop
    dec rsi
    dec rcx
    mov byte [rsi], 0
    sub rdi, 2
    mov word [rdi], 0x0720
    jmp .loop
.enter:
    mov byte [rsi], 0
    mov al, 10
    call putchar
    ret

wait_key:
.loop:
    in al, 0x64
    test al, 1
    jz .loop
    in al, 0x60

    cmp al, 0x2A
    je .shift_on
    cmp al, 0x36
    je .shift_on
    cmp al, 0xAA
    je .shift_off
    cmp al, 0xB6
    je .shift_off

    test al, 0x80
    jnz .loop
    cmp al, 0x1C
    je .enter_key
    cmp al, 0x0E
    je .back_key

    mov rbx, keymap
.find:
    mov dl, [rbx]
    test dl, dl
    jz .loop
    cmp dl, al
    je .found
    add rbx, 2
    jmp .find
.found:
    mov al, [rbx+1]
    cmp byte [shift_pressed], 1
    jne .done
    cmp al, 'a'
    jb .try_symbol
    cmp al, 'z'
    ja .try_symbol
    sub al, 32
    jmp .done
.try_symbol:
    mov rbx, shift_map
.sym_find:
    mov dl, [rbx]
    test dl, dl
    jz .done
    cmp dl, al
    je .sym_found
    add rbx, 2
    jmp .sym_find
.sym_found:
    mov al, [rbx+1]
.done:
    ret
.shift_on:
    mov byte [shift_pressed], 1
    jmp .loop
.shift_off:
    mov byte [shift_pressed], 0
    jmp .loop
.enter_key:
    mov al, 0x0D
    ret
.back_key:
    mov al, 0x08
    ret

keymap:
    db 0x02,'1', 0x03,'2', 0x04,'3', 0x05,'4', 0x06,'5'
    db 0x07,'6', 0x08,'7', 0x09,'8', 0x0A,'9', 0x0B,'0'
    db 0x10,'q', 0x11,'w', 0x12,'e', 0x13,'r', 0x14,'t'
    db 0x15,'y', 0x16,'u', 0x17,'i', 0x18,'o', 0x19,'p'
    db 0x1E,'a', 0x1F,'s', 0x20,'d', 0x21,'f', 0x22,'g'
    db 0x23,'h', 0x24,'j', 0x25,'k', 0x26,'l'
    db 0x2C,'z', 0x2D,'x', 0x2E,'c', 0x2F,'v', 0x30,'b'
    db 0x31,'n', 0x32,'m', 0x39,' '
    db 0

shift_map:
    db '1','!', '2','@', '3','#', '4','$', '5','%'
    db '6','^', '7','&', '8','*', '9','(', '0',')'
    db '-','_', '=','+', '[','{', ']','}', '\\','|'
    db ';',':', 39,"'", ',','<', '.','>', '/','?', '`','~'
    db 0

compare_help:
    mov rsi, input_buffer
    mov rdi, s_help
    call strcmp
    ret
compare_system:
    mov rsi, input_buffer
    mov rdi, s_system
    call strcmp
    ret
compare_ver:
    mov rsi, input_buffer
    mov rdi, s_ver
    call strcmp
    ret
compare_info:
    mov rsi, input_buffer
    mov rdi, s_info
    call strcmp
    ret
compare_mem:
    mov rsi, input_buffer
    mov rdi, s_mem
    call strcmp
    ret
compare_echo:
    mov rsi, input_buffer
    mov rdi, s_echo
    call strcmp
    ret
compare_cls:
    mov rsi, input_buffer
    mov rdi, s_cls
    call strcmp
    ret
compare_clear:
    mov rsi, input_buffer
    mov rdi, s_clear
    call strcmp
    ret
compare_music:
    mov rsi, input_buffer
    mov rdi, s_music
    call strcmp
    ret
compare_about:
    mov rsi, input_buffer
    mov rdi, s_about
    call strcmp
    ret
compare_test:
    mov rsi, input_buffer
    mov rdi, s_test
    call strcmp
    ret
compare_shutdown:
    mov rsi, input_buffer
    mov rdi, s_shutdown
    call strcmp
    ret
compare_restart:
    mov rsi, input_buffer
    mov rdi, s_restart
    call strcmp
    ret
compare_mode:
    mov rsi, input_buffer
    mov rdi, s_mode
    call strcmp_prefix
    ret

strcmp_prefix:
.loop:
    lodsb
    mov dl, [rdi]
    inc rdi
    test dl, dl
    jz .yes
    cmp al, dl
    jne .no
    jmp .loop
.yes:
    stc
    ret
.no:
    clc
    ret

strcmp:
.loop:
    lodsb
    mov dl, [rdi]
    inc rdi
    cmp al, dl
    jne .no
    test al, al
    jz .yes
    jmp .loop
.yes:
    stc
    ret
.no:
    clc
    ret

align 8
cursor dq 0
shift_pressed db 0
input_buffer db 256 dup(0)
include 'system.asm'
