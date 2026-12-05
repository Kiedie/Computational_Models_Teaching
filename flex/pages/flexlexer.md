---
layout: section
---

<span class="parte">PARTE 4</span>

# Variables, clases y macros de FlexLexer


---

# La clase `yyFlexLexer`

<div class="grid grid-cols-5 gap-8 mt-2">

<div class="col-span-2">

<div class="seccion" style="--c:#64748b">
<div class="seccion-t">FlexLexer</div>

Clase base, declarada en `FlexLexer.h`. `lex.yy.cc` la incluye automáticamente.
</div>

<div class="text-center gris my-1">▲ deriva de</div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">yyFlexLexer</div>

La genera `flex++` en `lex.yy.cc` con **tus reglas** dentro de `yylex()`.
</div>

<div class="mt-4 text-sm">

Tu analizador es un **objeto** de esta clase: lo creas en el `main()` y llamas a su `yylex()`.

```cpp
// lee de un fichero y escribe en cout
yyFlexLexer flujo(&fichero, 0);

// lee de cin y escribe en cout
yyFlexLexer teclado;
```

</div>

</div>

<div class="col-span-3">

### Funciones miembro de `yyFlexLexer`

<div class="tabla-compacta">

| Función | Descripción |
|---|---|
| `yyFlexLexer(istream* in = 0,`<br>`            ostream* out = 0)` | Crea el analizador con los flujos de entrada y salida. Si no se indican (o son `0`), usa `cin` y `cout`. |
| `int yylex()` | Inicia el análisis de la entrada. |
| `int yywrap()` | Se invoca al llegar al **final de la entrada**. Si devuelve `0`, hay otro fichero que analizar. Si devuelve otro valor, termina. |

</div>

<div class="aviso mt-4 text-sm">

Con `%option noyywrap` no hace falta escribir `yywrap()`: el analizador termina al acabar la entrada. Sin esa opción, g++ da `undefined reference to 'yyFlexLexer::yywrap()'` y tienes que definirla tú:
`int yyFlexLexer::yywrap() { return 1; }`

</div>

</div>

</div>

---

# El texto reconocido

Cada vez que una regla encaja, el analizador guarda el texto reconocido. Se puede consultar de dos formas:

<div class="tabla-compacta mt-3">

| Función miembro | Variable | Qué devuelve |
|---|---|---|
| `const char* YYText()` | `yytext` | el texto reconocido más recientemente |
| `int YYLeng()` | `yyleng` | la longitud de ese texto |
| `int lineno()` | `yylineno` | el número de la línea actual de la entrada |

</div>

<div class="grid grid-cols-2 gap-6 mt-4">

<div>

```lex
%option noyywrap yylineno
...
%%
[0-9]+   { cout << "línea " << lineno() << ": "
                << YYText() << " (" << YYLeng()
                << " cifras)" << endl; }
.|\n     { }
```

</div>

<div>

<div class="mini gris mb-1">entrada</div>

```text
a 12
b
c 345
```

<div class="mini gris mb-1 mt-3">salida</div>

```console
línea 1: 12 (2 cifras)
línea 3: 345 (3 cifras)
```

</div>

</div>

<div class="text-sm mt-4">

- Dentro de las acciones puedes usar **las dos formas**: `YYText()` o `yytext`, `YYLeng()` o `yyleng`...
- `lineno()` necesita **`%option yylineno`**. Sin ella devuelve siempre `1`.

</div>

---

# Funciones para las acciones: `yymore()` y `yyless(n)`

<div class="grid grid-cols-2 gap-8 mt-2 code-sm">

<div class="tarjeta" style="--c:#2563eb">
<div class="tarjeta-t"><code>yymore()</code></div>

El siguiente texto reconocido se **añade** al `yytext` actual, en lugar de sustituirlo.

```lex
mega-    { cout << "<" << yytext << ">"; yymore(); }
kludge   { cout << "{" << yytext << "}"; }
```

<div class="es">
  <span class="gris">entrada</span><code>mega-kludge</code>
  <span class="gris">salida</span><code>&lt;mega-&gt;{mega-kludge}</code>
</div>

<p class="text-xs gris">Al reconocer <code>kludge</code>, <code>yytext</code> vale <code>mega-kludge</code>: se le ha añadido lo anterior.</p>
</div>

<div class="tarjeta" style="--c:#9333ea">
<div class="tarjeta-t"><code>yyless(n)</code></div>

Se queda con los **`n` primeros** caracteres de `yytext` y **devuelve el resto a la entrada**, que se vuelve a analizar.

```lex
hola     { yyless(2); cout << "(" << yytext << ")"; }
.|\n     { ECHO; }
```

<div class="es">
  <span class="gris">entrada</span><code>hola</code>
  <span class="gris">salida</span><code>(ho)la</code>
</div>

<p class="text-xs gris"><code>yytext</code> pasa a ser <code>ho</code>. La <code>la</code> se vuelve a leer y la escribe la regla <code>.|\n</code>.</p>
</div>

</div>


<style>
.tarjeta {
  border-top: 4px solid var(--c);
  border-radius: 0.5rem;
  background: #f8fafc;
  padding: 0.6rem 1rem 0.4rem;
  font-size: 0.9rem;
}
.tarjeta-t { font-weight: 700; color: var(--c); margin-bottom: 0.3rem; }
.tarjeta p { margin: 0.3rem 0; }
.es {
  display: grid;
  grid-template-columns: auto 1fr;
  gap: 0.3rem 0.8rem;
  align-items: center;
  margin: 0.4rem 0;
}
</style>

