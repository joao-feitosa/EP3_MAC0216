global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    push msg_entrada
    call escreve_string
    add rsp, 8

    push 256
    push nome_entrada
    call le_string
    add rsp, 16

    push msg_saida
    call escreve_string
    add rsp, 8

    push 256
    push nome_saida
    call le_string
    add rsp, 16

    ;abre entrada (0 = leitura) e saida (577 = escrita/criacao/truncamento)
    push 0
    push nome_entrada
    call abre_arquivo
    add rsp, 16
    mov [descr_entrada], rax

    push 577
    push nome_saida
    call abre_arquivo
    add rsp, 16
    mov [descr_saida], rax

.loop_leitura:
    push byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    cmp rax, 0
    jle .fim_leitura

    mov rax, 0
    mov al, [byte_arq]
    push rax
    call tamanho_utf8
    add rsp, 8

    mov rbx, 0
    mov bl, [byte_arq]
    push byte_arq
    push qword [descr_entrada]
    push rax
    push rbx
    call decodifica_utf8
    add rsp, 32
    mov [code_point], rax

    push buffer_hex
    push qword [code_point]
    call gera_string_hexadecimal
    add rsp, 16

    push buffer_hex
    push qword [descr_saida]
    call grava_string_arquivo
    add rsp, 16

    jmp .loop_leitura

.fim_leitura:
    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8

    push qword [descr_saida]
    call fecha_arquivo
    add rsp, 8

fim_programa:
    mov rax, 60
    mov rdi, 0
    syscall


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


abre_arquivo:
    mov r8, [rsp+8]        ;endereco do nome do arquivo
    mov r9, [rsp+16]       ;modo de abertura

    mov rax, 2             ;syscall open
    mov rdi, r8
    mov rsi, r9            ;modo de abertura
    mov rdx, 438           ;permissoes
    syscall

    ret                    ;retorna o descritor do arquivo em rax


fecha_arquivo:
    mov r8, [rsp+8]   ;descritor de arquivo

    mov rax, 3        ;syscall close
    mov rdi, r8
    syscall

    ret               ;retorna 0 em rax de for bem sucedido, um numero de erro caso contrario


le_byte_arquivo:
    mov r8, [rsp+8]        ;descritor do arquivo
    mov r9, [rsp+16]       ;endereco para guardar o byte

    mov rax, 0             ;syscall: read    
    mov rdi, r8                     
    mov rsi, r9
    mov rdx, 1             ;numero de bytes a ser lido (um)
    syscall

    ret                    ;retorna em rax o numero de bytes lido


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
    inc r10                ;inclui o LF na contagem
    mov rax, 1             ;syscall write
    mov rdi, r8            
    mov rsi, r9            
    mov rdx, r10
    syscall

    ret                    ;tamanho da string está em rax (numero de bytes escritos)


tamanho_utf8:
    mov r8, [rsp+8]

    mov al, r8b            ;verifica se comeca com 0
    and al, 10000000b
    cmp al, 0
    je .um_byte

    mov al, r8b            ;verifica se comeca com 110
    and al, 11100000b
    cmp al, 11000000b
    je .dois_bytes

    mov al, r8b            ;verifica se comeca com 1110
    and al, 11110000b
    cmp al, 11100000b
    je .tres_bytes

    mov al, r8b            ;verifica se comeca com 11110
    and al, 11111000b
    cmp al, 11110000b
    je .quatro_bytes

.um_byte:
    mov rax, 1
    ret

.dois_bytes:
    mov rax, 2
    ret

.tres_bytes:
    mov rax, 3
    ret

.quatro_bytes:
    mov rax, 4
    ret


decodifica_utf8:
    push rbx
    push r12
    push r13
    push r14

    mov rbx, [rsp+40]      ;primeiro byte
    mov r12, [rsp+48]      ;quantidade de bytes (1 a 4)
    mov r13, [rsp+56]      ;arquivo aberto (fd)
    mov r14, [rsp+64]      ;buffer onde guarda o byte lido

    cmp r12, 1
    je .um_byte

    cmp r12, 2
    je .dois_bytes

    cmp r12, 3
    je .tres_bytes

    cmp r12, 4
    je .quatro_bytes

.um_byte:
    and rbx, 01111111b    ;tira o 0 da frente
    jmp .fim

.dois_bytes:
    and rbx, 00011111b    ;tira o 110 da frente
    jmp .ler_continuacao

.tres_bytes:
    and rbx, 00001111b    ;tira o 1110 da frente
    jmp .ler_continuacao

.quatro_bytes:
    and rbx, 00000111b    ;tira o 11110 da frente

.ler_continuacao:
    dec r12

.loop_bytes:
    cmp r12, 0
    je .fim

    push r14              ;buffer do byte
    push r13              ;arquivo
    call le_byte_arquivo
    add rsp, 16

    mov rax, 0            ;zera rax antes de pegar o byte
    mov al, [r14]         ;pega o byte novo
    and al, 00111111b     ;remove o 10 da frente
    shl rbx, 6            ;empurra pra esquerda
    or rbx, rax           ;junta os bits novos

    dec r12
    jmp .loop_bytes

.fim:
    mov rax, rbx

    pop r14
    pop r13
    pop r12
    pop rbx

    ret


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