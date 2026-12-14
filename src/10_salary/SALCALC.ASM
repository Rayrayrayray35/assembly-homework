;==============================================================
; SALCALC.ASM -- 把 SALDATA 的数据写入 SALTAB, 并计算人均收入
;
; 人均收入 = 收入(dword) / 雇员数(word), 取整.
; 8086 的 DIV r16 要求商 <= 65535, 否则除法溢出.
; 本数据中最大商为 5937000/17800 = 333, 不会溢出;
; 程序仍显式检查"雇员数为 0"和"DX >= 除数"两种情况.
;==============================================================

        .8086

DGROUP  group   DATA
DATA    segment para public 'DATA'
DATA    ends

TABLE   segment para public 'TABLE'
TABLE   ends

        extrn  years:byte, incomes:dword, employees:word
        extrn  table_buf:byte

CSEG    segment para public 'CODE'
        assume cs:CSEG, ds:DGROUP, es:TABLE

        public fill_table

;--------------------------------------------------------------
; fill_table : 把 21 年的数据写入 TABLE 段并计算人均收入
;   入口: DS = DGROUP, ES 由本过程设置
;   出口: TABLE 段每行填好 16 字节
;--------------------------------------------------------------
fill_table proc near
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push bp

        mov  ax,TABLE
        mov  es,ax

        xor  si,si                  ; 年份/收入数组的字节偏移
        xor  bx,bx                  ; 雇员数组的字节偏移
        xor  di,di                  ; TABLE 行偏移
        mov  bp,21                  ; 21 年

fill_loop:
        ; ---- 年份 4 字节 ----
        mov  al,years[si]
        mov  es:[di],al
        mov  al,years[si+1]
        mov  es:[di+1],al
        mov  al,years[si+2]
        mov  es:[di+2],al
        mov  al,years[si+3]
        mov  es:[di+3],al

        ; ---- 收入 dword -> TABLE+5 ----
        mov  ax,word ptr incomes[si]
        mov  es:[di+5],ax
        mov  ax,word ptr incomes[si+2]
        mov  es:[di+7],ax

        ; ---- 雇员数 word -> TABLE+10 ----
        mov  ax,employees[bx]
        mov  es:[di+10],ax

        ; ---- 人均收入 = 收入 / 雇员数 ----
        mov  ax,word ptr incomes[si]
        mov  dx,word ptr incomes[si+2]
        mov  cx,employees[bx]

        cmp  cx,0
        je   fill_zero
        cmp  dx,cx                  ; DX >= 除数 -> 商会超过 16 位
        jae  fill_overflow

        div  cx                     ; DX:AX / CX -> AX=商, DX=余数
        jmp  fill_store

fill_zero:
        xor  ax,ax
        jmp  fill_store
fill_overflow:
        mov  ax,0ffffh              ; 数据不会走到这里, 仅作保护

fill_store:
        mov  es:[di+13],ax

        add  si,4
        add  bx,2
        add  di,16
        dec  bp
        jnz  fill_loop

        pop  bp
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret
fill_table endp

CSEG    ends

        end
