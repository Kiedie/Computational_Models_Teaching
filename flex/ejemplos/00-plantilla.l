/* Descripción del programa */
%option noyywrap yylineno
%{
#include <stdio.h>
#include <stdlib.h>
/* variables globales, enum de tokens... */
%}
DIGITO   [0-9]
LETRA    [a-zA-Z]
%%
    /* 1. lo concreto: palabras clave, operadores largos */
    /* 2. lo general: identificadores, números... */
    /* 3. lo que se ignora: blancos, comentarios */
[ \t\n]+    /* ignorar */
    /* 4. lo que sobra: errores */
.           fprintf(stderr, "línea %d: '%s'\n", yylineno, yytext);
%%
int main(int argc, char **argv)
{
    if (argc > 1 && (yyin = fopen(argv[1], "r")) == NULL) {
        perror(argv[1]);
        return 1;
    }
    yylex();
    return 0;
}
