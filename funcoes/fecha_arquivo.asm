global fecha_arquivo

section .text

fecha_arquivo:
    mov r8, [rsp+8]   ;descritor de arquivo

    mov rax, 3        ;syscall close
    mov rdi, r8
    syscall

    ret               ;retorna 0 em rax de for bem sucedido, um numero de erro caso contrario