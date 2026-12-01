ENTRY(_start)

MEMORY
{
    ROM (rx) : ORIGIN = 0x00000000, LENGTH = 16K
    RAM (rw) : ORIGIN = 0x10000000, LENGTH = 4K
}

SECTIONS
{
    .text : { *(.text.init) *(.text*) } > ROM
    .data : { *(.data*) *(.sdata*) } > RAM
    .bss  : { *(.bss*) *(COMMON) } > RAM
}
