/* Practica: ¿qué tokens salen con "3.14 7. x.y"? */
%option noyywrap
%%
[0-9]+"."[0-9]+     printf("REAL ");
[0-9]+              printf("NUM ");
"."                 printf("PUNTO ");
[a-z]+              printf("ID ");
[ ]                 /* ignora espacios */
%%
int main(void) { yylex(); return 0; }
