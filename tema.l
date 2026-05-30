/* RUSANESCU Andrei-Marian 333CC */

%option stack
/* %option debug */
%{
    int indent = 0;
    int indent_prev = 0;

    void print_indent() {
        for (int i = 0; i < indent; ++i)
            printf(". ");
    }

%}

DIGIT [0-9]
SIGN [+-]?
NATURAL {DIGIT}+
INTEGER {SIGN}{NATURAL}
REAL {SIGN}{NATURAL}\.{NATURAL}?
NUMBER ({REAL}|{INTEGER}|{NATURAL})
KEY [a-zA-Z0-9_\-]+
CHAR [a-zA-Z0-9_\.\-%)(*]
STRING {CHAR}+([ ]{CHAR}+)*

%x DICT VALUE LIST STRING_QUOTE
%%

    /* Comentarii */
<*>"#".*\n {}

    /* Inceput de document */
<INITIAL,DICT,VALUE,LIST>"---".* { 
    indent_prev = indent = 0;
    printf("document:\n"); 
    ++indent;
    print_indent();
    /* Urmeaza dictionar */
    printf("map value:\n");
    yy_push_state(DICT);
    ++indent;
}

    /* cheie din dictionar */
<DICT>{KEY}":" {
    print_indent();
    printf("key: [%.*s]\n", yyleng - 1, yytext);
    // pastrez ':' ca sa stiu ca sunt in value
    yyless(yyleng - 1);
    yy_push_state(VALUE);
}

    /* 4 sau mai multe spatii */
<DICT>[ ]{4,} {
    if (yyleng < indent_prev) {
        while (yyleng < indent_prev) {
            yy_pop_state();
            --indent;
            indent_prev -= 4;
        }
        yyless(0);
    }
    indent_prev = yyleng;
}

<DICT>[ ]+"-"[ ]{1} {
    if (yyleng - 2 < indent_prev) {
        while (yyleng - 2 < indent_prev) {
            yy_pop_state();
            --indent;
            indent_prev -= 4;
        }
        yyless(0);
    }
    indent_prev = yyleng - 2;
}

<DICT,LIST>","[ ]* {}

<VALUE>":"\n {}

<VALUE>":"[ ]+ {}

    /* Lista imbricata */
<VALUE>^[ ]+"-" {
    // nu vreau sa am starea VALUE in stiva cand ma intorc
    yy_pop_state();

    // daca e pe linia urmatoare cu cel putin mai multe spatii ca inainte e lista
    if (yyleng - 1 >= indent_prev) {
        print_indent();
        printf("list value:\n");
        yy_push_state(LIST);
        ++indent;
        yyless(0);
    }
    indent_prev = yyleng - 1;
}

    /* STRING complex */
<VALUE>"'" {
    yy_push_state(STRING_QUOTE);
}

<STRING_QUOTE>[^']* {
    print_indent();
    printf("string value: [%s]\n", yytext);
    yy_pop_state();
}

<VALUE>"'"[ ]*\n {
    yy_pop_state();
}

    /* tinline2 - multe imrbicate */
<VALUE>"'"[ ]*("}"|"]") {
    // ies din Value dar si din LIST/DICT
    yy_pop_state();
    yy_pop_state();
    --indent;
}

<VALUE>"'"[ ]*("}"|"]")\n {
    /* ies din starea value dar si din LIST sau DICT */
    yy_pop_state();
    yy_pop_state();
    --indent;
}

    /* Am avut string, sunt intr-un dictionar imbricat*/
<VALUE>"',"[ ]* {
    yy_pop_state();
}

<VALUE>","[ ]* {
    yy_pop_state();
}

<VALUE>{NUMBER} {
    print_indent();
    printf("numeric value: [%s]\n", yytext);
    yy_pop_state();
}

<VALUE>{STRING} {
    print_indent();
    printf("string value: [%s]\n", yytext);
    yy_pop_state();
}

<VALUE>^[ ]+[^-] {
    yy_pop_state();

    if (yyleng - 1 >= indent_prev) {
        print_indent();
        printf("map value:\n");
        yy_push_state(DICT);
        ++indent;
        yyless(yyleng - 1);
    }
    indent_prev = yyleng - 1;
}

<LIST>[ ]+[^-#\[\]\{\}] {
    indent--;
    indent_prev = yyleng - 1;
    yy_pop_state();
    yyless(0);
}

    /* Dictionar imbricat */
<VALUE,DICT,LIST>"{"[ ]* {
    print_indent();
    printf("map value:\n");
    if (YY_START == VALUE)
        yy_pop_state();
    yy_push_state(DICT);
    ++indent;
}

    /* Lista imbricata */
<VALUE,DICT,LIST>"["[ ]* {
    print_indent();
    printf("list value:\n");
    if (YY_START == VALUE)
        yy_pop_state();
    yy_push_state(LIST);
    ++indent;
}

    /* Ies din starea de lista imbricata */
<LIST,DICT>[ ]*("]"|"}") {
    yy_pop_state();
    --indent;
}

<LIST>[ ]+"-"[ ]{1}[^ ]*":" {
    print_indent();
    printf("map value:\n");
    yy_push_state(DICT);
    ++indent;
    yyless(0);
}

<LIST>[ ]+"-"[ ] {
    int spaces = yyleng - 2;
    if (spaces >= indent_prev) {
        yy_push_state(VALUE);
    } else {
        while (spaces < indent_prev) {
            yy_pop_state();
            --indent;
            indent_prev -= 4;
        }
        yyless(0);
    }
    indent_prev = spaces;
}

    /* 3 spatii ca asa e in testul 1*/
<LIST>[ ]+"-"[ ]{3} {
    int spaces = yyleng - 4;
    if (spaces >= indent_prev) {
        print_indent();
        printf("map value:\n");
        yy_push_state(DICT);
        ++indent;
    } else {
        while (spaces < indent_prev) {
            yy_pop_state();
            --indent;
            indent_prev -= 4;
        }
        yyless(0);
    }
    indent_prev = spaces;
}

    /* Orice in cadrul unei liste pe un rand */
<LIST>[^\n#\{\}\[\] ] {
    yyless(0);
    yy_push_state(VALUE);
}

<LIST>[ ]+"-"\n {
    int spaces = yyleng - 2;
    if (spaces >= indent_prev) {
        print_indent();
        printf("list value:\n");
        yy_push_state(LIST);
        ++indent;
    } else {
        while (spaces < indent_prev) {
            yy_pop_state();
            --indent;
            indent_prev -= 4;
        }
        yyless(0);
    }
    indent_prev = spaces;
}

<*>([ ]+|\n) { }

%%

char **ListFisiere;
unsigned int FisierCurent = 0;
unsigned int NumarFisiere;

int yywrap() {
    FILE *f = NULL;
    fclose(yyin);
    ++FisierCurent;
    if (FisierCurent >= NumarFisiere) return 1;

    f = fopen(ListFisiere[FisierCurent], "r");
    if (!f) {
        fprintf(stderr, "eroare la fisier!\n");
        exit(-1);
    }
    yyin = f;
    return f ? 0 : 1;
}

int main(int argc, char** argv) {
    FILE *f;
    ListFisiere = argv + 1;
    NumarFisiere = argc - 1;
    if (argc > 1) {
        FisierCurent = 0;
        f = fopen(ListFisiere[FisierCurent], "r");
        if (!f) {
            fprintf(stderr, "eroare la fisier!\n");
            exit(-1);
        }
        yyin = f;
        yylex();
    }
    return 0;
}
