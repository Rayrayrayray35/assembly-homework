;==============================================================
; OVFINT.ASM -- 重写 INT 4 (INTO 溢出中断) 服务程序
;
; 提供三个 C 可调用的过程:
;   install_int4 : 保存 0000:0010 处的旧向量, 写入新向量
;   restore_int4 : 恢复旧向量
;   new_int4     : 自定义 ISR, 打印提示, 设置 ovf_count, 清 OF, IRET
;
; 实模式中断向量: 4 号中断的向量地址 = 0000h:0010h
;   [0000:0010] = 偏移, [0000:0012] = 段地址
;==============================================================

        .8086

_DATA   segment word public 'DATA'
_DATA   ends
DGROUP  group   _DATA

        extrn  _ovf_count:word
        extrn  _old_off:word
        extrn  _old_seg:word

_TEXT   segment byte public 'CODE'
        assume cs:_TEXT, ds:DGROUP

        public _install_int4, _restore_int4, _new_int4

;--------------------------------------------------------------
; install_int4: 保存旧 INT 4 向量, 安装 new_int4
;--------------------------------------------------------------
_install_int4 proc near
        push ax
        push es
        pushf
        cli
        xor  ax,ax
        mov  es,ax
        mov  ax,word ptr es:[0010h]
        mov  word ptr [_old_off],ax
        mov  ax,word ptr es:[0012h]
        mov  word ptr [_old_seg],ax
        mov  word ptr es:[0010h],offset _new_int4
        mov  word ptr es:[0012h],seg _new_int4
        popf
        pop  es
        pop  ax
        ret
_install_int4 endp

;--------------------------------------------------------------
; restore_int4: 恢复旧 INT 4 向量
;--------------------------------------------------------------
_restore_int4 proc near
        push ax
        push es
        pushf
        cli
        xor  ax,ax
        mov  es,ax
        mov  ax,word ptr [_old_off]
        mov  word ptr es:[0010h],ax
        mov  ax,word ptr [_old_seg]
        mov  word ptr es:[0012h],ax
        popf
        pop  es
        pop  ax
        ret
_restore_int4 endp

;--------------------------------------------------------------
; new_int4: 自定义 INTO 中断服务程序
;   入口: CPU 已压入 IP, CS, FLAGS
;   栈帧: [bp+2]=IP, [bp+4]=CS, [bp+6]=FLAGS
;--------------------------------------------------------------
_new_int4 proc far
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        push ds
        push es
        push si
        push di

        ; 标记溢出发生
        mov  word ptr [_ovf_count],1

        ; 清保存的 FLAGS 中的 OF (bit 11 = 0800h), 返回后 OF=0
        and  word ptr [bp+6],0f7ffh

        ; 用 BIOS INT 10h 输出提示, 避免在 ISR 中调用 DOS
        push cs
        pop  ds
        mov  si,offset msg
        call printstr

        pop  di
        pop  si
        pop  es
        pop  ds
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        iret
_new_int4 endp

;--------------------------------------------------------------
; printstr: 用 INT 10h/AH=0Eh 输出 DS:SI 的 0 结尾字符串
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

msg     db '*** INT 4 (INTO): signed overflow caught! ***',13,10,0

_TEXT   ends

        end
