	ifndef	??version
?debug	macro
	endm
$comm	macro	name,dist,size,count
	comm	dist name:BYTE:count*size
	endm
	else
$comm	macro	name,dist,size,count
	comm	dist name[size]:BYTE:count
	endm
	endif
	?debug	S "ovfmain.c"
	?debug	C E971468F5D096F76666D61696E2E63
	?debug	C E990984F561A433A5C545552424F43335C494E434C5544455C7374+
	?debug	C 64696F2E68
	?debug	C E990984F561A433A5C545552424F43335C494E434C5544455C5F64+
	?debug	C 6566732E68
	?debug	C E990984F561A433A5C545552424F43335C494E434C5544455C5F6E+
	?debug	C 756C6C2E68
_TEXT	segment byte public 'CODE'
_TEXT	ends
DGROUP	group	_DATA,_BSS
	assume	cs:_TEXT,ds:DGROUP
_DATA	segment word public 'DATA'
d@	label	byte
d@w	label	word
_DATA	ends
_BSS	segment word public 'BSS'
b@	label	byte
b@w	label	word
_BSS	ends
_TEXT	segment byte public 'CODE'
   ;	
   ;	int add_with_into(int a, int b)
   ;	
	assume	cs:_TEXT
_add_with_into	proc	near
	push	bp
	mov	bp,sp
   ;	
   ;	{
   ;	    g_a = a;
   ;	
	mov	ax,word ptr [bp+4]
	mov	word ptr DGROUP:_g_a,ax
   ;	
   ;	    g_b = b;
   ;	
	mov	ax,word ptr [bp+6]
	mov	word ptr DGROUP:_g_b,ax
   ;	
   ;	
   ;	    asm mov ax, g_a
   ;	
 	mov	 ax, DGROUP:_g_a
   ;	
   ;	    asm add ax, g_b
   ;	
 	add	 ax, DGROUP:_g_b
   ;	
   ;	    asm into
   ;	
 	into	
   ;	
   ;	    asm mov g_result, ax
   ;	
 	mov	 DGROUP:_g_result, ax
   ;	
   ;	
   ;	    return g_result;
   ;	
	mov	ax,word ptr DGROUP:_g_result
	jmp	short @1@198
@1@198:
   ;	
   ;	}
   ;	
	pop	bp
	ret	
_add_with_into	endp
   ;	
   ;	void main(void)
   ;	
	assume	cs:_TEXT
