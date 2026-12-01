CC      = riscv64-unknown-elf-gcc
OBJCOPY = riscv64-unknown-elf-objcopy
OBJDUMP = riscv64-unknown-elf-objdump
CFLAGS  = -march=rv32i -mabi=ilp32 -O1 -nostdlib -nostartfiles -ffreestanding

main.hex: main.elf
	$(OBJCOPY) -O binary main.elf main.bin
	od -An -tx4 -w4 -v main.bin | tr -d ' ' > main.hex
	$(OBJDUMP) -d main.elf > main.dump

main.elf: crt0.S main.c link.ld
	$(CC) $(CFLAGS) -T link.ld crt0.S main.c -o main.elf

clean:
	rm -f main.elf main.bin main.hex main.dump