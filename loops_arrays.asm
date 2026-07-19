; Loops and Arrays Lab
; NASM x86 Assembly for 32-bit Linux
;
; Expected results:
; counter_result   = 0
; fibonacci_result = 55
; largest          = 29

section .data
    counter_msg db "Final counter value: ", 0
    fib_msg     db "Final Fibonacci value: ", 0
    largest_msg db "Largest array value: ", 0
    newline     db 10

    ; Integer array of length 3
    numbers dd 14, 29, 7

section .bss
    counter_result   resd 1
    fibonacci_result resd 1
    largest          resd 1
    number_buffer    resb 12

section .text
    global _start

_start:

; -------------------------------------------------
; Task 1: Counter using the EBX register
; -------------------------------------------------

    mov ebx, 10

counter_loop:
    dec ebx
    jnz counter_loop

    mov [counter_result], ebx

; -------------------------------------------------
; Task 2: Fibonacci sequence
; -------------------------------------------------
; Beginning with 0 and 1, ten loop iterations
; produce a final result of 55.

    mov eax, 0
    mov ebx, 1
    mov ecx, 10

fibonacci_loop:
    mov edx, eax
    add edx, ebx

    mov eax, ebx
    mov ebx, edx

    loop fibonacci_loop

    mov [fibonacci_result], eax

; -------------------------------------------------
; Task 3: Find the largest array element
; -------------------------------------------------

    mov esi, numbers
    mov eax, [esi]

    ; Two elements remain after loading the first.
    mov ecx, 2
    add esi, 4

largest_loop:
    cmp eax, [esi]
    jge keep_largest

    mov eax, [esi]

keep_largest:
    add esi, 4
    loop largest_loop

    mov [largest], eax

; -------------------------------------------------
; Display results
; -------------------------------------------------

    mov ecx, counter_msg
    call print_string

    mov eax, [counter_result]
    call print_number

    call print_newline

    mov ecx, fib_msg
    call print_string

    mov eax, [fibonacci_result]
    call print_number

    call print_newline

    mov ecx, largest_msg
    call print_string

    mov eax, [largest]
    call print_number

    call print_newline

; Exit the program.

    mov eax, 1
    xor ebx, ebx
    int 0x80

; -------------------------------------------------
; Print a null-terminated string
; ECX contains the string address.
; -------------------------------------------------

print_string:
    push eax
    push ebx
    push edx

    xor edx, edx

find_string_length:
    cmp byte [ecx + edx], 0
    je string_length_found

    inc edx
    jmp find_string_length

string_length_found:
    mov eax, 4
    mov ebx, 1
    int 0x80

    pop edx
    pop ebx
    pop eax
    ret

; -------------------------------------------------
; Print an unsigned integer
; EAX contains the integer.
; -------------------------------------------------

print_number:
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov esi, number_buffer + 11
    mov byte [esi], 0
    mov ebx, 10

    cmp eax, 0
    jne convert_number

    dec esi
    mov byte [esi], '0'
    jmp display_number

convert_number:
    xor edx, edx
    div ebx

    add dl, '0'
    dec esi
    mov [esi], dl

    cmp eax, 0
    jne convert_number

display_number:
    mov ecx, esi
    mov edx, number_buffer + 11
    sub edx, esi

    mov eax, 4
    mov ebx, 1
    int 0x80

    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

; -------------------------------------------------
; Print a newline
; -------------------------------------------------

print_newline:
    push eax
    push ebx
    push ecx
    push edx

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    pop edx
    pop ecx
    pop ebx
    pop eax
    ret