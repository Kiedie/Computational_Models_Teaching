/* Comprime espacios y tabuladores; quita los del final de línea */
%option noyywrap
%%
[ \t]+      putchar(' ');
[ \t]+$     /* ignora este token */
%%
int main(void) { yylex(); return 0; }
