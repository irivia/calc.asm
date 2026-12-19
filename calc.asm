section .data
    firstnum db "x: "
    secondnum db "y: "
    equal db "= "
    newline db 10
    prompt db "Choose from the following operations:", 10 ,"1) addition", 10, "2) subtraction", 10, "3) multiplication", 10, "4) division", 10, "Operation number: " 
    prompt_len equ $ - prompt
    missing_op db "Error: no operation was chosen", 10
    missing_op_len equ $ - missing_op
    invalid_op db "Error: invalid operation", 10
    invalid_op_len equ $ - invalid_op
    jmp_table0 dq _start.add_nums
    jmp_table1 dq _start.sub_nums
    jmp_table2 dq _start.mul_nums
    jmp_table3 dq _start.div_nums

%define BUFFER_SIZE 256
section .bss
    buffer resb BUFFER_SIZE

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
    write_to_stdout prompt, prompt_len
    read_from_stdin buffer, BUFFER_SIZE

    cmp rax, 2
    jl .missing_op
    jne .invalid_op

    cmp byte [rel buffer], byte '1'
    jl .invalid_op

    cmp byte [rel buffer], byte '4'
    jg .invalid_op

    mov rcx, 0
    mov cl, byte [rel buffer]
    sub cl, '1'
    push rcx

    write_to_stdout firstnum, 3
    read_from_stdin buffer, BUFFER_SIZE

    mov rdi, buffer
    mov rsi, rax
    sub rsi, 1
    call str_to_uint

    push rax

    write_to_stdout secondnum, 3
    read_from_stdin buffer, BUFFER_SIZE

    mov rdi, buffer
    mov rsi, rax
    sub rsi, 1
    call str_to_uint

    mov rbx, rax
    pop rax

    pop rcx

    jmp [rcx * 8 + jmp_table0]

.add_nums:
    add rax, rbx
    jmp .print_output

.sub_nums:
    sub rax, rbx
    jmp .print_output

.mul_nums:
    mul rax, rbx
    jmp .print_output

.div_nums:
    mov rdx, 0
    div rbx
    jmp .print_output

.print_output:
    mov rdi, rax
    mov rsi, buffer
    mov rdx, BUFFER_SIZE
    call uint_to_str
    mov rbx, rax

    write_to_stdout equal, 2
    write_to_stdout buffer, rbx
    write_to_stdout newline, 1

    exit 0

.missing_op:
    write_to_stdout missing_op, missing_op_len
    exit 1

.invalid_op:
    write_to_stdout invalid_op, invalid_op_len
    exit 1

str_to_uint:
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
    sub r8b, byte '0'

    mov r9, r10
    mul r9, r8
    add rax, r9

    mul r10, 10
    jmp .loop
.ret:
    pop rbp
    ret

uint_to_str:
    push rbp
    mov rbp, rsp

    cmp rdx, 1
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
    add al, byte '0'
    mov [r8 + rsi], al

    inc r8
    jmp .adding_to_buffer

.ret:
    mov rax, r8
    pop rbp
    ret
