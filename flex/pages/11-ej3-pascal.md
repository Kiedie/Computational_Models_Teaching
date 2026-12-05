---
layout: section
---

<span class="nivel nivel-ej">EJERCICIO RESUELTO 3</span>

# Analizador léxico de un mini-Pascal

El escáner del guion, completado

---

# Ejercicio 3: enunciado

<div class="enunciado">

Amplía el escáner de Pascal del guion para que sea un **analizador léxico completo**:

1. `yylex()` debe **devolver un código** por cada token, y `main` los pedirá en un bucle mostrando la línea, el tipo y el texto de cada uno.
2. Debe reconocer **palabras clave, identificadores, enteros, reales (con exponente opcional), cadenas** entre comillas simples, la **asignación** `:=`, **operadores** aritméticos y **relacionales**, y **puntuación**.
3. **No debe distinguir mayúsculas** de minúsculas (como Pascal).
4. Los comentarios `{ ... }` y los blancos se ignoran.
5. Los caracteres no válidos dan un **error con el número de línea**, sin detener el análisis.
6. Al final, un **resumen** con cuántos tokens hay de cada tipo y cuántos errores.

</div>

---

# Ejercicio 3: diseño de los tokens

<div class="tabla-compacta">

| Token | Patrón | Ejemplos |
|---|---|---|
| `CLAVE` | `program\|var\|integer\|real\|begin\|end\|if\|then\|else\|while\|do\|div\|mod\|and\|or\|not` | `begin`, `IF`, `While` |
| `ID` | `{LETRA}({LETRA}\|{DIGITO})*` con `LETRA` = `[a-z_]` | `x`, `media`, `total_2` |
| `ENTERO` | `{DIGITO}+` | `0`, `42` |
| `REAL` | `{DIGITO}+"."{DIGITO}+([eE][+-]?{DIGITO}+)?` | `2.0`, `1.5e1`, `3.0E-2` |
| `CADENA` | `'[^'\n]*'` | `'hola'`, `''` |
| `ASIGNACION` | `":="` | `:=` |
| `OPERADOR` | `"+"\|"-"\|"*"\|"/"` | `+`, `/` |
| `RELACION` | `"="\|"<>"\|"<"\|"<="\|">"\|">="` | `<=`, `<>` |
| `PUNTUACION` | `[;:,.()]` | `;`, `:`, `.` |

</div>

<div class="grid grid-cols-3 gap-4 mt-4 text-sm">

<div class="clave">

**`CLAVE` antes que `ID`**, para que gane el empate (`begin` encaja con las dos).

</div>

<div class="clave">

**`:=` frente a `:`** y **`<=` frente a `<`**: la coincidencia más larga elige el operador de 2 caracteres. El orden no importa.

</div>

<div class="clave">

**`CADENA`** con `[^'\n]*`: cualquier cosa menos la comilla de cierre **y el salto de línea**, para no tragarse varias líneas.

</div>

</div>

---
class: code-xs
---

# Ejercicio 3: definiciones

<div class="grid grid-cols-[1.3fr_1fr] gap-6">

<div>

```lex
/* Ejercicio 3: analizador léxico completo para un mini-Pascal */
%option noyywrap yylineno case-insensitive
%{
#include <stdlib.h>

enum token {
    FIN = 0,          /* yylex() devuelve 0 al llegar al final */
    CLAVE, ID, ENTERO, REAL, CADENA,
    ASIGNACION, OPERADOR, RELACION, PUNTUACION
};

const char *nombre[] = {
    "FIN", "CLAVE", "ID", "ENTERO", "REAL", "CADENA",
    "ASIGNACION", "OPERADOR", "RELACION", "PUNTUACION"
};

int errores = 0;
%}
```

</div>

<div class="text-sm">

<div class="paso mb-3"><span class="paso-n">1</span><div>

**Tres opciones a la vez:** sin `yywrap`, con número de línea y sin distinguir mayúsculas. Con `case-insensitive`, `[a-z_]` reconoce también `A-Z` y `begin` reconoce `BEGIN`.
</div></div>

