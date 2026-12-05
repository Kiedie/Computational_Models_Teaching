/* Demostración: coincidencia más larga y orden de las reglas */
%option noyywrap
%%
if          printf("[CLAVE:%s]", yytext);
[a-z]+      printf("[ID:%s]", yytext);
[0-9]+      printf("[NUM:%s]", yytext);
%%
int main(void) { yylex(); return 0; }
