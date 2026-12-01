global tamanho_utf8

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