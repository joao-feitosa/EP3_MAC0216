global escreve_string

section .text

escreve_string:
    mov r8, [rsp+8]        ;endereco da string
    mov r9, 0              ;tamanho da string

.tamanho_string:           ;repete o loop até achar o final da string
    cmp byte [r8+r9], 0    
    je .escreve

    inc r9
    jmp .tamanho_string

.escreve: 
    mov rax, 1             ;syscall write
    mov rdi, 1             ;stdout: 1
    mov rsi, r8            
    mov rdx, r9
    syscall

    ret                    ;tamanho da string está em rax (numero de bytes escritos)