---
layout: section
---

<span class="parte">PARTE 6</span>

# Ejercicios


---

# Ejercicios: enunciados

<div class="grid grid-cols-3 gap-5 mt-2">

<div class="tarjeta" style="--c:#2563eb">
<div class="tarjeta-t">Ejercicio 1 · El doble</div>

Escribe un programa que cambie cada **número** del texto por **su doble**. El resto del texto sale igual.

<div class="mini gris mt-3">entrada</div>

```text
tengo 3 gatos y 12 perros
```

<div class="mini gris">salida</div>

```console
tengo 6 gatos y 24 perros
```
</div>

<div class="tarjeta" style="--c:#059669">
<div class="tarjeta-t">Ejercicio 2 · Mayúsculas</div>

Cuenta cuántas **palabras empiezan por mayúscula** y cuántas por **minúscula**. Al final, escribe los dos totales.

<div class="mini gris mt-3">entrada</div>

```text
Ana y Luis viven en Granada
```

<div class="mini gris">salida</div>

```console
Empiezan por mayúscula: 3
Empiezan por minúscula: 3
```
</div>

<div class="tarjeta" style="--c:#9333ea">
<div class="tarjeta-t">Ejercicio 3 · Fechas</div>

Busca las **fechas** con formato `dd/mm/aaaa` y escribe cada una con el **número de línea** donde aparece.

<div class="mini gris mt-3">entrada</div>

```text
Examen el 15/01/2025
sin fecha
Revisión: 22/01/2025 y 29/01/2025
```

<div class="mini gris">salida</div>

```console
línea 1: 15/01/2025
línea 3: 22/01/2025
línea 3: 29/01/2025
```
</div>

</div>

---

# Ejercicios: soluciones

<div class="grid grid-cols-3 gap-5 mt-2 code-sm">

<div class="tarjeta" style="--c:#2563eb">
<div class="tarjeta-t">Ejercicio 1 · El doble</div>

```lex
%%
[0-9]+   {
    cout << 2 * atoi(yytext); }
```

- `[0-9]+` reconoce el número entero.
- `atoi(yytext)` convierte el texto en un `int` (necesita `#include <cstdlib>`).
- El resto del texto no encaja con ninguna regla y sale tal cual.
</div>

<div class="tarjeta" style="--c:#059669">
<div class="tarjeta-t">Ejercicio 2 · Mayúsculas</div>

```lex
%{
int nmay = 0, nmin = 0;
%}
%%
[A-Z][a-zA-Z]*   { nmay++; }
[a-z][a-zA-Z]*   { nmin++; }
.|\n             { }
```

- Dos contadores **globales** en el bloque `%{ %}`.
- La **primera letra** decide la regla: `[A-Z]` o `[a-z]`.
- `.|\n` descarta lo demás.
- En el `main()`, después de `flujo.yylex()`, se escriben `nmay` y `nmin`.
</div>

<div class="tarjeta" style="--c:#9333ea">
<div class="tarjeta-t">Ejercicio 3 · Fechas</div>

```lex
%option noyywrap yylineno
%%
[0-9]{2}"/"[0-9]{2}"/"[0-9]{4}  {
  cout << "línea " << lineno()
       << ": " << YYText()
       << endl; }
.|\n   { }
```

- `[0-9]{2}`: exactamente dos dígitos.
- Las `/` van entre comillas para leerlas literalmente.
- `lineno()` necesita `%option yylineno`.
</div>

</div>

---

# Ejercicio 4: un mini-Pascal

<div class="grid grid-cols-[1fr_1.15fr] gap-6 mt-2">

<div>

<div class="enunciado text-sm">

Escribe un analizador léxico para un lenguaje tipo Pascal que **escriba cada token con su tipo**:

<div class="tabla-compacta">

| Tipo | Ejemplos |
|---|---|
| `CLAVE` | `program`, `begin`, `end`, `if`, `then`... |
| `ID` | `media`, `a`, `total_2` |
| `NUM` | `10`, `2.5` |
| `ASIG` | `:=` |
| `OP` | `+ - * /` |
| `REL` | `= <> < <= > >=` |
| `PUNT` | `; : , . ( )` |

</div>

- Se ignoran los **blancos** y los **comentarios** `{ ... }`.
- **No distingue mayúsculas**: `IF` es como `if`.
- Carácter no válido → **error con su línea**.

</div>

</div>

<div>

<div class="grid grid-cols-2 gap-3">

<div class="code-xs">

<div class="mini gris mb-1">prueba.pas</div>

```text
program media;
begin
  a := 10;  { dato }
  IF a >= 2.5 then a := 0 # 1
end.
```

</div>

<div class="code-xs">

<div class="mini gris mb-1">salida</div>

```console
CLAVE   program
ID      media
PUNT    ;
CLAVE   begin
ID      a
ASIG    :=
NUM     10
PUNT    ;
CLAVE   IF
ID      a
REL     >=
NUM     2.5
CLAVE   then
ID      a
ASIG    :=
NUM     0
Error en la línea 4: #
NUM     1
CLAVE   end
PUNT    .
```

</div>

</div>

</div>

</div>

---

# Ejercicio 4: solución

<div class="grid grid-cols-2 gap-6 code-xs">

<div>

<div class="seccion" style="--c:#2563eb">
<div class="seccion-t">1 · Definiciones</div>

```lex
%option noyywrap yylineno case-insensitive
%{
#include <iostream>
#include <fstream>
using namespace std;
void mostrar(const char *tipo, const char *texto);
%}
DIGITO   [0-9]
LETRA    [a-z_]
```
</div>

<div class="sep">%%</div>

<div class="seccion" style="--c:#9333ea">
<div class="seccion-t">3 · Código de usuario</div>

```cpp
void mostrar(const char *tipo, const char *texto)
{
    cout << tipo << "\t" << texto << endl;
}
int main(int argc, char *argv[])
{
    ifstream fichero(argv[1]);
    yyFlexLexer flujo(&fichero);
    flujo.yylex();
    return 0;
}
```
</div>

</div>

<div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">2 · Reglas</div>

```lex
program|var|begin|end|if|then|else|integer|real   {
                         mostrar("CLAVE", yytext); }
{LETRA}({LETRA}|{DIGITO})*  { mostrar("ID", yytext); }
{DIGITO}+("."{DIGITO}+)?    { mostrar("NUM", yytext); }
":="                        { mostrar("ASIG", yytext); }
[-+*/]                      { mostrar("OP", yytext); }
"="|"<>"|"<"|"<="|">"|">="  { mostrar("REL", yytext); }
[;:,.()]                    { mostrar("PUNT", yytext); }
"{"[^}]*"}"                 { }
[ \t\n]+                    { }
.   { cout << "Error en la línea " << lineno()
           << ": " << yytext << endl; }
```
</div>

<div class="text-sm mt-3">

- **`case-insensitive`**: `IF`, `If` e `if` son lo mismo, y `[a-z_]` reconoce también las mayúsculas.
- **Palabras clave antes que `ID`**: `begin` encaja con las dos reglas con la misma longitud, y gana la primera.
- **`:=` frente a `:`**: gana `:=` porque es más largo.
- **`mostrar()`** es una función auxiliar de la sección 3; su prototipo va en la sección 1.
- La última regla, `.`, recoge los caracteres no válidos.

</div>

</div>

</div>
