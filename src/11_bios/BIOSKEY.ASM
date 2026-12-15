;==============================================================
; BIOSKEY.ASM -- BIOS 键盘中断 INT 16h + 显示中断 INT 10h
;
; 功能:
;   1. 轮询键盘, 读取按键
;   2. 可显示字符用 INT 10h/AH=0Eh 回显
;   3. 检测到左 Shift (2Ah) 或右 Shift (36h) 后结束
;   4. 不使用 INT 21h
;
; 说明:
;   - INT 16h/AH=02h: 读 Shift 状态, AL bit0=右 Shift, bit1=左 Shift
;   - INT 16h/AH=01h: 查询是否有按键, ZF=1 表示无
;   - INT 16h/AH=00h: 读按键, AH=扫描码, AL=ASCII
;   - INT 10h/AH=0Eh: 电传方式显示 AL 中的字符
;   - 结束时用 RET 返回 DOS (COM 程序入口栈中有返回到 PSP:0000 的地址,
;     那里是 DOS 的 INT 20h 指令), 程序自身没有使用 INT 21h.
;==============================================================

        .8086
CSEG    segment para public 'CODE'
        assume cs:CSEG, ds:CSEG, ss:CSEG, es:CSEG
        org 100h

start:
        push cs
        pop  ds                    ; COM 程序: DS=CS

        mov  si,offset prompt
        call printstr

poll_loop:
        ; ---- 先查 Shift 状态: 左/右 Shift 都退出 ----
        mov  ah,02h
        int  16h
        test al,03h                ; bit0 右 Shift, bit1 左 Shift
        jnz  done

        ; ---- 查询是否有按键 ----
        mov  ah,01h
        int  16h
        jz   poll_loop             ; ZF=1: 没有按键

        ; ---- 读取按键: AH=扫描码, AL=ASCII ----
        mov  ah,00h
        int  16h

        ; Shift 键单独按下时也可能返回扫描码
        cmp  ah,2ah                ; 左 Shift
        je   done
        cmp  ah,36h                ; 右 Shift
        je   done

        ; 扩展键 (AL=0, 如方向键) 没有对应 ASCII 字符, 不显示
        test al,al
        jz   poll_loop

        ; ---- 显示字符: INT 10h 电传输出 ----
        mov  ah,0eh
        mov  bx,0007h              ; BH=页号 0, BL=前景色 7
        int  10h
        jmp  poll_loop

done:
        ret                        ; 返回 DOS

;--------------------------------------------------------------
; printstr: 用 INT 10h 显示 DS:SI 的 0 结尾字符串
;--------------------------------------------------------------
printstr proc near
        push ax
        push bx
        push si
ps_loop:
        lodsb
        test al,al
        jz   ps_done
        mov  ah,0eh
        mov  bx,0007h
        int  10h
        jmp  ps_loop
ps_done:
        pop  si
        pop  bx
        pop  ax
        ret
printstr endp

prompt  db 'BIOS INT 16h/10h echo. Press keys; press Shift to exit.',13,10,0

CSEG    ends

        end start
