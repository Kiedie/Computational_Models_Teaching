---
layout: section
---

<span class="parte">PARTE 5</span>

# Ejemplos


---

# Contar caracteres, palabras y líneas

<div class="grid grid-cols-2 gap-6 code-xs">

<div>

<div class="seccion" style="--c:#2563eb">
<div class="seccion-t">1 · Definiciones</div>

```lex
%option noyywrap
%{
#include <iostream>
#include <fstream>
using namespace std;

ifstream fichero;
int nc, np, nl;
void escribir_datos(int dato1, int dato2, int dato3);
%}
```
</div>

<div class="sep">%%</div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">2 · Reglas</div>

```lex
[^ \t\n]+   { np++; nc += yyleng; }
[ \t]+      { nc += yyleng; }
\n          { nl++; nc++; }
```
</div>

<div class="sep">%%</div>

</div>

<div>

<div class="seccion" style="--c:#9333ea">
<div class="seccion-t">3 · Código de usuario</div>

```cpp
int main(int argc, char *argv[])
{
    if (argc == 2) {
        fichero.open(argv[1]);
        if (!fichero) {
            cout << "error de lectura" << endl;
            return 1;
        }
    }
    else return 1;
    nc = np = nl = 0;
    yyFlexLexer flujo(&fichero, 0);
    flujo.yylex();
    escribir_datos(nc, np, nl);
    return 0;
}

void escribir_datos(int dato1, int dato2, int dato3)
{
    cout << "Num_lineas = " << dato3 << endl;
    cout << "Num_palabras = " << dato2 << endl;
    cout << "Num_caracteres = " << dato1 << endl;
}
```
</div>

</div>

</div>

---


<div class="grid grid-cols-3 gap-5 mt-2 text-sm">

<div class="seccion" style="--c:#2563eb">
<div class="seccion-t">1 · Definiciones</div>

- `fichero`: el fichero de entrada, global.
- `nc`, `np`, `nl`: contadores de caracteres, palabras y líneas.
- Prototipo de `escribir_datos()`, que está en la sección 3.
</div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">2 · Reglas</div>

- `[^ \t\n]+`: una **palabra** (todo lo que no es blanco). Suma 1 palabra y `yyleng` caracteres.
- `[ \t]+`: espacios y tabuladores. Solo suman caracteres.
- `\n`: fin de línea. Suma 1 línea y 1 carácter.
</div>

<div class="seccion" style="--c:#9333ea">
<div class="seccion-t">3 · Código de usuario</div>

- Abre el fichero que se pasa como argumento.
- Crea el analizador sobre ese fichero y llama a `yylex()`.
- Al terminar, `escribir_datos()` muestra los contadores.
</div>

</div>

<div class="grid grid-cols-2 gap-6 mt-5">

<div>

```bash
flex++ contador.l
g++ lex.yy.cc -o contador
./contador texto.txt
```

<div class="text-xs gris mt-2">

Para comprobar si el fichero se ha abierto se escribe `!fichero`: `fichero == 0` no compila en C++ actual.

</div>

</div>

<div class="grid grid-cols-2 gap-3">

<div>

<div class="mini gris mb-1">texto.txt</div>

```text
Hola mundo
esto es flex
```

</div>

<div>

<div class="mini gris mb-1">salida</div>

```console
Num_lineas = 2
Num_palabras = 5
Num_caracteres = 24
```

</div>

</div>

</div>

---

# Identificadores y números

<div class="grid grid-cols-2 gap-8 mt-2 code-sm">

<div>

```lex
%option noyywrap
%{
#include <iostream>
using namespace std;
%}
DIGITO    [0-9]
ID        [a-z][a-z0-9]*
DECIMAL   {DIGITO}+"."{DIGITO}*
%%
{ID}          { cout << "ID: " << yytext << endl; }
{DIGITO}+     { cout << "NUM: " << yytext << endl; }
{DECIMAL}     { cout << "DECIMAL: " << yytext << endl; }
[ \t\n]+      { }
.             { cout << "OTRO: " << yytext << endl; }
%%
int main() { yyFlexLexer flujo; flujo.yylex(); return 0; }
```

