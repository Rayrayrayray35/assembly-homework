# 汇编语言 作业 11 · BIOS 键盘中断调用（INT 16h / INT 10h）

> 题目：调用 BIOS 的键盘中断 `INT 16h` 和显示中断 `INT 10h`，获取按键信息并显示对应字符，直到用户按下 Shift 键（左右任意一个）后结束程序。不允许使用 `INT 21h`。
>
> 环境：DOSBox 0.74-3 + MASM 5.10 + LINK 3.64 + EXE2BIN。

---

## 一、题目要求

1. 用 BIOS `INT 16h` 读取键盘；
2. 用 BIOS `INT 10h` 显示字符；
3. 按左 Shift 或右 Shift 都结束程序；
4. 理解 `INT 21h`（DOS 中断）与 BIOS 中断的关系；
5. 程序中不允许使用 `INT 21h`。

---

## 二、程序结构

源文件：`src/11_bios/BIOSKEY.ASM`，输出 `BIOSKEY.COM`（129 字节）。

主循环：

```text
       ┌─────────────────────────────┐
       │ INT 16h / AH=02h            │
       │ 读 Shift 状态               │
       └──────────────┬──────────────┘
                      │ AL bit0=右 Shift, bit1=左 Shift
              ┌───────┴────────┐
              │ 有 Shift?      │── 是 ──► RET 返回 DOS
              └───────┬────────┘
                      │ 否
       ┌──────────────┴──────────────┐
       │ INT 16h / AH=01h            │
       │ 查询键盘缓冲区              │
       └──────────────┬──────────────┘
                      │ ZF=1: 没有按键 ──► 回到循环开头
                      │ ZF=0: 有按键
       ┌──────────────┴──────────────┐
       │ INT 16h / AH=00h            │
       │ 读按键: AH=扫描码, AL=ASCII │
       └──────────────┬──────────────┘
                      │ AH=2Ah 或 36h? ── 是 ──► RET 返回 DOS
                      │ AL=0 (扩展键) ──► 不显示, 回循环
       ┌──────────────┴──────────────┐
       │ INT 10h / AH=0Eh            │
       │ 电传输出 AL 中的字符        │
       └──────────────┬──────────────┘
                      └──► 回到循环开头
```

### 2.1 INT 16h 的三个功能

| AH | 功能 | 返回 |
|---|---|---|
| `00h` | 读键盘 | `AH`=扫描码，`AL`=ASCII |
| `01h` | 查询是否有按键 | `ZF=0` 有键，`AX`=按键；`ZF=1` 无键 |
| `02h` | 读 Shift 状态 | `AL` 标志位：bit0=右 Shift，bit1=左 Shift |

### 2.2 为什么同时用 AH=02h 和 AH=00h？

单独按 Shift 时，BIOS 的键盘缓冲区不一定会产生一个普通按键，`AH=00h` 可能一直等不到。因此先轮询 `AH=02h` 的 Shift 状态位，再查 `AH=01h` 是否有按键；这样：

- 左/右 Shift 单独按下：`AL & 03h != 0`，立即退出；
- Shift 和其他键一起按下：也会在下一轮先看到 Shift 状态，退出；
- 另外仍检查 `AH=2Ah` / `AH=36h`，作为扫描码层面的双重保护。

### 2.3 INT 10h 显示

使用 `INT 10h / AH=0Eh`（电传方式）：

```asm
mov  ah,0eh
mov  bx,0007h       ; BH=页号 0, BL=前景色 7
int  10h            ; 显示 AL 中的字符, 光标前进
```

提示字符串也由 `printstr` 用同样的 `INT 10h` 输出，没有使用 `INT 21h`。

### 2.4 不用 INT 21h，程序怎么结束？

`BIOSKEY` 是 `.COM` 程序：

```asm
        org 100h
CSEG    segment para public 'CODE'
start:
        push cs
        pop  ds
        ...
done:
        ret
```

DOS 加载 `.COM` 时，栈顶保存了返回到 `PSP:0000` 的地址；`PSP:0000` 处是 DOS 的 `INT 20h` 指令。因此 `RET` 就能返回 DOS，程序自身没有使用 `INT 21h`。

---

## 三、INT 21h 与 BIOS 中断的关系

### 3.1 分层关系

```text
应用程序
   │
   ├── INT 21h (DOS 系统调用)
   │        │
   │        └── 可能调用 BIOS，也可能直接操作硬件/自己的缓冲区
   │
   └── INT 10h / INT 16h (BIOS 固件调用)
            │
            └── 直接操作显示控制器 / 键盘控制器和 BIOS 数据区
```

- **BIOS 中断**：由主板 ROM BIOS 提供，向量 `10h`（显示）、`16h`（键盘）等。BIOS 在 DOS 启动前就已经可用，启动阶段和引导程序可以直接调用。
- **DOS 中断 `INT 21h`**：由 DOS 安装并接管，提供更高层的文件、目录、内存、进程、标准输入输出等功能。DOS 是建立在 BIOS 之上的，`INT 21h` 的某些功能内部会调用 `INT 10h` / `INT 16h`，也可能直接读写硬件或 DOS 自己的缓冲区，不能简单认为每个 `INT 21h` 都一对一地调用某条 BIOS 中断。

### 3.2 键盘输入对比

- `INT 16h / AH=00h`：直接读 BIOS 键盘缓冲区，返回扫描码 + ASCII，不做 DOS 缓冲/编辑。
- `INT 16h / AH=01h`：非破坏性查询，缓冲区有键则 `ZF=0`。
- `INT 16h / AH=02h`：读 Shift 状态，适合检测 Shift/Ctrl/Alt。
- `INT 21h / AH=01h/06h/07h/08h/0Ah`：DOS 控制台输入，功能更上层；例如 `AH=0Ah` 带缓冲区、回显和行编辑，`AH=07h/08h` 不回显。DOS 内部通常会使用 BIOS 键盘中断或键盘缓冲区。

