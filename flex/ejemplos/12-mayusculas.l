/* Palabras clave sin distinguir mayúsculas y minúsculas */
%option noyywrap case-insensitive
%%
begin|end   printf("<%s>", yytext);
%%
int main(void) { yylex(); return 0; }
