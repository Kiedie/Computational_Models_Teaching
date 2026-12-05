/* Cuenta las líneas y los caracteres de la entrada */
%option noyywrap
%{
int num_lineas = 0, num_caracteres = 0;
%}
%%
\n      ++num_lineas; ++num_caracteres;
.       ++num_caracteres;
%%
int main(void)
{
    yylex();
    printf("# de líneas = %d, # de caracteres = %d\n",
           num_lineas, num_caracteres);
    return 0;
}
