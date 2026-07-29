; kernel.asm - 16-bit kernel with custom syscall interface
[bits 16]
[org 0x7C00]

start:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    
    jmp $

; ============================================
; SYSCALL DISPATCHER
; Input: AH = syscall number
; ============================================
syscall_dispatch:
    cmp ah, 7
    jae .done
    push bx
    mov bl, ah
    xor bh, bh
    shl bx, 1
    call [.table + bx]
    pop bx
.done:
    ret

.table:
    dw syscall_print     ; 0 - print string (DS:SI = zero-terminated string)
    dw syscall_putchar   ; 1 - print character (AL = char)
    dw syscall_clear     ; 2 - clear screen
    dw syscall_beep      ; 3 - beep speaker
    dw syscall_gettime   ; 4 - get system time (returns CX:DX = ticks)
    dw syscall_reboot    ; 5 - reboot system
    dw syscall_printhex  ; 6 - print hex value (AX = value)

; ============================================
; SYSCALL IMPLEMENTATIONS
; ============================================

syscall_print:
    push ax
.loop:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    int 0x10
    jmp .loop
.done:
    pop ax
    ret

syscall_putchar:
    push ax
    mov ah, 0x0E
    int 0x10
    pop ax
    ret

syscall_clear:
    push ax
    mov ah, 0x00
    mov al, 0x03
    int 0x10
    pop ax
    ret

syscall_beep:
    push ax
    push cx
    mov al, 0xB6
    out 0x43, al
    mov ax, 0x0533
    out 0x42, al
    mov al, ah
    out 0x42, al
    in al, 0x61
    or al, 3
    out 0x61, al
    mov cx, 0x8000
.wait:
    loop .wait
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    pop cx
    pop ax
    ret

syscall_gettime:
    push ax
    mov ah, 0
    int 0x1A
    pop ax
    ret

syscall_reboot:
    mov al, 0xFE
    out 0x64, al
    ret

syscall_printhex:
    push ax
    push bx
    push cx
    mov bx, ax
    mov cx, 4
.hex_loop:
    rol bx, 4
    mov al, bl
    and al, 0x0F
    add al, '0'
    cmp al, '9'
    jbe .print_digit
    add al, 7
.print_digit:
    mov ah, 0x0E
    int 0x10
    loop .hex_loop
    pop cx
    pop bx
    pop ax
    ret

times 510-($-$$) db 0
dw 0xAA55
