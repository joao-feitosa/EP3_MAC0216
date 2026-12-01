global le_byte_arquivo

section .text

le_byte_arquivo:
    mov r8, [rsp+8]        ;descritor do arquivo
    mov r9, [rsp+16]       ;endereco para guardar o byte

    mov rax, 0             ;syscall: read    
    mov rdi, r8                     
    mov rsi, r9
    mov rdx, 1             ;numero de bytes a ser lido (um)
    syscall

    ret                    ;retorna em rax o numero de bytes lido