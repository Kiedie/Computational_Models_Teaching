/* yylex() devuelve un token cada vez que se la llama */
%option noyywrap
%{
enum { NUMERO = 1, PALABRA };
%}
%%
[0-9]+      return NUMERO;
[a-zA-Z]+   return PALABRA;
[ \t\n]+    /* ignora los blancos */
.           printf("raro: %s\n", yytext);
%%
int main(void)
{
    int token;
    while ((token = yylex()) != 0)
        printf("token %d -> \"%s\" (%d caracteres)\n",
               token, yytext, yyleng);
    return 0;
}
