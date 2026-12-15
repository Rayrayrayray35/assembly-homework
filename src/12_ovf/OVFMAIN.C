/*==============================================================
 * OVFMAIN.C -- C 内联汇编 + 自定义 INT 4 (INTO) 溢出中断
 *
 * 关键点:
 *   1. 在 C 中用 asm 做有符号加法, 然后执行 INTO.
 *   2. 不使用 JO/JNO.
 *   3. INTO 只在 OF=1 时触发 INT 4.
 *   4. 自定义 INT 4 ISR 由 OVFINT.ASM 提供.
 *   5. 100+23 不溢出, INTO 不触发; 32767+1 溢出, 触发 ISR.
 *
 * 编译:
 *   MASM OVFINT.ASM,OVFINT.OBJ,OVFINT.LST,NUL
 *   TCC -ms -IC:\TURBOC3\INCLUDE -LC:\TURBOC3\LIB OVFMAIN.C OVFINT.OBJ
 *==============================================================*/

#include <stdio.h>

volatile int ovf_count;
unsigned old_off, old_seg;
int g_a, g_b, g_result;

extern void install_int4(void);
extern void restore_int4(void);

/* 用内联汇编做加法, 然后 INTO.
 * 如果 OF=1, CPU 自动调用 4 号中断; 如果 OF=0, INTO 什么也不做.
 * 整个函数没有 JO/JNO.
 */
int add_with_into(int a, int b)
{
    g_a = a;
    g_b = b;

    asm mov ax, g_a
    asm add ax, g_b
    asm into
    asm mov g_result, ax

    return g_result;
}

void main(void)
{
    int r;

    printf("C inline asm + custom INT 4 (INTO) overflow handler\n");
    printf("No JO/JNO; overflow is trapped by INTO.\n\n");
    fflush(stdout);

    install_int4();
    printf("old INT 4 vector saved: %04X:%04X\n\n", old_seg, old_off);
    fflush(stdout);

    ovf_count = 0;
    printf("test 1: 100 + 23\n");
    r = add_with_into(100, 23);
    printf("  result = %d, ovf_count = %d  (no overflow)\n\n", r, ovf_count);
    fflush(stdout);

    ovf_count = 0;
    printf("test 2: 32767 + 1\n");
    r = add_with_into(32767, 1);
    printf("  result = %d, ovf_count = %d\n", r, ovf_count);
    if (ovf_count) {
        printf("  overflow caught by INT 4 handler; signed result is invalid\n");
    }
    fflush(stdout);

    restore_int4();
    printf("\nINT 4 vector restored to %04X:%04X.\n", old_seg, old_off);
    fflush(stdout);
}