---

# Macros: `ECHO` y `REJECT`

<div class="grid grid-cols-2 gap-8 mt-2">

<div class="tarjeta" style="--c:#059669">
<div class="tarjeta-t"><code>ECHO</code></div>

Escribe en la salida **el texto que acaba de reconocer la regla** (`yytext`), tal cual. Equivale a `cout << yytext;`.

Ejemplo: poner entre corchetes los números de un texto.

```lex
[0-9]+   { cout << "["; ECHO; cout << "]"; }
```

<div class="es">
  <span class="gris">entrada</span><code>tengo 3 gatos y 12 perros</code>
  <span class="gris">salida</span><code>tengo [3] gatos y [12] perros</code>
</div>

<p class="text-xs gris">La regla por defecto, <code>. { ECHO; }</code>, usa esta macro: por eso lo que no encaja sale tal cual.</p>
</div>

<div class="tarjeta" style="--c:#dc2626">
<div class="tarjeta-t"><code>REJECT</code></div>

<div class="clave text-sm mb-2">

Si varias reglas encajan con el mismo texto, flex **solo aplica una**: la que reconoce el texto más largo y, si empatan, **la que está escrita primero**.

</div>

`REJECT`, dentro de una acción, dice: «**descarta esta regla** y aplica la **siguiente** que también encaje con el mismo texto». Así se ejecutan las dos.

```lex
frob     { cout << "[frob]"; REJECT; }
[a-z]+   { cout << "[palabra:" << yytext << "]"; }
```

<div class="es">
  <span class="gris">entrada</span><code>frob frobnicar</code>
  <span class="gris">con REJECT</span><code>[frob][palabra:frob] [palabra:frobnicar]</code>
  <span class="gris">sin REJECT</span><code>[frob] [palabra:frobnicar]</code>
</div>
</div>

</div>

<style>
.tarjeta {
  border-top: 4px solid var(--c);
  border-radius: 0.5rem;
  background: #f8fafc;
  padding: 0.6rem 1rem 0.4rem;
  font-size: 0.88rem;
}
.tarjeta-t { font-weight: 700; color: var(--c); margin-bottom: 0.3rem; }
.tarjeta p { margin: 0.3rem 0; }
.es {
  display: grid;
  grid-template-columns: auto 1fr;
  gap: 0.3rem 0.8rem;
  align-items: center;
  margin: 0.5rem 0;
}
.es span { white-space: nowrap; }
.es code { font-size: 0.8em; }
</style>

---

# Entrada y errores: `yyin` y `yyerror()`

<div class="grid grid-cols-2 gap-8 mt-2 code-sm">

<div class="tarjeta" style="--c:#2563eb">
<div class="tarjeta-t"><code>yyin</code></div>

Es el **flujo de entrada** del analizador: de dónde lee el texto. En C++ es un `istream`.

No se asigna directamente: se indica al **crear** el analizador, o se cambia después con `switch_streams()`.

```cpp
ifstream f1(argv[1]), f2(argv[2]);

yyFlexLexer flujo(&f1);      // yyin = f1
flujo.yylex();               // analiza f1

flujo.switch_streams(&f2);   // yyin = f2
flujo.yylex();               // analiza f2
```

<p class="text-xs gris">Lo mismo pasa con la salida, <code>yyout</code>: es el segundo argumento del constructor (<code>cout</code> si no se indica).</p>
</div>

<div class="tarjeta" style="--c:#dc2626">
<div class="tarjeta-t"><code>yyerror()</code></div>

Función para **informar de errores**. flex no la genera: la escribe el programador en la sección de código de usuario, con su prototipo en la sección 1.

Se suele llamar desde una **última regla** que recoge lo que no encaja con ninguna otra:

```lex
[a-z]+     { cout << "PALABRA " << yytext << endl; }
[ \t\n]+   { }
.          { yyerror("carácter no válido",
                     lineno(), yytext); }
%%
void yyerror(const char *msg, int lin, const char *txt)
{
    cerr << "Línea " << lin << ": " << msg
         << " " << txt << endl;
}
```

<div class="grid grid-cols-[1fr_1.6fr] gap-3 code-xs">

<div>
<div class="gris text-xs">entrada</div>

```text
hola #mundo
```

</div>

<div>
<div class="gris text-xs">salida</div>

```console
PALABRA hola
Línea 1: carácter no válido #
PALABRA mundo
```

</div>

</div>
</div>

</div>

<style>
.tarjeta {
  border-top: 4px solid var(--c);
  border-radius: 0.5rem;
  background: #f8fafc;
  padding: 0.6rem 1rem 0.4rem;
  font-size: 0.88rem;
}
.tarjeta-t { font-weight: 700; color: var(--c); margin-bottom: 0.3rem; }
.tarjeta p { margin: 0.3rem 0; }
.es {
  display: grid;
  grid-template-columns: auto 1fr;
  gap: 0.3rem 0.8rem;
  align-items: center;
  margin: 0.5rem 0;
}
.es code { font-size: 0.75em; }
</style>
