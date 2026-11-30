extern abre_arquivo
extern escreve_string
extern fecha_arquivo
extern grava_string_arquivo
extern le_byte_arquivo
extern le_string
extern tamanho_utf8
extern gera_string_hexadecimal
extern decodificador_utf8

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
    call decodificador_utf8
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