/* Muestra cada palabra con su longitud */
%option noyywrap
%%
[a-zA-Z]+   printf("[%s|%d]", yytext, yyleng);
%%
int main(void) { yylex(); return 0; }
