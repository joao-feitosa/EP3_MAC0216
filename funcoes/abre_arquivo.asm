global abre_arquivo

section .text

abre_arquivo:
    mov r8, [rsp+8]        ;endereco do nome do arquivo
    mov r9, [rsp+16]       ;modo de abertura

    mov rax, 2             ;syscall open
    mov rdi, r8
    mov rsi, r9            ;modo de abertura
    mov rdx, 438           ;permissoes
    syscall

    ret                    ;retorna o descritor do arquivo em rax