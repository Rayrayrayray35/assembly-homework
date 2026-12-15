# 汇编语言课程作业

本仓库收录 8086 汇编语言课程的十二次作业：环境搭建与 Hello World、ASCII 表、进制转换、求和、九九乘法表、九九乘法表纠错、递归（斐波那契数列）、输出日历、多模块输出日历、工资计算、BIOS 键盘中断调用、重写溢出中断服务程序。
所有程序均已在 **DOSBox 0.74-3 + MASM 5.10 / LINK 3.64**（C 部分使用 **Turbo C 3.0**）下实测通过。

## 作业一览

| # | 作业内容 | 关键点 | 源码 | 报告 |
|---|----------|--------|------|------|
| 1 | 搭建 16 位汇编环境；用常规方式和 DEBUG 直接写内存两种方式输出 `Hello world!` | `INT 21H` 9 号功能；`LEA` 与 `MOV DX, OFFSET` 的区别；DOSBox 挂载 | [`src/01_hello`](src/01_hello) | [`作业1_报告.docx`](reports/作业1_报告.docx) |
| 2 | 打印小写字母 `a..z`，每行 13 个 | 双重循环；`LOOP` 与 `DEC/JNZ`；`CX` 的保存与恢复；C 语言对照 | [`src/02_ascii`](src/02_ascii) | [`作业2_报告.docx`](reports/作业2_报告.docx) |
| 3 | 1~2 位十六进制数 → 十进制；追加十进制 → 十六进制 | 缓冲输入 `0AH`；`值=值×16+位`；除 10 取余、压栈逆序输出 | [`src/03_hex_dec`](src/03_hex_dec) | [`作业3_报告.docx`](reports/作业3_报告.docx) |
| 4 | 求 `1+2+...+100`，结果分别放寄存器 / 数据段 / 栈；输入 n 求 `1+...+n`；C 实现并反汇编注释 | 16 位运算；`DX:AX ÷ 10`；`09H` 会破坏 `AH` 的坑 | [`src/04_sum`](src/04_sum) | [`作业4_求和_报告.docx`](reports/作业4_求和_报告.docx) |
| 5 | 输出 9×9 乘法表（题目 4：乘法指令和过程调用） | `CALL/RET`；过程内 `PUSH/POP` 保护 `AX/BX/CX/DX`；`MUL`；双重循环；C 反汇编对照 | [`src/05_mul9`](src/05_mul9) | [`作业5_9x9乘法表_报告.docx`](reports/作业5_9x9乘法表_报告.docx) |
| 6 | 9×9 乘法表纠错：逐项检查 81 个数据，输出错误位置 | 行优先下标 `(row-1)*9+(col-1)`；`CALL/RET` + 现场保护；数据段寻址；C 全局/局部数组反汇编对比 | [`src/06_mul9_check`](src/06_mul9_check) | [`作业6_九九乘法表纠错_报告.docx`](reports/作业6_九九乘法表纠错_报告.docx) |
| 7 | 递归求斐波那契第 n 项（1≤n≤100），输入 n 输出 F(n) | 递归 + 记忆化；24 位十进制大数；寄存器传参；栈帧与栈空间计算；调用/返回栈轨迹；C 反汇编对照 | [`src/07_fib`](src/07_fib) | [`作业7_斐波那契_报告.docx`](reports/作业7_斐波那契_报告.docx) |
| 8 | 输出指定年份（1900~2099）和月份（1~12）的月历（题目 6） | 两个代码段 + 远调用（9A/CB）；Zeller 同余式；寄存器/数据段/栈三种传参；条件跳转 ±127 与 A2053；短/近/远跳转机器码；C 反汇编对照 | [`src/08_calendar`](src/08_calendar) | [`作业8_输出日历_报告.docx`](reports/作业8_输出日历_报告.docx) |
| 9 | 改写日历为多模块：至少 3 个源程序 + 宏汇编（题目 7） | 4 个 .ASM + 1 个 .INC；PUBLIC/EXTRN + DGROUP；宏 PRINTSTR/NEWLINE/SAVEREGS/PROLOG；同段 E8 / 跨段 9A；多文件近/远调用与重定位；CALL/RET 的 CS/IP/SP 栈观察 | [`src/09_multical`](src/09_multical) | [`作业9_多模块日历_报告.docx`](reports/作业9_多模块日历_报告.docx) |
| 10 | 工资计算（王爽教材课程设计 1）：把 DATA 数据写入 TABLE，计算并打印人均收入 | 5 个源程序；DGROUP/TABLE 独立段；32 位除法防溢出；32 位十进制打印的两步除法；多模块 PUBLIC/EXTRN | [`src/10_salary`](src/10_salary) | [`作业10_工资计算_报告.docx`](reports/作业10_工资计算_报告.docx) |
| 11 | BIOS 键盘中断调用：INT 16h 读键 + INT 10h 显示，按左/右 Shift 退出 | INT 16h AH=02h/01h/00h；Shift 状态位与扫描码 2Ah/36h；INT 10h AH=0Eh 电传输出；不使用 INT 21h；COM 的 RET 返回 DOS | [`src/11_bios`](src/11_bios) | [`作业11_BIOS键盘中断_报告.docx`](reports/作业11_BIOS键盘中断_报告.docx) |
| 12 | 重写溢出中断服务程序（题目 9）：C 内联汇编 + 自定义 INT 4（INTO） | INT 4 向量 0000:0010；保存/安装/恢复向量；CF 与 OF；INTO 而非 JO/JNO；ISR 保存寄存器、清 OF、IRET；C 有符号溢出 UB | [`src/12_ovf`](src/12_ovf) | [`作业12_重写溢出中断_报告.docx`](reports/作业12_重写溢出中断_报告.docx) |

