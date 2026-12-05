/* Numera las líneas de un fichero (como la orden nl) */
%option noyywrap yylineno
%%
^.*     printf("%4d  %s", yylineno, yytext);
\n      ECHO;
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
