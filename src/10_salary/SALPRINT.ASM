;==============================================================
; SALPRINT.ASM -- 按 TABLE 段内容打印工资表
;
; 输出格式:
;   1975 16 3 5
;   1976 22 7 3
;   ...
;   1995 5937000 17800 333
;
; 收入是 32 位无符号数, 不能直接用 "DX:AX / 10" 反复取余:
; 5937000 / 10 = 593700 > 65535, 会触发 DIV 溢出.
; 因此 putdec32 采用两步除法:
;   先 high / 10, 再 (余数:low) / 10, 商仍为 32 位.
;==============================================================

        .8086

TABLE   segment para public 'TABLE'
TABLE   ends

        extrn  table_buf:byte

CSEG    segment para public 'CODE'
        assume cs:CSEG, ds:TABLE

        public print_table

;--------------------------------------------------------------
; print_table : 打印 21 行
;--------------------------------------------------------------
print_table proc near
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push bp

        mov  ax,TABLE
        mov  ds,ax

        xor  di,di                  ; TABLE 行偏移
        mov  bp,21

row_loop:
        ; 年份 4 字节
        mov  cx,4
        mov  si,di
year_loop:
        mov  al,[si]
        call putchar
        inc  si
        loop year_loop

        mov  al,' '
        call putchar

        ; 收入 dword
        mov  ax,[di+5]
        mov  dx,[di+7]
        call putdec32

        mov  al,' '
        call putchar

        ; 雇员数 word
        mov  ax,[di+10]
        call putdec16

        mov  al,' '
        call putchar

        ; 人均收入 word
        mov  ax,[di+13]
        call putdec16

        call newline

        add  di,16
        dec  bp
        jnz  row_loop

        pop  bp
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret
print_table endp

;--------------------------------------------------------------
; putdec16 : AX -> 十进制
;--------------------------------------------------------------
putdec16 proc near
        push ax
        push bx
        push cx
        push dx

        mov  bx,10
        xor  cx,cx
pd16_loop:
        xor  dx,dx
        div  bx
        push dx
        inc  cx
        cmp  ax,0
        jne  pd16_loop
pd16_print:
        pop  dx
        add  dl,'0'
        mov  al,dl
        call putchar
        loop pd16_print

        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret
putdec16 endp

;--------------------------------------------------------------
; putdec32 : DX:AX -> 十进制, 不产生 DIV 溢出
;--------------------------------------------------------------
putdec32 proc near
        push ax
        push bx
        push cx
        push dx
        push si
        push di

        mov  bx,10
        xor  cx,cx
pd32_loop:
        ; 第一步: high / 10
        push ax
        mov  ax,dx
        xor  dx,dx
        div  bx                     ; AX=high/10, DX=high%10
        mov  si,ax                  ; SI=商的高 16 位

        ; 第二步: (high%10 : low) / 10
        pop  ax
        div  bx                     ; AX=商的低 16 位, DX=当前十进制位
        push dx
        inc  cx

        mov  dx,si                  ; DX:AX = 32 位商
        mov  di,ax
        or   di,dx
        jnz  pd32_loop

pd32_print:
        pop  dx
        add  dl,'0'
        mov  al,dl
        call putchar
        loop pd32_print

        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret
putdec32 endp

;--------------------------------------------------------------
; putchar : AL 中的字符输出
;--------------------------------------------------------------
putchar proc near
        push ax
        push cx
        push dx
        mov  dl,al
        mov  ah,2
        int  21h
        pop  dx
        pop  cx
        pop  ax
        ret
putchar endp

;--------------------------------------------------------------
; newline : CR LF
;--------------------------------------------------------------
newline proc near
        mov  al,13
        call putchar
        mov  al,10
        call putchar
        ret
newline endp

CSEG    ends

        end