</div>

<div>

<div class="grid grid-cols-2 gap-3">

<div>

<div class="mini gris mb-1">entrada</div>

```text
x1 = 42 + 3.14;
```

</div>

<div>

<div class="mini gris mb-1">salida</div>

```console
ID: x1
OTRO: =
NUM: 42
OTRO: +
DECIMAL: 3.14
OTRO: ;
```

</div>

</div>

<div class="text-sm mt-3">

- Cada regla escribe el **tipo** del token y su texto (`yytext`).
- `[ \t\n]+` descarta los blancos, y `.` recoge cualquier otro carácter.
- Con `3.14` encajan `{DIGITO}+` (`3`) y `{DECIMAL}` (`3.14`): gana la más larga.

</div>

</div>

</div>

---

# Otros ejemplos (I)

<p class="text-sm gris">En estos ejemplos solo se muestran las reglas. El resto del fichero es el de siempre: <code>%option noyywrap</code>, el <code>#include &lt;iostream&gt;</code> y un <code>main()</code> que crea <code>yyFlexLexer flujo;</code> y llama a <code>flujo.yylex();</code>.</p>

<div class="grid grid-cols-2 gap-8 mt-4">

<div class="tarjeta" style="--c:#059669">
<div class="tarjeta-t">Borrar un texto</div>

Borra todas las apariciones de `zap me`.

```lex
"zap me"   { }
```

<div class="es">
  <span class="gris">entrada</span><code>hola zap me adios zap me!</code>
  <span class="gris">salida</span><code>hola  adios !</code>
</div>

<p class="text-xs gris">La acción está <b>vacía</b>: el texto se descarta. Lo demás sale tal cual por la regla por defecto. El patrón va entre comillas por el espacio.</p>
</div>

<div class="tarjeta" style="--c:#2563eb">
<div class="tarjeta-t">Comprimir blancos</div>

Cambia cada grupo de espacios y tabuladores por **un solo** espacio.

```lex
[ \t]+   { cout << " "; }
```

<div class="es">
  <span class="gris">entrada</span><code>uno····dos⇥⇥·tres</code>
  <span class="gris">salida</span><code>uno dos tres</code>
</div>

<p class="text-xs gris"><code>[ \t]+</code> reconoce el grupo entero de blancos de una vez (coincidencia más larga), y la acción escribe un único espacio en su lugar.</p>
</div>

</div>

---

# Otros ejemplos (II)

<div class="grid grid-cols-2 gap-8 mt-4">

<div class="tarjeta" style="--c:#dc2626">
<div class="tarjeta-t">Censurar palabras</div>

Cambia ciertas palabras por tantos asteriscos como letras tengan.

```lex
tonto|feo   { cout << string(yyleng, '*'); }
```

<div class="es">
  <span class="gris">entrada</span><code>eres tonto y feo</code>
  <span class="gris">salida</span><code>eres ***** y ***</code>
</div>

<p class="text-xs gris"><code>string(yyleng, '*')</code> crea una cadena con <code>yyleng</code> asteriscos: 5 para <code>tonto</code>, 3 para <code>feo</code>.</p>
</div>

<div class="tarjeta" style="--c:#9333ea">
<div class="tarjeta-t">Pasar a mayúsculas</div>

Escribe en mayúsculas las letras minúsculas del texto.

```lex
[a-z]+   { for (int i = 0; i < yyleng; i++)
               cout << (char) toupper(yytext[i]); }
```

<div class="es">
  <span class="gris">entrada</span><code>Hola Mundo 2024</code>
  <span class="gris">salida</span><code>HOLA MUNDO 2024</code>
</div>

<p class="text-xs gris">Recorre los <code>yyleng</code> caracteres de <code>yytext</code> y escribe cada uno con <code>toupper()</code> (necesita <code>#include &lt;cctype&gt;</code>). Las mayúsculas y los dígitos salen tal cual.</p>
</div>

</div>