_main	proc	near
	push	bp
	mov	bp,sp
	push	si
   ;	
   ;	{
   ;	    int r;
   ;	
   ;	    printf("C inline asm + custom INT 4 (INTO) overflow handler\n");
   ;	
	mov	ax,offset DGROUP:s@
	push	ax
	call	near ptr _printf
	pop	cx
   ;	
   ;	    printf("No JO/JNO; overflow is trapped by INTO.\n\n");
   ;	
	mov	ax,offset DGROUP:s@+53
	push	ax
	call	near ptr _printf
	pop	cx
   ;	
   ;	    fflush(stdout);
   ;	
	mov	ax,offset DGROUP:__streams+16
	push	ax
	call	near ptr _fflush
	pop	cx
   ;	
   ;	
   ;	    install_int4();
   ;	
	call	near ptr _install_int4
   ;	
   ;	    printf("old INT 4 vector saved: %04X:%04X\n\n", old_seg, old_off);
   ;	
	push	word ptr DGROUP:_old_off
	push	word ptr DGROUP:_old_seg
	mov	ax,offset DGROUP:s@+95
	push	ax
	call	near ptr _printf
	add	sp,6
   ;	
   ;	    fflush(stdout);
   ;	
	mov	ax,offset DGROUP:__streams+16
	push	ax
	call	near ptr _fflush
	pop	cx
   ;	
   ;	
   ;	    ovf_count = 0;
   ;	
	mov	word ptr DGROUP:_ovf_count,0
   ;	
   ;	    printf("test 1: 100 + 23\n");
   ;	
	mov	ax,offset DGROUP:s@+131
	push	ax
	call	near ptr _printf
	pop	cx
   ;	
   ;	    r = add_with_into(100, 23);
   ;	
	mov	ax,23
	push	ax
	mov	ax,100
	push	ax
	call	near ptr _add_with_into
	pop	cx
	pop	cx
	mov	si,ax
   ;	
   ;	    printf("  result = %d, ovf_count = %d  (no overflow)\n\n", r, ovf_count);
   ;	
	push	word ptr DGROUP:_ovf_count
	push	si
	mov	ax,offset DGROUP:s@+149
	push	ax
	call	near ptr _printf
	add	sp,6
   ;	
   ;	    fflush(stdout);
   ;	
	mov	ax,offset DGROUP:__streams+16
	push	ax
	call	near ptr _fflush
	pop	cx
   ;	
   ;	
   ;	    ovf_count = 0;
   ;	
	mov	word ptr DGROUP:_ovf_count,0
   ;	
   ;	    printf("test 2: 32767 + 1\n");
   ;	
	mov	ax,offset DGROUP:s@+196
	push	ax
	call	near ptr _printf
	pop	cx
   ;	
   ;	    r = add_with_into(32767, 1);
   ;	
	mov	ax,1
	push	ax
	mov	ax,32767
	push	ax
	call	near ptr _add_with_into
	pop	cx
	pop	cx
	mov	si,ax
   ;	
   ;	    printf("  result = %d, ovf_count = %d\n", r, ovf_count);
   ;	
	push	word ptr DGROUP:_ovf_count
	push	si
	mov	ax,offset DGROUP:s@+215
	push	ax
	call	near ptr _printf
	add	sp,6
   ;	
   ;	    if (ovf_count) {
   ;	
	cmp	word ptr DGROUP:_ovf_count,0
	je	short @2@86
   ;	
   ;	        printf("  overflow caught by INT 4 handler; signed result is invalid\n");
   ;	
	mov	ax,offset DGROUP:s@+246
	push	ax
	call	near ptr _printf
	pop	cx
@2@86:
   ;	
   ;	    }
   ;	    fflush(stdout);
   ;	
	mov	ax,offset DGROUP:__streams+16
	push	ax
	call	near ptr _fflush
	pop	cx
   ;	
   ;	
   ;	    restore_int4();
   ;	
	call	near ptr _restore_int4
   ;	
   ;	    printf("\nINT 4 vector restored to %04X:%04X.\n", old_seg, old_off);
   ;	
	push	word ptr DGROUP:_old_off
	push	word ptr DGROUP:_old_seg
	mov	ax,offset DGROUP:s@+308
	push	ax
	call	near ptr _printf
	add	sp,6
   ;	
   ;	    fflush(stdout);
   ;	
	mov	ax,offset DGROUP:__streams+16
	push	ax
	call	near ptr _fflush
	pop	cx
   ;	
   ;	}
   ;	
	pop	si
	pop	bp
	ret	
_main	endp
_TEXT	ends
_BSS	segment word public 'BSS'
_g_result	label	word
	db	2 dup (?)
_g_b	label	word
	db	2 dup (?)
_g_a	label	word
	db	2 dup (?)
_old_seg	label	word
	db	2 dup (?)
_old_off	label	word
	db	2 dup (?)
_ovf_count	label	word
	db	2 dup (?)
	?debug	C E9
_BSS	ends
_DATA	segment word public 'DATA'
s@	label	byte
	db	'C inline asm + custom INT 4 (INTO) overflow handler'
	db	10
	db	0
	db	'No JO/JNO; overflow is trapped by INTO.'
	db	10
	db	10
	db	0
	db	'old INT 4 vector saved: %04X:%04X'
	db	10
	db	10
	db	0
	db	'test 1: 100 + 23'
	db	10
	db	0
	db	'  result = %d, ovf_count = %d  (no overflow)'
	db	10
	db	10
	db	0
	db	'test 2: 32767 + 1'
	db	10
	db	0
	db	'  result = %d, ovf_count = %d'
	db	10
	db	0
	db	'  overflow caught by INT 4 handler; signed result is invalid'
	db	10
	db	0
	db	10
	db	'INT 4 vector restored to %04X:%04X.'
	db	10
	db	0
_DATA	ends
_TEXT	segment byte public 'CODE'
_TEXT	ends
	public	_main
	public	_add_with_into
	extrn	_restore_int4:near
	extrn	_install_int4:near
	public	_g_result
	public	_g_b
	public	_g_a
	public	_old_seg
	public	_old_off
	public	_ovf_count
	extrn	_printf:near
	extrn	_fflush:near
	extrn	__streams:word
_s@	equ	s@
	end
