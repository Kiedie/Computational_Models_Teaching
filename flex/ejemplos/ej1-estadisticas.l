/* Ejercicio 1: estadísticas de un texto
   Cuenta palabras, enteros, reales, emails y URLs,
   y lista los emails y URLs que encuentra. */
%option noyywrap
%{
int palabras = 0, enteros = 0, reales = 0, emails = 0, urls = 0;
%}

LETRA     [a-zA-Z]
TILDE     \xC3[\x80-\xBF]
DIGITO    [0-9]
PALABRA   ({LETRA}|{TILDE})+
ENTERO    {DIGITO}+
REAL      {DIGITO}+"."{DIGITO}+
USUARIO   [a-zA-Z0-9._%+-]+
DOMINIO   [a-zA-Z0-9-]+("."[a-zA-Z0-9-]+)*"."{LETRA}{2,}
EMAIL     {USUARIO}"@"{DOMINIO}
URL       ("http://"|"https://"|"www.")[a-zA-Z0-9./_?=&%#~-]*[a-zA-Z0-9/]

%%

{EMAIL}     { emails++;  printf("  email: %s\n", yytext); }
{URL}       { urls++;    printf("  url:   %s\n", yytext); }
{REAL}      reales++;
{ENTERO}    enteros++;
{PALABRA}   palabras++;
.|\n        /* el resto (espacios, signos...) se ignora */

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

    printf("\nPalabras: %d\n", palabras);
    printf("Enteros:  %d\n", enteros);
    printf("Reales:   %d\n", reales);
    printf("Emails:   %d\n", emails);
    printf("URLs:     %d\n", urls);
    return 0;
}
