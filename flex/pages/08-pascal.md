---
layout: section
---

# Ejemplo del guion: un escáner para un lenguaje tipo Pascal

Juntamos todo lo del nivel 2

---
class: code-sm
---

# El escáner de Pascal: el código

<div class="grid grid-cols-[1.15fr_1fr] gap-6">

<div>

```lex {all|7-8|10-15|16-19|20|21|22|23|all}
/* escáner para un lenguaje de juguete al estilo de Pascal */
%option noyywrap
%{
/* se necesita esto para la llamada a atof() más abajo */
#include <stdlib.h>
%}
DIGITO   [0-9]
ID       [a-z][a-z0-9]*
%%
{DIGITO}+    {
             printf("Un entero: %s (%d)\n", yytext, atoi(yytext));
             }
{DIGITO}+"."{DIGITO}*   {
             printf("Un real: %s (%g)\n", yytext, atof(yytext));
             }
if|then|begin|end|procedure|function   {
             printf("Una palabra clave: %s\n", yytext);
             }
{ID}         printf("Un identificador: %s\n", yytext);
"+"|"-"|"*"|"/"   printf("Un operador: %s\n", yytext);
"{"[^}\n]*"}"     /* se come una línea de comentarios */
[ \t\n]+          /* se come los espacios en blanco */
.            printf("Caracter no reconocido: %s\n", yytext);
```

</div>

<div class="text-sm">

<div class="paso mb-2"><span class="paso-n">1</span><div>

**Definiciones:** `DIGITO` y `ID` (una letra y luego letras o dígitos).
</div></div>

<div class="paso mb-2"><span class="paso-n">2</span><div>

**Enteros y reales.** Con `3.14` gana el real (más largo). `atoi`/`atof` convierten `yytext` en número.
</div></div>

<div class="paso mb-2"><span class="paso-n">3</span><div>

**Palabras clave antes que `{ID}`:** con `if`, empatan y gana la primera. Con `ifx`, `{ID}` es más largo.
</div></div>

<div class="paso mb-2"><span class="paso-n">4</span><div>

**Operadores** entre comillas, porque `+`, `*`... son operadores de las expresiones regulares.
</div></div>

<div class="paso mb-2"><span class="paso-n">5</span><div>

**Comentario** `{ ... }` de Pascal: una `{`, cualquier cosa menos `}` o `\n`, y una `}`. Acción vacía: se descarta.
</div></div>

<div class="paso mb-2"><span class="paso-n">6</span><div>

**Blancos** descartados. Sin esta regla, la regla por defecto los copiaría a la salida.
</div></div>

<div class="paso"><span class="paso-n">7</span><div>

**`.` al final:** atrapa todo lo demás. Como reconoce solo 1 carácter, **solo gana si ninguna otra regla encaja**.
</div></div>

</div>

</div>

---
class: code-sm
---

# El escáner de Pascal: el `main` y una ejecución

<div class="grid grid-cols-2 gap-6">

<div>

```c
int main(int argc, char **argv)
{
    ++argv, --argc;  /* se salta el nombre del programa */
    if (argc > 0)
        yyin = fopen(argv[0], "r");
    else
        yyin = stdin;

    yylex();
    return 0;
}
```

Lee del fichero que se pasa como argumento o, si no hay ninguno, de la entrada estándar. Se llama a `yylex()` **una sola vez**: las acciones no hacen `return`, así que procesa toda la entrada.

</div>

<div>

```console
$ cat 05-prueba.pas
begin x1 := 3.14 + 42 { comentario }
end
$ ./05-pascal 05-prueba.pas
Una palabra clave: begin
Un identificador: x1
Caracter no reconocido: :
Caracter no reconocido: =
Un real: 3.14 (3.14)
Un operador: +
Un entero: 42 (42)
Una palabra clave: end
```

<Tokens size="sm" :t="[['begin','CLAVE'],[' ',''],['x1','ID'],[' ',''],[':','ERROR'],['=','ERROR'],[' ',''],['3.14','REAL'],[' ',''],['+','OPERADOR'],[' ',''],['42','ENTERO'],[' ',''],['{ comentario }',''],['\n',''],['end','CLAVE']]" />

</div>

</div>

---

# ¿Qué le falta a este escáner?

Funciona, pero tiene limitaciones que conviene detectar:

<div class="grid grid-cols-2 gap-6 mt-4">

<div class="flex flex-col gap-3">

<div class="aviso text-sm">

**No reconoce la asignación `:=`**, ni los operadores relacionales (`<`, `<=`, `<>`...), ni `;`, `(`, `)`.
</div>

<div class="aviso text-sm">

**Distingue mayúsculas:** `BEGIN` no es palabra clave y `Media` no es un identificador (`[a-z]` no incluye mayúsculas).
</div>

<div class="aviso text-sm">

**`3.` es un real** (`{DIGITO}*` permite que no haya decimales) y no admite exponentes como `1.5e3`.
</div>

</div>

<div class="flex flex-col gap-3">

<div class="aviso text-sm">

**Los errores no dicen en qué línea** están.
</div>

<div class="aviso text-sm">

**No devuelve tokens:** imprime mensajes. Un parser no podría usarlo.
</div>

<div class="aviso text-sm">

**No reconoce cadenas** como `'hola'`.
</div>

</div>

</div>

<div class="clave mt-6">

Lo arreglaremos todo en el **ejercicio 3**. Antes, dos ejercicios más pequeños para practicar los patrones.

</div>
