calc: calc.o
	ld -o calc calc.o

calc.o: calc.asm
	nasm -g -f elf64 -o calc.o calc.asm

