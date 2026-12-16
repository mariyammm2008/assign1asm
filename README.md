# assignment1-numeric-inspector

**Assignment 1: Numeric Data Inspector**
Student: Khalifa Mariyam | Course: Assembly Programming | Source file: `src/numeric_inspector.asm`

## A. Project Overview

This is my first assignment in x86-64 assembly. I used NASM and the SASM IDE. The goal was to understand how numbers are stored in memory, how data moves between memory and registers, and how the CPU does basic math.

**What the program does.** The Numeric Data Inspector does not print anything to the screen. It is a program for looking at data. It declares variables of different sizes, loads them into registers, copies them to new places in memory and does some arithmetic with them. To check the results, I look at the registers and memory in the SASM debugger.

**What I implemented:**

- Variables of different sizes: byte, word, doubleword and quadword, plus one constant called `MULTIPLIER`.
- Loading values into 64-bit registers with `MOV` and `MOVZX`.
- Saving the values into the `.bss` section. I also added an automatic check: `verify_flag` becomes 1 if all copies match the original values.
- Basic arithmetic: addition, subtraction, signed multiplication and unsigned division (quotient and remainder).
- Signed addition with a negative number: -37 + 8 = -29.
- Multiplication by a constant: 125 × MULTIPLIER = 375.

## B. Environment and Program Structure

**Environment**

- IDE: SASM
- Assembler: NASM
- Architecture: x86-64
- Syntax: Intel (NASM)
- OS: Windows 11

**Sections**

| Section | What it is for |
|---------|----------------|
| `.data` | Variables with starting values: `byte_value`, `word_value`, `dword_value`, `qword_value`, `first_number`, `second_number`, `signed_number` |
| `.bss`  | Empty space reserved with `resq` for the copies, the arithmetic results and `verify_flag` |
| `.text` | The instructions that run |

**Entry point.** `global main` lets the linker see the `main` label, and `main:` is where the program starts. At the end, `xor eax, eax` and `ret` return 0, which means the program finished without errors.

**Memory and registers.** Registers (`r8`–`r11`, `rsi`, `rdi`, `rax`, `rdx`) hold the values the CPU is working with right now. Named variables are kept in memory. Most instructions can't go directly from memory to memory, so the program first loads a value into a register, works with it, and then saves it back to memory.

## C. Data Representation

**Declared data**

| Variable | Directive | Size | Hex value | Binary value |
|----------|-----------|------|-----------|--------------|
| `byte_value` | `db` | 1 byte | `0x2A` | `0010 1010` |
| `word_value` | `dw` | 2 bytes | `0x1234` | `0001 0010 0011 0100` |
| `dword_value` | `dd` | 4 bytes | `0x12345678` | `0001 0010 0011 0100 0101 0110 0111 1000` |
| `qword_value` | `dq` | 8 bytes | `0x1122334455667788` | 16 hex digits, 4 bits each (64 bits) |
| `first_number` | `dq` | 8 bytes | `0x7D` (125) | `0111 1101` |
| `second_number` | `dq` | 8 bytes | `0x08` (8) | `0000 1000` |
| `signed_number` | `dq` | 8 bytes | `0xFFFFFFFFFFFFFFDB` (-37) | two's complement |

**Constant vs variable.** `MULTIPLIER equ 3` is a constant. It doesn't use any memory: the assembler simply puts 3 everywhere `MULTIPLIER` is written. A variable is stored in memory and its value can change.

**Signed numbers.** Negative numbers are stored in two's complement: flip all the bits of the positive number and add 1. For -37: 37 = `0x25`, flipped it becomes `0x...DA`, plus 1 gives `0x...DB`. In 64 bits that is `0xFFFFFFFFFFFFFFDB`. If you read the same bits as an unsigned number, you get a very big number. After adding 8, the result is `0xFFFFFFFFFFFFFFE3`, which is -29.

## D. Data Transfer and Register Operations

**Loading values into registers**

| Instruction | What it does | Register value after |
|-------------|--------------|----------------------|
| `movzx r8, byte [byte_value]` | Loads 1 byte and fills the rest of the register with zeros | `r8 = 0x2A` |
| `movzx r9, word [word_value]` | Loads 2 bytes and fills the rest with zeros | `r9 = 0x1234` |
| `mov r10d, [dword_value]` | Loads 4 bytes. Writing to `r10d` clears the upper 32 bits of `r10` automatically | `r10 = 0x12345678` |
| `mov r11, [qword_value]` | Loads all 8 bytes | `r11 = 0x1122334455667788` |
| `mov rsi, [first_number]` | Loads the first number | `rsi = 125 (0x7D)` |
| `mov rdi, [second_number]` | Loads the second number | `rdi = 8` |

