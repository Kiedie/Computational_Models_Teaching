---
layout: section
---

<span class="nivel nivel-ej">EJERCICIO RESUELTO 2</span>

# Validador de formatos

DNI, matrículas, fechas y direcciones IP

---

# Ejercicio 2: enunciado

<div class="enunciado">

Escribe un programa en flex que lea un fichero con **un dato por línea** y diga, para cada línea, si es:

- un **DNI**: 8 dígitos y una letra mayúscula. Además, comprueba que la **letra es correcta**;
- una **matrícula** de coche española: 4 dígitos, un espacio opcional y 3 consonantes mayúsculas (sin vocales, `Ñ` ni `Q`);
- una **fecha** `dd/mm/aaaa` con un día entre 01 y 31 y un mes entre 01 y 12;
- una **dirección IP** (v4): cuatro números entre 0 y 255 separados por puntos;
- o si **no es válida**.

</div>

<div class="grid grid-cols-[1fr_2fr] gap-6 mt-4">

<div>

```text
12345678Z
12345678A
1234 BCD
1234ABC
31/12/2025
32/01/2025
192.168.1.1
256.1.1.1
hola
```

</div>

<div>

```console
$ ./ej2-validador ej2-entrada.txt
línea 1: DNI correcto       12345678Z
línea 2: DNI con letra mal  12345678A (debería ser Z)
línea 3: matrícula          1234 BCD
línea 4: NO VÁLIDO          1234ABC
línea 5: fecha              31/12/2025
línea 6: NO VÁLIDO          32/01/2025
línea 7: dirección IP       192.168.1.1
línea 8: NO VÁLIDO          256.1.1.1
línea 9: NO VÁLIDO          hola
```

</div>

</div>

---

# Ejercicio 2: análisis

<div class="grid grid-cols-2 gap-6">

<div>

### 1 · La línea entera tiene que encajar

`12345678Z` es un DNI, pero `12345678Zx` **no**. Si el patrón fuera solo `{DNI}`, flex reconocería `12345678Z` y luego la `x` aparte.

Por eso cada formato va **anclado** al principio y al final de la línea:

```lex
^{DNI}$
```

### 2 · ¿Cómo detectar lo que no es válido?

Con una regla que reconozca **cualquier línea** y vaya la **última**:

```lex
^.+$        printf("NO VÁLIDO");
```

</div>

<div>

### 3 · ¿Y si encajan dos reglas?

Con `12345678Z` encajan `^{DNI}$` **y** `^.+$`, con **la misma longitud**. Hay empate, y **gana la primera**: la del DNI.

<div class="clave mt-4">

Aquí la regla del empate es la clave del programa: `^.+$` **solo gana cuando ninguna regla de formato encaja con la línea entera**.

</div>

### 4 · Los rangos de números

Las expresiones regulares no saben de números, solo de caracteres. "Un número entre 0 y 255" hay que escribirlo **por casos**, según sus dígitos.

</div>

</div>

---
class: code-sm
---

# Ejercicio 2: rangos de números

<div class="grid grid-cols-2 gap-8">

<div>

### Día: de 01 a 31

| Caso | Patrón |
|---|---|
| 01 a 09 | `0[1-9]` |
| 10 a 29 | `[12][0-9]` |
| 30 y 31 | `3[01]` |

```lex
DIA   0[1-9]|[12]{DIGITO}|3[01]
```

### Mes: de 01 a 12

```lex
MES   0[1-9]|1[0-2]
```

<div class="text-sm gris">

No comprobamos que el día exista en ese mes (`31/02` se acepta). Eso sería código C en la acción.

</div>

</div>

<div>

### Octeto de una IP: de 0 a 255

| Caso | Patrón |
|---|---|
| 250 a 255 | `25[0-5]` |
| 200 a 249 | `2[0-4][0-9]` |
| 100 a 199 | `1[0-9]{2}` |
| 0 a 99 | `[1-9]?[0-9]` |

```lex
OCTETO   25[0-5]|2[0-4]{DIGITO}|1{DIGITO}{2}|[1-9]?{DIGITO}
IP       {OCTETO}"."{OCTETO}"."{OCTETO}"."{OCTETO}
```

<div class="callout text-sm mt-2">

Recuerda que `{OCTETO}` se expande **con paréntesis**. Por eso la `|` de dentro no se mezcla con los `"."` de `IP`.

</div>

</div>

</div>

---
class: code-xs
---

# Ejercicio 2: definiciones

<div class="grid grid-cols-2 gap-6">

<div>

```lex
/* Ejercicio 2: validador de formatos
   Lee un dato por línea y dice si es un DNI, una matrícula,
   una fecha o una dirección IP. */
%option noyywrap yylineno
%{
#include <stdlib.h>

/* La letra del DNI es el resto de dividir el número entre 23 */
char letra_dni(const char *dni)
{
    return "TRWAGMYFPDXBNJZSQVHLCKE"[atoi(dni) % 23];
}
%}
```

