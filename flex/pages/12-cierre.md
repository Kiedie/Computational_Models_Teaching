---
class: code-xs
---

# Chuleta: plantilla para cualquier programa

<div class="grid grid-cols-[1.25fr_1fr] gap-6">

<div>

```lex
/* Descripción del programa */
%option noyywrap yylineno
%{
#include <stdio.h>
#include <stdlib.h>
/* variables globales, enum de tokens... */
%}
DIGITO   [0-9]
LETRA    [a-zA-Z]
%%
    /* 1. lo concreto: palabras clave, operadores largos */
    /* 2. lo general: identificadores, números... */
    /* 3. lo que se ignora: blancos, comentarios */
[ \t\n]+    /* ignorar */
    /* 4. lo que sobra: errores */
.           fprintf(stderr, "línea %d: '%s'\n", yylineno, yytext);
%%
int main(int argc, char **argv)
{
    if (argc > 1 && (yyin = fopen(argv[1], "r")) == NULL) {
        perror(argv[1]);
        return 1;
    }
    yylex();
    return 0;
}
```

<div class="mini gris mt-1">En <code>ejemplos/00-plantilla.l</code>. Los comentarios entre reglas, sangrados.</div>

</div>

<div class="text-sm">

**Compilar y ejecutar**

```bash
flex programa.l
gcc lex.yy.c -o programa
./programa entrada.txt
```

**Cómo elige flex la regla**

1. La que reconoce **más caracteres**.
2. Si empatan, la **primera** del fichero.
3. Si no encaja ninguna, **se copia** a la salida.

**¿Un token cada vez o todo de golpe?**

- **Filtros y estadísticas:** sin `return`; se llama a `yylex()` una vez.
- **Analizador léxico:** cada regla hace `return CÓDIGO;` y `main` llama a `yylex()` en un bucle hasta que devuelve 0.

</div>

</div>

---

# Errores frecuentes y cómo reconocerlos

<div class="tabla-compacta">

| Síntoma | Causa | Solución |
|---|---|---|
| `undefined reference to 'yywrap'` | falta la función `yywrap` | `%option noyywrap` |
| `warning, rule cannot be matched` | una regla anterior reconoce lo mismo | sube la regla concreta (palabras clave antes que `{ID}`) |
| `error: 'xxx' undeclared` en una regla | hay un espacio sin comillas en el patrón | `"zap me"` o `zap\ me` |
| sale texto que no esperabas | la **regla por defecto** copia lo que no reconoces | añade `.\|\n` (o `[ \t\n]+`) con acción vacía |
| una cadena se traga varias líneas | `[^"]*` también reconoce `\n` | `[^"\n]*` |
| `3x14` cuenta como real | `.` sin comillas es "cualquier carácter" | `"."` o `\.` |
| `yylineno` vale siempre 1 | ninguna de tus reglas reconoce el `\n` | añade una regla para `\n` |
| palabras con tilde partidas | flex lee bytes y `á` son 2 en UTF-8 | `\xC3[\x80-\xBF]` como letra |
| `ending` sale como `<end>ing` | no hay regla para palabras completas | añade `[a-z]+` detrás de las palabras clave |
| `yytext` cambia "solo" | `yytext` se sobrescribe con cada token | cópialo con `strdup(yytext)` |

</div>

---
layout: center
class: text-center
---

# ¿Y ahora?

<div class="grid grid-cols-2 gap-10 mt-8 text-left">

<div class="clave">

### Ya sabes (niveles 1 y 2)

Escribir, compilar y depurar analizadores léxicos completos: filtros de texto, estadísticas, validadores y el escáner de un lenguaje de programación.

</div>

<div class="callout">

### Nivel 3 (difícil)

- **Condiciones de arranque** (`%x`, `BEGIN`): comentarios de varias líneas, cadenas con escapes.
- `yyless`, `yymore`, `input`, `unput`.
- Reglas `<<EOF>>`.
- Conectar flex con **bison** para construir un parser.

</div>

</div>

<div class="mt-10 text-sm gris">

Referencia: Vern Paxson, *Flex, versión 2.5. Un generador de analizadores léxicos rápidos* (manual en español, `flex-es-2.5.pdf`).

</div>