### 3.3 显示输出对比

- `INT 10h / AH=0Eh`：BIOS 电传输出，直接控制光标和字符显示。
- `INT 10h / AH=09h`：在指定位置写字符和属性，不移动光标。
- `INT 21h / AH=02h/06h/09h/40h`：DOS 标准输出，支持重定向、设备驱动和句柄；DOS 最终可能通过 BIOS `INT 10h` 或直接写显存完成。

### 3.4 本作业的选择

本作业要求使用 BIOS 中断，所以键盘和显示都绕过 DOS：

- 键盘：`INT 16h`
- 显示：`INT 10h`
- 程序退出：`.COM` 的 `RET`（回到 PSP:0000 的 `INT 20h`）

程序中没有 `INT 21h` 指令。

---

## 四、运行测试

测试在 DOSBox 中完成，使用 `TESTRUN.BAT`：

```bat
@echo off
CLS
BIOSKEY
SCRDUMP
```

`SCRDUMP` 是测试辅助程序（不属于 `BIOSKEY.COM`），它读取 `B800:0000` 的 80×25 文本显存并写成 `SCR.TXT`。`BIOSKEY` 返回 DOS 后，批处理才会执行 `SCRDUMP`，因此 `SCR.TXT` 的出现也证明程序确实在 Shift 后退出。

### 4.1 左 Shift 测试

输入 `abc123`，然后按左 Shift（`VK_LSHIFT`）。`SCR_LEFT.TXT` 前两行：

```text
BIOS INT 16h/10h echo. Press keys; press Shift to exit.
abc123
```

### 4.2 右 Shift 测试

输入 `xyz`，然后按右 Shift（`VK_RSHIFT`）。`SCR_RIGHT.TXT` 前两行：

```text
BIOS INT 16h/10h echo. Press keys; press Shift to exit.
xyz
```

两次测试中：

- 普通按键都被 `INT 10h` 回显；
- Shift 本身没有被回显；
- 程序在左/右 Shift 后都返回 DOS，后续 `SCRDUMP` 正常执行。

截图：`evidence/11_bios/run_left.png`、`run_right.png`。

---

## 五、构建

```dos
MASM BIOSKEY.ASM,BIOSKEY.OBJ,BIOSKEY.LST,NUL
LINK BIOSKEY.OBJ,BIOSKEY.EXE,BIOSKEY.MAP;
EXE2BIN BIOSKEY.EXE BIOSKEY.COM
```

| 项目 | 结果 |
|---|---|
| MASM | 0 Warning / 0 Severe |
| LINK | 成功，提示 `L4021: no stack segment`（COM 正常现象） |
| EXE2BIN | 成功 |
| `BIOSKEY.COM` | 129 字节 |

`BIOSKEY.MAP`：

```text
 Start  Stop   Length Name                   Class
 00000H 00180H 00181H CSEG                   CODE
Program entry point at 0000:0100
```

---

## 六、踩坑记录

1. **`ORG 100h` 必须有段定义**
   最初只写 `.8086` + `org 100h`，MASM 报 `A2062: Missing or unreachable CS` 和 `A2086: Data emitted with no segment`。加上 `CSEG segment para public 'CODE'` 后解决。

2. **LINK 3.64 不支持 `/TINY`**
   报 `L1002: TINY : unrecognized option name`。改为先 `LINK` 生成 EXE，再用 `EXE2BIN` 转 COM。

3. **LINK 的库字段不要写 `NUL`**
   `LINK BIOSKEY.OBJ,BIOSKEY.EXE,,NUL;` 报 `L1104: NUL.LIB : not valid library`。写成 `LINK BIOSKEY.OBJ,BIOSKEY.EXE,BIOSKEY.MAP;` 即可。

4. **Shift 单独按下不一定会进入普通键盘缓冲区**
   只用 `AH=00h` 可能一直等不到 Shift。用 `AH=02h` 查 Shift 状态位可以可靠检测左/右 Shift。

5. **测试时 SendKeys 输入大写字母会按 Shift**
   `SendKeys.SendWait("XYZ")` 会先按下 Shift，程序把它当退出键，所以测试用小写 `abc123`、`xyz`；Shift 本身用 `keybd_event` 单独发送。

6. **COM 没有堆栈段**
   MASM/LINK 的 `L4021: no stack segment` 是正常警告；`.COM` 程序使用 DOS 加载时提供的栈。

---

## 七、文件清单

| 文件 | 说明 |
|---|---|
| `src/11_bios/BIOSKEY.ASM` | BIOS 键盘/显示程序（INT 16h + INT 10h） |
| `evidence/11_bios/BIOSKEY.COM` | 可执行 COM，129 字节 |
| `evidence/11_bios/BIOSKEY_LST.TXT` | 汇编清单 |
| `evidence/11_bios/BIOSKEY_MAP.TXT` | 链接映射 |
| `evidence/11_bios/LST_EXCERPT.TXT` | 关键机器码/偏移摘录 |
| `evidence/11_bios/SCR_LEFT.TXT` | 左 Shift 测试的显存文本 |
| `evidence/11_bios/SCR_RIGHT.TXT` | 右 Shift 测试的显存文本 |
| `evidence/11_bios/run_left.png` / `run_right.png` | DOSBox 运行截图 |
| `evidence/11_bios/TEST_NOTES.txt` | 测试说明 |
