; load32.asm — Protected Mode 32-bit stage
[BITS 32]
global _start
extern kernel_main

section .text
_start:
    cli
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000

    mov esi, msg_ok
    call print_string_32

    call kernel_main

.hang:
    mov esi, msg_panic
    call print_string_32
.halt:
    hlt
    jmp .halt

print_string_32:
    pushad
    mov edi, 0xB8000
.next:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0F
    mov [edi], ax
    add edi, 2
    jmp .next
.done:
    popad
    ret

section .rodata
msg_ok    db "Protected Mode Siap!", 0
msg_panic db "Protected Mode Panic!", 0
