global le_string

section .text

le_string:
    mov r8, [rsp+8]        ;endereco do buffer
    mov r9, [rsp+16]       ;tamanho maximo
    mov r10, 0             ;contador

    cmp r9, 0              ;se o tamanho maximo for zero, encerra a funcao
    jle .fim

    cmp r9, 1              ;se o tamanho maximo for 1, fecha a string
    je .fechar_string

.le_string_loop:
    mov rax, r9
    dec rax
    cmp r10, rax
    jae .fechar_string     ;se o contador foi maior ou igual ao tamanho maximo, termina

    mov rax, 0             ;syscall: read    
    mov rdi, 0             ;stdin: 0          
    mov rsi, r8            
    add rsi, r10           ;endereco do proximo byte
    mov rdx, 1             ;numero de bytes a ser lido (um por vez)
    syscall

    cmp rax, 0             ;se nao ler nenhum byte, termina
    jle .fechar_string

    mov al, [r8+r10]       ;passa o byte lido para al
    cmp al, 10             ;se o caractere for enter (10), termina
    je .fechar_string

    inc r10                
    jmp .le_string_loop    

.fechar_string:
    mov byte [r8+r10], 0   ;coloca NUL no final da string

.fim:
    mov rax, r10           ;retorna o contador (numero de caracteres na string)
    ret