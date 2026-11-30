extern le_byte_arquivo

global decodificador_utf8

section .text

decodificador_utf8:
    push rbx
    push r12
    push r13
    push r14

    mov rbx, [rsp+40]      ;primeiro byte
    mov r12, [rsp+48]      ;quantidade de bytes (1 a 4)
    mov r14, [rsp+56]      ;arquivo aberto (fd)
    mov r13, [rsp+64]      ;buffer onde guarda o byte lido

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

    push r13
    push r14
    call le_byte_arquivo
    add rsp, 16

    mov rax, 0              
    mov al, [r13]           ;pega o byte novo
    and al, 00111111b       ;remove o 10 da frente
    shl rbx, 6              ;empurra pra esquerda
    or rbx, rax             ;junta os bits novos

    dec r12
    jmp .loop_bytes

.fim:
    mov rax, rbx

    pop r14
    pop r13
    pop r12
    pop rbx

    ret