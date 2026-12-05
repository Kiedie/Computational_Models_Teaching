/* MAL a propósito: "if" va detrás de [a-z]+ */
%option noyywrap
%%
[a-z]+      printf("[ID:%s]", yytext);
if          printf("[CLAVE:%s]", yytext);
%%
int main(void) { yylex(); return 0; }
