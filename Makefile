NASM = nasm
LD = ld

TARGET = decodificador

SOURCES = tarefa3-Grupo21.asm \
          le_string.asm \
          escreve_string.asm \
          abre_arquivo.asm \
          fecha_arquivo.asm \
          le_byte_arquivo.asm \
          grava_string_arquivo.asm \
          gera_string_hexadecimal.asm \
          tamanho_utf8.asm \
		  decodificador_utf8.asm

OBJECTS = $(SOURCES:.asm=.o)

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(LD) $(OBJECTS) -o $(TARGET)

%.o: %.asm
	$(NASM) -f elf64 $< -o $@

run: $(TARGET)
	./$(TARGET)

clean:
	rm -f $(OBJECTS) $(TARGET)

test: $(TARGET)
	printf 'teste1_ascii.txt\nteste1.txt\n' | ./$(TARGET)
	diff -u teste1.txt teste1_ascii_saida.txt
	printf 'teste2_multibyte.txt\nteste2.txt\n' | ./$(TARGET)
	diff -u teste2.txt teste2_multibyte_saida.txt
	printf 'teste3_misto.txt\nteste3.txt\n' | ./$(TARGET)
	diff -u teste3.txt teste3_misto_saida.txt
	@echo "Todos os testes passaram!"

.PHONY: all run clean test
