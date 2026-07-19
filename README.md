# Loops and Arrays in Assembly Language

## Objective

The objective of this activity is to demonstrate how loops, registers, and arrays can be used in x86 Assembly language.

This program completes the following tasks:

1. Generates a counter using the `EBX` register.
2. Calculates a Fibonacci result of `55`.
3. Defines an integer array of length three and determines its largest element.

## Program Requirements

The program was written using NASM syntax for a 32-bit Linux environment. It can be assembled, linked, executed, and debugged using NASM, GNU linker, and GDB.

## Program Results

The program uses the following values:

| Task                  | Result |
| --------------------- | -----: |
| Final counter value   |      0 |
| Final Fibonacci value |     55 |
| Largest array element |     29 |

The integer array contains:

```text
14, 29, 7
```

Therefore, the largest element is `29`.

---

# Task 1: Counter Using the EBX Register

The counter begins by placing the value `10` in the `EBX` register.

```nasm
mov ebx, 10
```

The loop decreases `EBX` by one during each iteration:

```nasm
counter_loop:
    dec ebx
    jnz counter_loop
```

The `DEC` instruction subtracts one from `EBX`. The `JNZ` instruction repeats the loop while the zero flag is not set.

When `EBX` reaches zero, the zero flag is set and the loop ends. The final counter value is then stored in memory:

```nasm
mov [counter_result], ebx
```

## Counter Debugging Findings

While debugging the program, I observed that the `EBX` register decreased by one during each loop iteration.

The values changed as follows:

```text
10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0
```

When `EBX` reached zero, the `JNZ` instruction did not jump back to the beginning of the loop. This demonstrated how the zero flag controls conditional loops.

The optimized version is efficient because it uses the register itself as the counter and does not require a separate comparison instruction.

---

# Task 2: Fibonacci Sequence

The Fibonacci sequence begins with zero and one. Each new value is calculated by adding the two previous values.

The program initializes the registers as follows:

```nasm
mov eax, 0
mov ebx, 1
mov ecx, 10
```

The registers have these purposes:

| Register | Purpose                                |
| -------- | -------------------------------------- |
| `EAX`    | Stores the previous Fibonacci number   |
| `EBX`    | Stores the current Fibonacci number    |
| `EDX`    | Temporarily stores the next number     |
| `ECX`    | Controls the number of loop iterations |

The Fibonacci loop is:

```nasm
fibonacci_loop:
    mov edx, eax
    add edx, ebx
    mov eax, ebx
    mov ebx, edx
    loop fibonacci_loop
```

During every iteration, the program adds the two previous numbers and updates the registers.

The values progress as follows:

```text
0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55
```

After ten loop iterations, the value stored in `EAX` is `55`.

The result is stored in the `fibonacci_result` variable:

```nasm
mov [fibonacci_result], eax
```

---

# Task 3: Finding the Largest Array Element

The program defines an integer array of length three:

```nasm
numbers dd 14, 29, 7
```

The program initially assumes that the first element is the largest:

```nasm
mov esi, numbers
mov eax, [esi]
```

The `ESI` register stores the address of the current array element. The `EAX` register stores the largest value found so far.

Because the first element has already been loaded, only two more elements need to be examined:

```nasm
mov ecx, 2
add esi, 4
```

Each array element is a double word containing four bytes. Therefore, the program adds four to `ESI` to move to the next element.

The comparison loop is:

```nasm
largest_loop:
    cmp eax, [esi]
    jge keep_largest
    mov eax, [esi]

keep_largest:
    add esi, 4
    loop largest_loop
```

If the current value in `EAX` is greater than or equal to the array element, the value remains unchanged.

If the array element is larger, it replaces the value in `EAX`.

The comparisons are:

| Current largest | Array element |                 Result |
| --------------: | ------------: | ---------------------: |
|              14 |            29 | 29 becomes the largest |
|              29 |             7 | 29 remains the largest |

The final result is stored in the uninitialized variable named `largest`:

```nasm
mov [largest], eax
```

The final value of `largest` is `29`.

---

# Flowchart

```mermaid
flowchart TD
    A([Start]) --> B[Set EBX to 10]
    B --> C[Decrease EBX by 1]
    C --> D{Is EBX zero?}
    D -- No --> C
    D -- Yes --> E[Store counter result]

    E --> F[Set Fibonacci values to 0 and 1]
    F --> G[Set loop counter to 10]
    G --> H[Add the two Fibonacci values]
    H --> I[Update previous and current values]
    I --> J{Have 10 iterations completed?}
    J -- No --> H
    J -- Yes --> K[Store Fibonacci result]

    K --> L[Load first array element as largest]
    L --> M[Move to next array element]
    M --> N{Is array element larger?}
    N -- Yes --> O[Replace largest value]
    N -- No --> P[Keep current largest]
    O --> Q{Are more elements available?}
    P --> Q
    Q -- Yes --> M
    Q -- No --> R[Store largest value]

    R --> S[Display all results]
    S --> T([End])
```

---

# Challenges Encountered

One challenge was keeping track of the different purposes of the registers. Registers such as `EAX`, `EBX`, `ECX`, `EDX`, and `ESI` were used for different operations throughout the program. I had to make sure that a value was stored in memory before reusing a register for another task.

Another challenge was calculating the Fibonacci sequence correctly. The program needed to preserve the two previous numbers while also calculating the next number. I used `EDX` as a temporary register so that the values in `EAX` and `EBX` could be updated without losing the result.

Finding the largest array element also required careful pointer movement. Each array element is four bytes because it is defined with `DD`. Therefore, I had to add four to the `ESI` register after each comparison.

Debugging helped me understand how the loop instructions changed the register values and flags. Watching the variables in GDB confirmed that the counter ended at zero, the Fibonacci result was 55, and the largest array element was 29.

---

# Building and Running the Program

## Install NASM and GDB

In a GitHub Codespace terminal, run:

```bash
sudo apt update
sudo apt install nasm gcc-multilib gdb -y
```

## Assemble the Program

```bash
nasm -f elf32 -g -F dwarf loops_arrays.asm -o loops_arrays.o
```

## Link the Program

```bash
ld -m elf_i386 loops_arrays.o -o loops_arrays
```

## Run the Program

```bash
./loops_arrays
```

Expected output:

```text
Final counter value: 0
Final Fibonacci value: 55
Largest array value: 29
```

---

# Debugging with GDB

Start GDB with:

```bash
gdb ./loops_arrays
```

Inside GDB, enter:

```gdb
layout asm
layout regs
break _start
watch (int) counter_result
watch (int) fibonacci_result
watch (int) largest
run
```

Use the following command to move through the program one instruction at a time:

```gdb
stepi
```

Useful commands include:

```gdb
info registers
```

```gdb
print (int) counter_result
```

```gdb
print (int) fibonacci_result
```

```gdb
print (int) largest
```

Expected final variable values:

```text
counter_result = 0
fibonacci_result = 55
largest = 29
```

To exit GDB, enter:

```gdb
quit
```

---

# Repository Contents

The GitHub repository contains:

```text
README.md
loops_arrays.asm
```

The `README.md` file contains the task explanations, flowchart, challenges, building instructions, expected results, and debugging instructions.

The `loops_arrays.asm` file contains the complete Assembly language program.