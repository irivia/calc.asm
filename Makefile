main: main.o
	ld -o main main.o

main.o: main.asm
	nasm -g -f elf64 -o main.o main.asm

