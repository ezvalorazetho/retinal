; boot.asm — BIOS boot sector 16-bit, load stage2 -> 0000:7E00, enter PM, jump 0x08:0x7E00
[BITS 16]
[org 0x7C00]

cli
xor ax, ax
mov ds, ax
mov es, ax
mov ss, ax
mov sp, 0x7C00
cld

mov [BOOT_DRIVE], dl                 ; simpan nomor drive dari BIOS (0x00/0x80)

; --- reset disk (aman) ---
xor ax, ax
int 0x13

; --- load stage2 ke 0000:7E00 (mulai sektor LBA=1 = CHS 0/0/2) ---
xor ax, ax
mov es, ax                           ; ES = 0x0000
mov bx, 0x7E00                       ; buffer
mov dl, [BOOT_DRIVE]                 ; drive
mov dh, 0                            ; head 0
mov ch, 0                            ; cylinder 0
mov cl, 2                            ; sector 2
mov ah, 0x02                         ; INT 13h read sectors
mov al, 20                           ; jumlah sektor (ubah sesuai ukuran stage2)
int 0x13
jnc .loaded
; retry sekali setelah reset
xor ax, ax
int 0x13
mov dl, [BOOT_DRIVE]
mov ah, 0x02
mov al, 1
mov ch, 0
mov dh, 0
mov cl, 2
mov es, ax                           ; ES=0 lagi (ax=0)
mov bx, 0x7E00
int 0x13
jc disk_error
.loaded:

; --- enable A20 (port 0x92) ---
in   al, 0x92
or   al, 00000010b
out  0x92, al

; --- GDT & Protected Mode ---
lgdt [gdt_descriptor]
mov eax, cr0
or  eax, 1                           ; CR0.PE=1
mov cr0, eax
jmp dword 0x08:0x7E00                ; CS=0x08, EIP=0x7E00 (stage2)

; ---------------- GDT ----------------
gdt_start:
gdt_null: dq 0
gdt_code: dq 0x00CF9A000000FFFF      ; base=0, limit=4GiB, code
gdt_data: dq 0x00CF92000000FFFF      ; base=0, limit=4GiB, data
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; ---------------- util & data ----------------
BOOT_DRIVE db 0

disk_error:
    mov si, msg_err
    call print_string_16
.hang:
    hlt
    jmp .hang

; SI -> ASCIIZ, cetak ke VGA 80x25
print_string_16:
    pusha
    push es
    mov ax, 0xB800
    mov es, ax
    xor di, di
.next:
    lodsb                            ; AL = [DS:SI], SI++
    test al, al
    jz .done
    mov ah, 0x0F                     ; putih/Hitam
    stosw                            ; [ES:DI]=AX, DI+=2
    jmp .next
.done:
    pop es
    popa
    ret

msg_err db "Disk read error!",0

times 510-($-$$) db 0
dw 0xAA55
