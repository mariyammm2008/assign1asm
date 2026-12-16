; Assignment 1: Numeric Data Inspector
; x86-64, NASM syntax, SASM IDE

section .data
    byte_value   db 0x2A                 ; 1 byte
    word_value   dw 0x1234               ; 2 bytes
    dword_value  dd 0x12345678           ; 4 bytes
    qword_value  dq 0x1122334455667788   ; 8 bytes
    first_number dq 125                  ; 8 bytes
    second_number dq 8                   ; 8 bytes
    signed_number dq -37                 ; 8 bytes

    MULTIPLIER equ 3                     ; constant, does not take memory

section .bss
    byte_copy    resq 1
    word_copy    resq 1
    dword_copy   resq 1
    qword_copy   resq 1
    first_copy   resq 1
    second_copy  resq 1

    ; results of arithmetic operations
    sum_result        resq 1             ; 133
    difference_result resq 1             ; 117
    product_result    resq 1             ; 1000
    quotient          resq 1             ; 15
    remainder         resq 1             ; 5
    signed_result     resq 1             ; -29
    scaled_result     resq 1             ; 375

    verify_flag  resq 1                  ; 0 = false, 1 = true

section .text
global main

main:
    xor eax, eax                         ; return 0
    ret
