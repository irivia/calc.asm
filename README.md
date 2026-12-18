# Description

### Simple integer calculator written in Linux x86_64 assembly

# Requirements

### [GNU Binutils](https://www.gnu.org/software/binutils)
### [NASM](https://www.nasm.us)

# How to build and run

### First clone the repo

```
git clone https://github.com/irivia/calc.asm
```

### Run the necessary commands

```
cd calc.asm
nasm -f elf64 -o calc.o calc.asm
ld -o calc calc.o
./calc
```

### Or use the Makefile if you have [make](https://www.gnu.org/software/make)

```
make && ./calc
```

# Reference

### [Introduction to Assembly](https://github.com/0xAX/asm)