<div class="paso mb-3"><span class="paso-n">2</span><div>

**El `enum`** da un código a cada tipo de token. `FIN` vale 0 porque es lo que devuelve `yylex()` al terminar la entrada.
</div></div>

<div class="paso"><span class="paso-n">3</span><div>

**El array `nombre`** traduce cada código a texto para imprimirlo: `nombre[ID]` es `"ID"`. Tiene que estar en el **mismo orden** que el `enum`.
</div></div>

</div>

</div>

<div class="grid grid-cols-[2fr_1fr] gap-6 mt-2 items-center">

```lex
DIGITO   [0-9]
LETRA    [a-z_]
ID       {LETRA}({LETRA}|{DIGITO})*
ENTERO   {DIGITO}+
REAL     {DIGITO}+"."{DIGITO}+([eE][+-]?{DIGITO}+)?
CLAVE    program|var|integer|real|begin|end|if|then|else|while|do|div|mod|and|or|not
```

<div class="paso text-sm"><span class="paso-n">4</span><div>

**`REAL`** ahora exige dígitos después del punto y admite un exponente opcional: `([eE][+-]?{DIGITO}+)?`.
</div></div>

</div>

---
class: code-sm
---

# Ejercicio 3: reglas

<div class="grid grid-cols-[1.3fr_1fr] gap-6">

<div>

```lex
%%

{CLAVE}             return CLAVE;
{ID}                return ID;
{REAL}              return REAL;
{ENTERO}            return ENTERO;
'[^'\n]*'           return CADENA;
":="                return ASIGNACION;
"+"|"-"|"*"|"/"     return OPERADOR;
"="|"<>"|"<"|"<="|">"|">="   return RELACION;
[;:,.()]            return PUNTUACION;
"{"[^}\n]*"}"       /* comentario: se ignora */
[ \t\n]+            /* blancos: se ignoran */
.                   {
                    errores++;
                    fprintf(stderr, "Línea %d: carácter no válido '%s'\n",
                            yylineno, yytext);
                    }
```

</div>

<div class="text-sm">

<div class="paso mb-3"><span class="paso-n">1</span><div>

Cada token hace **`return` de su código**. El texto del token sigue disponible en `yytext` para quien llamó a `yylex()`.
</div></div>

<div class="paso mb-3"><span class="paso-n">2</span><div>

Comentarios y blancos **no hacen `return`**: `yylex()` los descarta y sigue buscando el siguiente token.
</div></div>

<div class="paso mb-3"><span class="paso-n">3</span><div>

El error **tampoco** hace `return`: cuenta el error, lo escribe en `stderr` (la salida de errores) y sigue. Así se detectan **todos** los errores de una pasada.
</div></div>

<div class="paso"><span class="paso-n">4</span><div>

`:` está en `PUNTUACION` y `:=` en `ASIGNACION`. Con `a := 1` gana `":="` porque es más largo; con `a: integer` solo encaja `[;:,.()]`.
</div></div>

</div>

</div>

---
class: code-xs
---

# Ejercicio 3: el `main`

<div class="grid grid-cols-2 gap-6">

<div>

```c
%%

int main(int argc, char **argv)
{
    int t, cuenta[PUNTUACION + 1] = {0};

    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (yyin == NULL) {
            perror(argv[1]);
            return 1;
        }
    }

    while ((t = yylex()) != FIN) {
        cuenta[t]++;
        printf("%3d  %-11s %s\n", yylineno, nombre[t], yytext);
    }

    printf("\n--- Resumen ---\n");
    for (t = CLAVE; t <= PUNTUACION; t++)
        printf("%-11s %d\n", nombre[t], cuenta[t]);
    printf("Errores     %d\n", errores);
    return 0;
}
```

</div>

<div class="text-sm">

<div class="paso mb-3"><span class="paso-n">1</span><div>

**El bucle** pide tokens a `yylex()` hasta que devuelve `FIN` (0). Es exactamente lo que hará un parser en el nivel 3.
</div></div>

