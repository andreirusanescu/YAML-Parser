# RUSANESCU Andrei-Marian 333CC

CC = gcc
CFLAGS = -Wall
LEX = flex
EXEC = tema

all: $(EXEC)

$(EXEC): lex.yy.c
	$(CC) $(CFLAGS) lex.yy.c -o $(EXEC) -lfl

lex.yy.c: tema.l
	$(LEX) tema.l

clean:
	rm -f lex.yy.c $(EXEC)

.PHONY: all clean
