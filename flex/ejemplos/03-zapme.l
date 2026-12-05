/* Borra todas las apariciones de "zap me" */
%option noyywrap
%%
"zap me"
%%
int main(void) { yylex(); return 0; }
