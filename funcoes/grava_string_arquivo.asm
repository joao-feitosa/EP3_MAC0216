global grava_string_arquivo

section .text

grava_string_arquivo:
    mov r8, [rsp+8]        ;descritor do arquivo
    mov r9, [rsp+16]       ;endereco da string
    mov r10, 0             ;numero de bytes da string

.tamanho_string:           ;repete o loop até achar o LF (10)
    cmp byte [r9+r10], 10
    je .escreve
    inc r10   
    jmp .tamanho_string

.escreve: 
    inc r10
    
    mov rax, 1             ;syscall write
    mov rdi, r8            
    mov rsi, r9            
    mov rdx, r10
    syscall

    ret                    ;tamanho da string está em rax (numero de bytes escritos)