I used `MOVZX` for the byte and the word because a simple `MOV` can't load a small value into a 64-bit register. `MOVZX` makes the value 64 bits long by adding zeros on the left, so the number stays the same.

**Storing values into memory.** After that, every register is saved into its own variable in `.bss` (`byte_copy`, `word_copy`, `dword_copy`, `qword_copy`, `first_copy`, `second_copy`).

**Screenshot: registers and copies in memory.** The program is stopped at `verify_done`. The registers hold the loaded values, the copies in `.bss` are the same, and `verify_flag = 1`.

![Registers and .bss copies](docs/screenshots/registers.png)

## E. Arithmetic Operations

All operations use `rsi = 125` and `rdi = 8`. The result is calculated in `rax` and then saved to memory.

| Operation | Instructions | Result (decimal) | Result (hex) |
|-----------|--------------|------------------|--------------|
| Addition | `add rax, rdi` | `sum_result = 133` | `0x85` |
| Subtraction | `sub rax, rdi` | `difference_result = 117` | `0x75` |
| Multiplication | `imul rax, rdi` | `product_result = 1000` | `0x3E8` |
| Division (quotient) | `xor edx, edx` + `div rdi` | `quotient = 15` | `0x0F` |
| Division (remainder) | same `div rdi` | `remainder = 5` | `0x05` |
| Signed addition | `-37 + 8` | `signed_result = -29` | `0xFFFFFFFFFFFFFFE3` |
| Multiply by constant | `imul rax, MULTIPLIER` | `scaled_result = 375` | `0x177` |

**About division.** `div rdi` divides the 128-bit number `rdx:rax` by `rdi`. So before dividing, `rdx` must be set to 0 with `xor edx, edx`. If `rdx` has some old value, the result will be wrong or the program can crash. After `div`, the quotient is in `rax` and the remainder is in `rdx`.

**Check:** 125 = 8 × 15 + 5, so the quotient 15 and remainder 5 are correct.

**Screenshot: arithmetic results in memory.** The program is stopped on the last `ret`. Memory shows 133, 117, 1000, 15, 5, -29 and 375. `signed_result` in hex is `0xffffffffffffffe3`, which is -29 in two's complement.

![Arithmetic results](docs/screenshots/memory.png)

## F. Program Verification

**Automatic check.** After copying, the program loads every copy from memory and compares it with the original register using `cmp`. If any value is different, it jumps to `verify_done` and `verify_flag` stays 0. If all six values match, `verify_flag` becomes 1.

**Checking in the debugger.** I assembled the program with NASM, ran it, and checked the values in the GDB debugger. I put one breakpoint on `verify_done` (after the data transfer) and one on the last `ret` (after all arithmetic), and looked at the registers and memory. The screenshots are in sections D and E.

| What I checked | Expected | Got |
|----------------|----------|-----|
| `verify_flag` | 1 | 1 |
| `sum_result` | 133 | 133 |
| `difference_result` | 117 | 117 |
| `product_result` | 1000 | 1000 |
| `quotient` / `remainder` | 15 / 5 | 15 / 5 |
| `signed_result` | -29 | -29 |
| `scaled_result` | 375 | 375 |

**Screenshot: program execution.** The program assembles and links without errors and finishes with exit code 0.

![Assemble, link and run](docs/screenshots/build_and_run.png)

## G. Conclusion

In this assignment I learned how data of different sizes is declared in memory, how to move it into registers and back, and how the CPU adds, subtracts, multiplies and divides numbers. I also understood why `rdx` has to be cleared before `div` and how negative numbers look in two's complement. The debugger was very useful, because without any output it is the only way to see that the program works correctly.

## How to Run

1. Open `src/numeric_inspector.asm` in SASM.
2. Make sure the mode is set to x64 and the assembler is NASM (Settings → Build).
3. Press **Debug** (F5), put a breakpoint on the last `ret`, and open **Debug → Show Registers** and the memory window to see the values.

**On Linux (command line):**

```bash
nasm -f elf64 -g src/numeric_inspector.asm -o numeric_inspector.o
gcc -no-pie -z noexecstack numeric_inspector.o -o numeric_inspector
./numeric_inspector
```

## Repository Structure

```
assign1asm/
├── src/
│   └── numeric_inspector.asm
├── docs/
│   └── screenshots/
│       ├── build_and_run.png
│       ├── registers.png
│       └── memory.png
├── README.md
└── .gitignore
```