<div class="paso mb-3"><span class="paso-n">2</span><div>

**`cuenta[t]++`**: el código del token sirve como índice de un array de contadores. El array tiene `PUNTUACION + 1` posiciones (una por cada código).
</div></div>

<div class="paso mb-3"><span class="paso-n">3</span><div>

Después de cada `yylex()`, `yylineno` es la línea del token y `yytext` su texto.
</div></div>

<div class="paso"><span class="paso-n">4</span><div>

`%-11s` alinea el nombre en una columna de 11 caracteres para que la salida quede como una tabla.
</div></div>

</div>

</div>

---
class: code-xs
---

# Ejercicio 3: ejecución

<div class="grid grid-cols-3 gap-4">

<div>

`ej3-entrada.pas`

```text
PROGRAM media;
{ calcula la media de dos números }
var a, b: integer;
    m: real;
begin
  a := 10;
  b := 25;
  m := (a + b) / 2.0;
  if m >= 1.5e1 then
    writeln('aprobado')
  else
    writeln('suspenso');
  a := a # 3
end.
```

<div class="text-xs mt-2">

La línea 13 tiene un error a propósito: `#` no es un carácter de Pascal.

</div>

</div>

<div>

Principio de la salida

```console
$ ./ej3-pascal ej3-entrada.pas
  1  CLAVE       PROGRAM
  1  ID          media
  1  PUNTUACION  ;
  3  CLAVE       var
  3  ID          a
  3  PUNTUACION  ,
  3  ID          b
  3  PUNTUACION  :
  3  CLAVE       integer
  3  PUNTUACION  ;
  ...
  8  OPERADOR    /
  8  REAL        2.0
  8  PUNTUACION  ;
  9  CLAVE       if
  9  ID          m
  9  RELACION    >=
  9  REAL        1.5e1
  9  CLAVE       then
 10  ID          writeln
 10  PUNTUACION  (
 10  CADENA      'aprobado'
```

</div>

<div>

Final de la salida

```console
 13  ID          a
 13  ASIGNACION  :=
 13  ID          a
 13  ENTERO      3
 14  CLAVE       end
 14  PUNTUACION  .

--- Resumen ---
CLAVE       9
ID          14
ENTERO      3
REAL        2
CADENA      2
ASIGNACION  4
OPERADOR    2
RELACION    1
PUNTUACION  17
Errores     1
```

Y por `stderr`:

```console
Línea 13: carácter no válido '#'
```

</div>

</div>

---

# Ejercicio 3: qué hemos mejorado

<div class="tabla-compacta">

| Problema del escáner del guion | Solución en el ejercicio 3 |
|---|---|
| `:=` salía como dos caracteres no reconocidos | regla `":="`, que gana a `:` por ser más larga |
| faltaban relacionales y puntuación | reglas `RELACION` y `PUNTUACION` |
| `BEGIN` no era palabra clave | `%option case-insensitive` |
| `3.` era un real; no había exponentes | `{DIGITO}+"."{DIGITO}+([eE][+-]?{DIGITO}+)?` |
| no reconocía cadenas | `'[^'\n]*'` |
| los errores no decían la línea | `%option yylineno` y `yylineno` en el mensaje |
| imprimía mensajes en vez de dar tokens | cada regla hace `return CÓDIGO` y `main` los pide en un bucle |

</div>

<div class="grid grid-cols-2 gap-6 mt-4">

<div class="callout text-sm">

Fíjate en que el analizador léxico **no sabe nada de gramática**: `a := a # 3` sin `;` antes del `end` es un error **sintáctico**, y eso lo detectará el parser. El léxico solo se queja del `#`.

</div>

<div class="text-sm">

### Para practicar

1. Añade las palabras clave `for`, `to`, `repeat`, `until`.
2. Distingue cada operador con **su propio código** (`MAS`, `MENOS`, `POR`, `DIV`...).
3. Detecta las **cadenas sin cerrar** (`'hola` hasta el final de la línea) como error.
4. Admite también los comentarios `(* ... *)` de una sola línea.

</div>

</div>
