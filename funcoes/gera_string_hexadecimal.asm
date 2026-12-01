global gera_string_hexadecimal

section .text

gera_string_hexadecimal:

    mov r8, [rsp+8]        ;valor do code point
    mov r9, [rsp+16]       ;endereco do buffer

    mov byte [r9], '0'    ;coloca 0x no começo
    mov byte [r9+1], 'x'

    mov r10, 2
    mov rcx, 0
    mov rax, r8

.loop_div:
    mov rdx, rax
    and rdx, 0xF          ;pega os ultimos 4 bits (um digito hex)

    cmp dl, 9
    jbe .numero

    add dl, 55            ;ex:10 + 55 = 65 = A
    jmp .empilha


.numero:
    add dl, '0'           ;vira caracter 0-9

.empilha:
    push rdx
    inc rcx

    shr rax, 4            ;anda 4 bits pra direta (divide por 16)
    cmp rax, 0
    jne .loop_div

.loop_escreve:
    cmp rcx, 0
    je .fim

    pop rdx
    mov [r9+r10], dl
    inc r10
    dec rcx
    jmp .loop_escreve


.fim:
    mov byte [r9+r10], 10    ;coloca o enter (LF)
    inc r10
    mov byte [r9+r10], 0     ;fecha a string com NUL
    ret
