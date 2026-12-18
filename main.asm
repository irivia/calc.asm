section .bss
    buffer resb 256

section .data
    zero db "0"
    nine db "9"
    firstnum db "x: "
    secondnum db "y: "
    equal db "= "
    newline db 10

section .text
    global _start

%macro read_from_stdin 2
    mov rax, 0
    mov rdi, 0
    mov rsi, %1
    mov rdx, %2
    syscall
%endmacro

%macro write_to_stdout 2
    mov rax, 1
    mov rdi, 1
    mov rsi, %1
    mov rdx, %2
    syscall
%endmacro

%macro exit 1
    mov rax, 60
    mov rdi, %1
    syscall
%endmacro

%macro get_modulus 1
    push rbx
    push rdx
    
    ;; clear high half
    mov rdx, 0
    
    ;; move divisor to rbx and divide
    mov rbx, %1
    div rbx
    
    ;; move remainder to rax
    mov rax, rdx

    pop rdx
    pop rbx


%endmacro

%macro get_digit 1
    push rbx
    push rdx

    ;; clear high half
    mov rdx, 0

    ;; move unit to rbx and dividing rax by it
    mov rbx, %1
    div rbx

    cmp rax, 0
    je %%end
    ;; get result % 10
    get_modulus 10

%%end:
    pop rdx
    pop rbx
%endmacro

_start:
    write_to_stdout firstnum, 3
    read_from_stdin buffer, 256

    mov rdi, buffer
    mov rsi, rax
    sub rsi, 1
    call parse_num

    mov rbx, rax

    write_to_stdout secondnum, 3
    read_from_stdin buffer, 256

    mov rdi, buffer
    mov rsi, rax
    sub rsi, 1
    call parse_num

    add rax, rbx

    mov rdi, rax
    mov rsi, buffer
    mov rcx, 256
    call unparse_num
    mov rbx, rax

    write_to_stdout equal, 2
    write_to_stdout buffer, rbx
    write_to_stdout newline, 1

    exit 0

parse_num:
    push rbp
    mov rbp, rsp
    mov rax, 0
    cmp rsi, 1
    jl .ret
    mov r10, 1
.loop:
    sub rsi, 1
    cmp rsi, 0
    jl .ret

    mov r8b, [rsi + buffer]
    sub r8b, [rel zero]

    mov r9, r10
    mul r9, r8
    add rax, r9

    mul r10, 10
    jmp .loop
.ret:
    pop rbp
    ret

unparse_num:
    push rbp
    mov rbp, rsp

    cmp rcx, 1
    jl .ret

    mov r10, 1
    mov r8, 0
    mov r9, 0

.loop:
    mov rax, rdi
    get_modulus r10
    cmp rax, rdi
    je .adding_to_buffer
 
    mov rax, rdi
    get_digit r10
    push rax
    mul r10, 10
    inc r9
    jmp .loop

.adding_to_buffer:
    cmp r8, r9
    jge .ret
    
    pop rax
    add al, [rel zero]
    mov [r8 + rsi], al

    inc r8
    jmp .adding_to_buffer

.ret:
    mov rax, r8
    pop rbp
    ret
