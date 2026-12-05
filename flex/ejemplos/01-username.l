/* Sustituye cada "username" por el nombre del usuario */
%option noyywrap
%{
#include <unistd.h>   /* getlogin() */
%}
%%
username    printf("%s", getlogin());
%%
int main(void)
{
    yylex();
    return 0;
}
