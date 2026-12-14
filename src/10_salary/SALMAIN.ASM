;==============================================================
; SALMAIN.ASM -- 工资计算主程序
;
; 多模块结构:
;   SALDATA.ASM  原始数据
;   SALTAB.ASM   结果表段
;   SALCALC.ASM  填表 + 计算人均收入
;   SALPRINT.ASM 打印工资表
;   SALMAIN.ASM  主程序
;==============================================================

        .8086

STACK   segment stack 'STACK'
        dw 256 dup(0)
STACK   ends

DGROUP  group   DATA
DATA    segment para public 'DATA'
DATA    ends

CSEG    segment para public 'CODE'
        assume cs:CSEG, ds:DGROUP, ss:STACK

        extrn  fill_table:near, print_table:near

start:
        mov  ax,DGROUP
        mov  ds,ax

        call fill_table             ; 填 TABLE 段并计算人均收入
        call print_table            ; 打印工资表

        mov  ax,4c00h
        int  21h

CSEG    ends

        end start
