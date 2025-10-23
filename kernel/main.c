void kernel_main(void) {
    volatile char* vga = (char*)0xB8000;
    const char* msg = "Kernel C Active";
    int i = 0;
    while (msg[i]) {
        vga[i * 2] = msg[i];
        vga[i * 2 + 1] = 0x0A;   // hijau di hitam
        i++;
    }
    for (;;) asm volatile("hlt");
}
