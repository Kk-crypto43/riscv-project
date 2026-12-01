#ifndef _MINI_RISCV_TEST_H
#define _MINI_RISCV_TEST_H

#define RVTEST_RV32U
#define RVTEST_RV64U
#define TESTNUM gp

#define RVTEST_CODE_BEGIN       \
    .section .text.init;        \
    .align 2;                   \
    .globl _start;              \
_start:

#define RVTEST_CODE_END

#define RVTEST_PASS             \
    li   t0, 0x20000000;        \
    li   t1, 1;                 \
    sw   t1, 0(t0);             \
1:  j    1b

#define RVTEST_FAIL             \
1:  beqz TESTNUM, 1b;           \
    li   t0, 0x20000000;        \
    sll  t1, TESTNUM, 1;        \
    ori  t1, t1, 1;             \
    sw   t1, 0(t0);             \
2:  j    2b

#define RVTEST_DATA_BEGIN       \
    .data;                      \
    .align 4;

#define RVTEST_DATA_END

#endif
