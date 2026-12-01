#!/bin/bash
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$HOME/riscv-tests/isa"
OUT="$ROOT/build/riscv-tests"
mkdir -p "$OUT"

CC=riscv64-unknown-elf-gcc
OBJCOPY=riscv64-unknown-elf-objcopy
CFLAGS="-march=rv32i -mabi=ilp32 -mno-relax -nostdlib -nostartfiles -DXLEN=32"
INC="-I$ROOT/sw/env -I$SRC/macros/scalar"

TESTS="simple add addi and andi auipc beq bge bgeu blt bltu bne jal jalr lb lbu lh lhu lui lw or ori sb sh sw sll slli slt slti sltiu sltu sra srai srl srli sub xor xori"

echo "Building simulator..."
iverilog -o "$OUT/sim" "$ROOT/tb/riscv_test_tb.v" "$ROOT"/rtl/*.v || exit 1

pass=0; fail=0
printf "%-8s %s\n" "TEST" "RESULT"
printf "%-8s %s\n" "----" "------"

for t in $TESTS; do
    f="$SRC/rv32ui/$t.S"
    [ -f "$f" ] || f="$SRC/rv64ui/$t.S"
    if [ ! -f "$f" ]; then
        printf "%-8s %s\n" "$t" "SOURCE NOT FOUND"; fail=$((fail+1)); continue
    fi

    if ! $CC $CFLAGS $INC -T "$ROOT/sw/tests.ld" "$f" -o "$OUT/$t.elf" 2> "$OUT/$t.build.log"; then
        printf "%-8s %s\n" "$t" "BUILD ERROR (see build/riscv-tests/$t.build.log)"
        fail=$((fail+1)); continue
    fi

    $OBJCOPY -O binary -j .text "$OUT/$t.elf" "$OUT/$t.text.bin"
    od -An -tx4 -w4 -v "$OUT/$t.text.bin" | tr -d ' ' > "$OUT/$t.text.hex"
    $OBJCOPY -O binary -j .data "$OUT/$t.elf" "$OUT/$t.data.bin" 2>/dev/null || : > "$OUT/$t.data.bin"
    od -An -tx4 -w4 -v "$OUT/$t.data.bin" | tr -d ' ' > "$OUT/$t.data.hex"

    res=$(vvp "$OUT/sim" +imem="$OUT/$t.text.hex" +dmem="$OUT/$t.data.hex" 2>&1 | grep "RESULT:" | head -1)
    case "$res" in
        *PASS*) printf "%-8s %s\n" "$t" "PASS"; pass=$((pass+1)) ;;
        "")     printf "%-8s %s\n" "$t" "NO RESULT"; fail=$((fail+1)) ;;
        *)      printf "%-8s %s\n" "$t" "${res#RESULT: }"; fail=$((fail+1)) ;;
    esac
done

echo
echo "Passed: $pass   Failed: $fail"
