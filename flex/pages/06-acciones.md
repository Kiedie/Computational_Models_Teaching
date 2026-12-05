# Acciones

La acción es **cualquier código C**. Se ejecuta cada vez que su regla gana.

<div class="grid grid-cols-2 gap-8 mt-2">

<div>

### Una línea o un bloque

```lex
[0-9]+     total += atoi(yytext);

[a-z]+     {
           palabras++;
           if (yyleng > maxima)
               maxima = yyleng;
           }
```

Si la acción tiene varias sentencias, ponlas entre `{ }`. La llave `{` debe abrirse **en la línea del patrón**.

</div>

<div>

### La acción `|`

Una acción que es solo `|` significa "**lo mismo que la regla siguiente**":

```lex
"+"     |
"-"     |
"*"     |
"/"     printf("operador %s\n", yytext);
```

Es equivalente a escribir `"+"|"-"|"*"|"/"` en una sola regla, pero se lee mejor cuando los patrones son largos.

</div>

</div>

<div class="callout mt-4 text-sm">

En las acciones puedes usar `yytext`, `yyleng`, las variables globales de `%{ %}` y las funciones que definas en la tercera sección. También puedes llamar a cualquier función de la biblioteca de C (`atoi`, `strcmp`, `strdup`...), incluyendo su `#include` en `%{ %}`.

</div>

---

# `return`: un token cada vez

Hasta ahora `yylex()` procesaba **toda** la entrada de una vez. Si una acción hace `return`, `yylex()` **devuelve ese valor** y se para. Si la vuelves a llamar, **sigue donde se quedó**.

<div class="grid grid-cols-2 gap-6">

<div>

```lex {all|3-5|7-10|15-17|all}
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
```

</div>

<div>

- Cada tipo de token tiene un **código numérico** (aquí, con un `enum`).
- Las reglas sin `return` (blancos, errores) **no paran** el análisis: `yylex()` sigue buscando.
- Al llegar al final de la entrada, `yylex()` devuelve **0**. Por eso los códigos empiezan en 1.
- Después de cada llamada, `yytext` y `yyleng` siguen teniendo el **último** token.

```console
$ echo "hola 123 mundo! 7" | ./07-return
token 2 -> "hola" (4 caracteres)
token 1 -> "123" (3 caracteres)
token 2 -> "mundo" (5 caracteres)
raro: !
token 1 -> "7" (1 caracteres)
```

</div>

</div>

---

# ¿Por qué devolver tokens?

Es la forma en la que trabaja un **compilador**: el analizador sintáctico (el *parser*) pide los tokens **de uno en uno** al léxico.

<div class="flex justify-center items-center gap-6 mt-8">

<div class="seccion" style="--c:#64748b">
<div class="seccion-t">programa fuente</div>

`x := 3 + y`
</div>

<div class="text-2xl">⟶</div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">analizador léxico</div>

`yylex()` (flex)
</div>

<div class="flex flex-col items-center text-sm">
<span>⟵ "dame un token"</span>
<span>ID, ASIG, NUM... ⟶</span>
</div>

<div class="seccion" style="--c:#2563eb">
<div class="seccion-t">analizador sintáctico</div>

(bison/yacc, nivel 3)
</div>

</div>

<div class="grid grid-cols-2 gap-6 mt-10">

<div class="clave">

**Sin `return`:** `yylex()` se llama una vez y hace todo el trabajo en las acciones (contar, transformar el texto...). Es lo típico en **filtros y estadísticas**.

</div>

<div class="clave">

**Con `return`:** `yylex()` se llama en un bucle y cada llamada da un token. Es lo típico en un **analizador léxico** de un lenguaje.

</div>

</div>
