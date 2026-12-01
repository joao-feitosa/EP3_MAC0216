NASM = nasm
LD = ld

TARGET = decodificador

SOURCES = tarefa3-Grupo21.asm \
          funcoes/le_string.asm \
          funcoes/escreve_string.asm \
          funcoes/abre_arquivo.asm \
          funcoes/fecha_arquivo.asm \
          funcoes/le_byte_arquivo.asm \
          funcoes/grava_string_arquivo.asm \
          funcoes/gera_string_hexadecimal.asm \
          funcoes/tamanho_utf8.asm \
		  funcoes/decodificador_utf8.asm

OBJECTS = $(SOURCES:.asm=.o)

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(LD) $(OBJECTS) -o $(TARGET)

%.o: %.asm
	$(NASM) -f elf64 $< -o $@

run: $(TARGET)
	./$(TARGET)

clean:
	rm -f $(OBJECTS) $(TARGET) teste1.txt teste2.txt teste3.txt

test: $(TARGET)
	printf 'testes/teste1_ascii.txt\nteste1.txt\n' | ./$(TARGET)
	diff -u teste1.txt testes/teste1_ascii_saida.txt
	printf 'testes/teste2_multibyte.txt\nteste2.txt\n' | ./$(TARGET)
	diff -u teste2.txt testes/teste2_multibyte_saida.txt
	printf 'testes/teste3_misto.txt\nteste3.txt\n' | ./$(TARGET)
	diff -u teste3.txt testes/teste3_misto_saida.txt
	@echo "Todos os testes passaram!"

.PHONY: all run clean test