## 目录结构

```
.
├─ src/                 汇编与 C 源码（UTF-8）
│  ├─ 01_hello/         hello.asm（LEA）、hello2.asm（OFFSET）
│  ├─ 02_ascii/         ascii1.asm（LOOP）、ascii2.asm（DEC/JNZ）、ascii.c
│  ├─ 03_hex_dec/       exchange.asm
│  ├─ 04_sum/           sum1/2/3.asm、sumn.asm、sum.c、sum_compiled.asm
│  ├─ 05_mul9/          mul9.asm、mul9.c、mul9c_annotated.asm（乘法表 + 反汇编）
│  ├─ 06_mul9_check/    mul9chk.asm、mul9g.c、mul9l.c、全局/局部反汇编注释
│  ├─ 07_fib/           fib.asm（大数递归）、fib16.asm（栈轨迹）、fib_dbg.asm、fib.c、fibbig.c + 反汇编注释
│  ├─ 08_calendar/      calendar.asm（两代码段 + 远调用）、jumpdemo.asm、jumpbad.asm、cal.c + 反汇编注释
│  ├─ 09_multical/      CALMAIN/CALDATE/CALDISP/CALDATA + CALMAC.INC、CALLDEMO、CN/CF 多文件调用、CALLTRACE
│  ├─ 10_salary/        SALDATA/SALTAB/SALCALC/SALPRINT/SALMAIN（工资表 + 32 位除法）
│  ├─ 11_bios/          BIOSKEY.ASM（INT 16h/10h，Shift 退出，COM）
│  └─ 12_ovf/            OVFMAIN.C + OVFINT.ASM（C 内联汇编 + 自定义 INT 4）
├─ reports/             Word 报告（提交版）
│  └─ markdown/         同内容 Markdown，便于在线阅读
├─ evidence/            汇编/链接/运行输出（每个作业的实际结果）
├─ docs/                DOSBox 使用说明
└─ scripts/             UTF-8 → GBK/CRLF 转换脚本
```

## 环境

