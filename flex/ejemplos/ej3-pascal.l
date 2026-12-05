/* Ejercicio 3: analizador léxico completo para un mini-Pascal */
%option noyywrap yylineno case-insensitive
%{
#include <stdlib.h>

enum token {
    FIN = 0,          /* yylex() devuelve 0 al llegar al final */
    CLAVE, ID, ENTERO, REAL, CADENA,
    ASIGNACION, OPERADOR, RELACION, PUNTUACION
};

const char *nombre[] = {
    "FIN", "CLAVE", "ID", "ENTERO", "REAL", "CADENA",
    "ASIGNACION", "OPERADOR", "RELACION", "PUNTUACION"
};

int errores = 0;
%}

DIGITO   [0-9]
LETRA    [a-z_]
ID       {LETRA}({LETRA}|{DIGITO})*
ENTERO   {DIGITO}+
REAL     {DIGITO}+"."{DIGITO}+([eE][+-]?{DIGITO}+)?
CLAVE    program|var|integer|real|begin|end|if|then|else|while|do|div|mod|and|or|not

%%

{CLAVE}             return CLAVE;
{ID}                return ID;
{REAL}              return REAL;
{ENTERO}            return ENTERO;
'[^'\n]*'           return CADENA;
":="                return ASIGNACION;
"+"|"-"|"*"|"/"     return OPERADOR;
"="|"<>"|"<"|"<="|">"|">="   return RELACION;
[;:,.()]            return PUNTUACION;
"{"[^}\n]*"}"       /* comentario: se ignora */
[ \t\n]+            /* blancos: se ignoran */
.                   {
                    errores++;
                    fprintf(stderr, "Línea %d: carácter no válido '%s'\n",
                            yylineno, yytext);
                    }

%%

int main(int argc, char **argv)
{
    int t, cuenta[PUNTUACION + 1] = {0};

    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (yyin == NULL) {
            perror(argv[1]);
            return 1;
        }
    }

    while ((t = yylex()) != FIN) {
        cuenta[t]++;
        printf("%3d  %-11s %s\n", yylineno, nombre[t], yytext);
    }

    printf("\n--- Resumen ---\n");
    for (t = CLAVE; t <= PUNTUACION; t++)
        printf("%-11s %d\n", nombre[t], cuenta[t]);
    printf("Errores     %d\n", errores);
    return 0;
}
