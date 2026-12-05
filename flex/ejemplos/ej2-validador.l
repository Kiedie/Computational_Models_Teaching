/* Ejercicio 2: validador de formatos
   Lee un dato por línea y dice si es un DNI, una matrícula,
   una fecha o una dirección IP. */
%option noyywrap yylineno
%{
#include <stdlib.h>

/* La letra del DNI es el resto de dividir el número entre 23 */
char letra_dni(const char *dni)
{
    return "TRWAGMYFPDXBNJZSQVHLCKE"[atoi(dni) % 23];
}
%}

DIGITO     [0-9]
DNI        {DIGITO}{8}[A-Z]
CONSONANTE [BCDFGHJKLMNPRSTVWXYZ]
MATRICULA  {DIGITO}{4}" "?{CONSONANTE}{3}
DIA        0[1-9]|[12]{DIGITO}|3[01]
MES        0[1-9]|1[0-2]
FECHA      {DIA}"/"{MES}"/"{DIGITO}{4}
OCTETO     25[0-5]|2[0-4]{DIGITO}|1{DIGITO}{2}|[1-9]?{DIGITO}
IP         {OCTETO}"."{OCTETO}"."{OCTETO}"."{OCTETO}

%%

^{DNI}$       {
              if (yytext[8] == letra_dni(yytext))
                  printf("línea %d: DNI correcto       %s\n", yylineno, yytext);
              else
                  printf("línea %d: DNI con letra mal  %s (debería ser %c)\n",
                         yylineno, yytext, letra_dni(yytext));
              }
^{MATRICULA}$ printf("línea %d: matrícula          %s\n", yylineno, yytext);
^{FECHA}$     printf("línea %d: fecha              %s\n", yylineno, yytext);
^{IP}$        printf("línea %d: dirección IP       %s\n", yylineno, yytext);
^.+$          printf("línea %d: NO VÁLIDO          %s\n", yylineno, yytext);
\n            /* el salto de línea se descarta */

%%

int main(int argc, char **argv)
{
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (yyin == NULL) {
            perror(argv[1]);
            return 1;
        }
    }
    yylex();
    return 0;
}