<div class="text-sm mt-3">

**Una función de C entre `%{ %}`.** `letra_dni` calcula la letra que corresponde al número. `atoi` lee los dígitos del principio de `yytext` y se para en la letra. El resto de dividir entre 23 da la posición de la letra en la tabla oficial.

</div>

</div>

<div>

```lex
DIGITO     [0-9]
DNI        {DIGITO}{8}[A-Z]
CONSONANTE [BCDFGHJKLMNPRSTVWXYZ]
MATRICULA  {DIGITO}{4}" "?{CONSONANTE}{3}
DIA        0[1-9]|[12]{DIGITO}|3[01]
MES        0[1-9]|1[0-2]
FECHA      {DIA}"/"{MES}"/"{DIGITO}{4}
OCTETO     25[0-5]|2[0-4]{DIGITO}|1{DIGITO}{2}|[1-9]?{DIGITO}
IP         {OCTETO}"."{OCTETO}"."{OCTETO}"."{OCTETO}
```

<div class="text-sm mt-3">

- **`{DIGITO}{8}`**: el contador `{8}` va pegado a la definición: `([0-9]){8}`.
- **`" "?`**: un espacio entre comillas, que se puede poner o no.
- **`yylineno`**: lo usamos para escribir el número de cada línea.

</div>

</div>

</div>

---
class: code-xs
---

# Ejercicio 2: reglas y `main`

<div class="grid grid-cols-[1.4fr_1fr] gap-6">

<div>

```lex
%%

^{DNI}$       {
              if (yytext[8] == letra_dni(yytext))
                  printf("línea %d: DNI correcto       %s\n", yylineno, yytext);
              else
                  printf("línea %d: DNI con letra mal  %s (debería ser %c)\n",
                         yylineno, yytext, letra_dni(yytext));
              }
^{MATRICULA}$ printf("línea %d: matrícula          %s\n", yylineno, yytext);
^{FECHA}$     printf("línea %d: fecha              %s\n", yylineno, yytext);
^{IP}$        printf("línea %d: dirección IP       %s\n", yylineno, yytext);
^.+$          printf("línea %d: NO VÁLIDO          %s\n", yylineno, yytext);
\n            /* el salto de línea se descarta */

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
```

</div>

<div class="text-sm">

<div class="paso mb-3"><span class="paso-n">1</span><div>

**DNI:** `yytext[8]` es la letra (posición 8, contando desde 0). La comparamos con la que debería ser.
</div></div>

<div class="paso mb-3"><span class="paso-n">2</span><div>

Las reglas de formato van **antes** que `^.+$`, para que ganen el empate.
</div></div>

<div class="paso mb-3"><span class="paso-n">3</span><div>

`$` **no** mete el `\n` en `yytext`, así que lo imprimimos limpio. El `\n` lo recoge la última regla, que lo descarta y además hace que **`yylineno` avance**.
</div></div>

<div class="paso"><span class="paso-n">4</span><div>

Las líneas vacías no encajan con ninguna regla de formato ni con `^.+$` (necesita al menos un carácter): solo con `\n`, así que se saltan sin decir nada.
</div></div>

</div>

</div>

---

# Ejercicio 2: ¿por qué funciona?

<div class="tabla-compacta">

| Línea | Reglas que encajan con la línea entera | Gana |
|---|---|---|
| `12345678Z` | `^{DNI}$` y `^.+$`, empatan (9) | **DNI**: va antes. Letra: `12345678 % 23 = 14` → `Z` ✔ |
| `1234 BCD` | `^{MATRICULA}$` y `^.+$`, empatan (8) | **matrícula** |
| `1234ABC` | solo `^.+$`: la `A` es vocal | **NO VÁLIDO** |
| `32/01/2025` | solo `^.+$`: `32` no encaja con `{DIA}` | **NO VÁLIDO** |
| `256.1.1.1` | solo `^.+$`: `256` no encaja con `{OCTETO}` | **NO VÁLIDO** |

</div>

<div class="grid grid-cols-2 gap-6 mt-6">

<div class="aviso text-sm">

**¿Por qué no `[0-9]{1,3}` para el octeto?** Porque aceptaría `999.999.999.999`. Las expresiones regulares solo ven **caracteres**; el rango 0–255 hay que construirlo dígito a dígito, o comprobarlo con `atoi` en la acción.

</div>

<div class="text-sm">

### Para practicar

1. Añade el **NIE** de extranjero: `X`, `Y` o `Z`, 7 dígitos y una letra (para la letra, `X`→0, `Y`→1, `Z`→2 delante del número).
2. Acepta también las **horas** `hh:mm` (de 00:00 a 23:59).
3. Acepta **emails** reutilizando las definiciones del ejercicio 1.
4. Al final, escribe **cuántas líneas** había de cada tipo.

</div>

</div>