- DOSBox 0.74-3
- MASM 5.10（`MASM.EXE`）、LINK 3.64（`LINK.EXE`）、DEBUG（`DEBUG.EXE`）
- Turbo C 3.0（作业 2、4、5、6、7 的 C 版本使用）
- 64 位 Windows 不能直接运行 16 位 DOS 程序，必须通过 DOSBox。

DOSBox 中把工作目录挂载为 `C:`：

```dos
mount c d:\myassembly
c:
```

## 构建与运行

仓库中的 `.asm` / `.c` 为 **UTF-8**，方便在 GitHub 上阅读。MASM 5.10 在 DOS 下按 GBK（CP936）工作，且行尾应为 CRLF，因此先用脚本转换到构建目录：

```powershell
# 在仓库根目录执行；输出到 build/gbk
powershell -ExecutionPolicy Bypass -File scripts/utf8-to-gbk.ps1 -Source src -Dest build/gbk
```

然后在 DOSBox 中（以作业 3 为例）：

```dos
mount c <仓库路径>\build\gbk
c:
MASM EXCHANGE.ASM,EXCHANGE.OBJ,EXCHANGE.LST,EXCHANGE.CRF
LINK EXCHANGE.OBJ,EXCHANGE.EXE,EXCHANGE.MAP;
EXCHANGE
```

各作业的完整命令与预期输出见对应报告。

## 运行结果（摘要）

- 作业 1：`Hello world!`（常规方式与 DEBUG 直接写内存均通过）
- 作业 2：

  ```text
  abcdefghijklm
  nopqrstuvwxyz
  ```

- 作业 3：输入 `ff` → 输出 `255`；输入 `255` → 输出 `FF`
- 作业 4：`1+2+...+100 = 5050`；输入 `n=100` → `5050`
- 作业 5：输出 9×9 乘法表，9 行逐行递减，结果与题目样例一致
- 作业 6：按题面数据输出 5 个错误位置 `(1,1)、(2,3)、(4,5)、(6,6)、(8,8)`；C 全局/局部版本输出一致
- 作业 7：输入 `100` → `354224848179261915075`；`FIB16` 打印每次调用/返回的 `sp` 与栈深度，SP 每层 ±8 字节，最终回到 `0400H`
- 作业 8：输入 `2026`、`11` → 输出 2026 年 11 月月历；1900-02（28 天）、2000-02（29 天）、2099-12 等边界全部通过；18 组输出与 Python `calendar` 逐字节一致，2400 个月的星期/天数校验 `algo_bad = 0`
- 作业 9：多模块日历（4 个 .ASM + 1 个 .INC）输出与作业 8 逐字节一致；`CALL` 实测同段 `E8 53 00`、多文件同段 `E8 46 01`、跨段 `9A 00 00 0D 00`；`CALLTRACE` 看到近调用 SP-2 / 远调用 SP-4，`[SP]`/`[SP+2]` 分别是返回 IP/CS
- 作业 10：输入数据 21 年，输出 `1975 16 3 5` … `1995 5937000 17800 333`；人均收入全部正确，32 位收入 `5937000` 正常打印，无除法溢出
- 作业 11：`BIOSKEY.COM` 回显 `abc123` / `xyz`，左 Shift、右 Shift 均能退出；`SCR_LEFT.TXT`、`SCR_RIGHT.TXT` 验证显存输出，程序不含 INT 21h
- 作业 12：`100+23` 不触发 INTO；`32767+1` 触发自定义 INT 4，`ovf_count=1`；旧向量 `0070:0008` 保存并恢复；C 生成代码含 `add`/`into`，无 JO/JNO

## 说明

- `reports/` 中的 Word 报告为提交版本；Markdown 版本便于在 GitHub 直接查看。
- 汇编源码中的中文注释在仓库中为 UTF-8；直接交给 MASM 前请按上面的脚本转换为 GBK/CRLF。
- 本仓库不包含 MASM/LINK/DEBUG 等商业工具，请使用课程提供的副本。
