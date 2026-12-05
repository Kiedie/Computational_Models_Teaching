---
layout: section
---

<span class="parte">PARTE 2</span>

# Expresiones regulares


---

# ¿Qué es una expresión regular?

Una **expresión regular** (ER) describe un conjunto de cadenas sin enumerar sus elementos. En flex, cada regla empieza por una ER: el **patrón** que hay que buscar en la entrada.

<div class="grid grid-cols-2 gap-8 mt-4">

<div>

| Expresión regular | Describe |
|---|---|
| `[A-Z]` | una letra mayúscula, de la `A` a la `Z` |
| `[a-zA-Z0-9]` | una letra o un dígito |
| `[0-9]{5}` | un número de 5 dígitos |
| `abc.*` | una cadena que empieza por `abc` |
| `.*` | cualquier cadena (sin pasar de línea) |
| `"*"` | el carácter `*`, literalmente |

</div>

<div>

### Metacaracteres

```text
\  ^  $  .  [  ]  {  }  |  (  )  *  +  ?
```

Son caracteres que flex interpreta como operadores. Para usarlos literalmente, se pone `\` delante o se encierran entre **comillas dobles**:

| | |
|---|---|
| `.` | un carácter cualquiera |
| `\.` o `"."` | el carácter `.` |



</div>

</div>


---

# Operadores de las expresiones regulares

<div class="grid grid-cols-2 gap-6 tabla-compacta">

<div>

| Expresión | Significado |
|---|---|
| caracteres normales | ellos mismos |
| `.` | un carácter cualquiera excepto `\n` |
| `r*` | `r` cero o más veces |
| `r+` | `r` una o más veces |
| `r?` | `r` cero o una vez |
| `r1\|r2` | `r1` o `r2` |
| `r1r2` | `r1` seguida de `r2` |
| `(...)` | agrupa lo que hay dentro |
| `^` | al principio de la línea |
| `$` | al final de la línea |
| `"..."` | los caracteres entre comillas, literalmente |

</div>

<div>

| Expresión | Significado |
|---|---|
| `[...]` | un carácter de los de dentro |
| `[^...]` | un carácter **distinto** de los de dentro |
| `-` | rango dentro de `[ ]`: `[a-zA-Z0-9]` |
| `\n` | salto de línea |
| `\t` | tabulador |
| `r{n}` | exactamente `n` veces `r` |
| `r{n,}` | `n` o más veces `r` |
| `r{0,m}` | como mucho `m` veces `r` |
| `r{n,m}` | entre `n` y `m` veces `r` |
| `{nombre}` | la ER definida con ese `nombre` |

</div>

</div>



---

# Ejemplos

<div class="tabla-compacta">

| Patrón | Significado | ✅ Reconoce | ❌ No reconoce |
|---|---|---|---|
| `[0-9]+` | número natural | `7`, `42`, `007` | `-3`, la cadena vacía |
| `-?[0-9]+` | entero con signo opcional | `42`, `-3` | `+3`, `-` |
| `[a-z][a-z0-9]*` | identificador | `x`, `x1`, `abc12` | `1x`, `X` |
| `[0-9]+"."[0-9]+` | número con decimales | `3.14`, `0.5` | `3.`, `.5`, `3` |
| `colou?r` | inglés británico y americano | `color`, `colour` | `colouur` |
| `gato\|perro` | una de dos palabras | `gato`, `perro` | `gatoperro`* |
| `(ab)+` | `ab` repetido | `ab`, `abab` | `aba`, `a` |
| `[^ \t\n]+` | una "palabra" (sin blancos) | `hola`, `¡ey!`, `a.b` | `a b` |
| `.*` | resto de la línea | `lo que sea` | (no pasa de `\n`) |

</div>

<div class="text-sm gris mt-2">

\* `gatoperro` no es una única coincidencia: se reconocería primero `gato` y luego, aparte, `perro`.

</div>

<div class="aviso mt-4 text-sm">

En `[0-9]+"."[0-9]+` el punto va **entre comillas**: un `.` suelto significa "cualquier carácter", y entonces también encajaría `3x14`.

</div>

---

# Repeticiones y precedencia

<div class="grid grid-cols-2 gap-8">

<div>

### Repeticiones con contador

| Patrón | Reconoce |
|---|---|
| `r{4}` | exactamente 4 `r` |
| `r{2,5}` | entre 2 y 5 `r` |
| `r{2,}` | 2 o más `r` |

Ejemplos:

- `[0-9]{8}[A-Z]` → un DNI: `12345678Z`
- `[0-9]{1,3}` → de 1 a 3 dígitos
- `[a-z]{2,}` → palabras de al menos 2 letras

</div>

<div>

### Precedencia (de mayor a menor)

| Operadores | Ejemplo |
|---|---|
| `( )` | `(ab)*` |
| `*` `+` `?` `{n,m}` | `ab*` = `a(b*)` |
| concatenación | `casa` → las cuatro letras seguidas |
| `\|` | `casa\|coche` → `casa` o `coche` |

<div class="aviso mt-4 text-sm">

`foo|bar*` significa `(foo)|(ba(r*))`: `foo`, o `ba` seguido de cero o más erres.

- Para `foo` o varias `bar`: `foo|(bar)*`
- Para cualquier mezcla de `foo` y `bar`: `(foo|bar)*`

</div>

</div>

</div>

---

# Caracteres especiales: comillas, escapes y clases

Los operadores `. * + ? | ( ) [ ] { } " \ ^ $ / < >` tienen significado especial. Para usarlos como **caracteres normales**:

<div class="grid grid-cols-2 gap-8 mt-2">

<div>

| Forma | Ejemplo | Reconoce |
|---|---|---|
| entre comillas | `"+"`, `"(*"` | `+`, `(*` |
| con `\` delante | `\+`, `\.` | `+`, `.` |
| dentro de `[ ]` | `[+*/-]` | uno de `+ * / -` |

<div class="mt-4">

| Escape | Significado |
|---|---|
| `\n` `\t` | salto de línea, tabulador |
| `\"` `\\` | comilla, barra invertida |
| `\x2a` | carácter con código hexadecimal 2a (`*`) |
| `\123` | carácter con código octal 123 (`S`) |

</div>

</div>

<div>

### Dentro de una clase `[ ]`

Los operadores **pierden su significado** excepto:

- `\` (escape)
- `-` (rango). Para un `-` literal, ponlo **al principio o al final**: `[+-]`
- `^` Si va al **al principio** es una negación. 

Ejemplos:

- `[.]` es un punto literal
- `[ \t]` es un espacio o un tabulador
- `[^"\n]` es cualquier carácter menos `"` y el salto de línea

</div>

</div>

---

# Clases predefinidas y anclas

<div class="grid grid-cols-2 gap-8">

<div>

### Clases de caracteres POSIX

<div class="tabla-compacta">

Se escriben **dentro** de una clase: `[[:digit:]]`.

| Clase | Equivale a |
|---|---|
| `[:digit:]` | `0-9` |
| `[:alpha:]` | `a-zA-Z` |
| `[:alnum:]` | `a-zA-Z0-9` |
| `[:upper:]` / `[:lower:]` | mayúsculas / minúsculas |
| `[:space:]` | espacio, `\t`, `\n`, `\r`... |
| `[:blank:]` | espacio o `\t` |
| `[:punct:]` | signos de puntuación |
| `[:xdigit:]` | `0-9a-fA-F` |

Se pueden combinar: `[[:alpha:]_]` es una letra o un `_`.

</div>

</div>

<div>

### Anclas y contexto

| Patrón | Reconoce |
|---|---|
| `^r` | `r` solo **al principio** de una línea |
| `r$` | `r` solo **al final** de una línea |
| `r/s` | `r`, pero solo si va **seguida** de `s` |

En `r$` y `r/s` lo que va detrás **no forma parte** de `yytext`: se mira pero no se consume. (`r$` es lo mismo que `r/\n`.)

```lex
^"#".*      /* línea que empieza por # */
[ \t]+$     /* blancos al final de línea */
[0-9]+/"%"  /* número seguido de % */
```

<div class="text-sm gris">

`^` y `$` solo son especiales al principio y al final del patrón.

</div>

</div>

</div>

---

# Trampas frecuentes con los patrones

<div class="flex flex-col gap-4 mt-2">

<div class="aviso">

**`[^...]` sí reconoce el salto de línea.** `[^"]*` puede tragarse **varias líneas** (incluso el fichero entero) si no aparece otra comilla. Si no quieres que pase de línea, añade `\n` a la clase: `[^"\n]*`.

</div>

<div class="aviso">

**`.` no reconoce el salto de línea.** Para "cualquier carácter" incluido el salto de línea se usa `.|\n`

</div>

<div class="aviso">

**Los espacios en blanco terminan el patrón.** `"zap me"` o `zap\ me`, nunca `zap me`.

</div>

<div class="aviso">

**El `.` suelto no es un punto.** Un número real es `[0-9]+"."[0-9]+` o `[0-9]+\.[0-9]+`, no `[0-9]+.[0-9]+`.

</div>

<div class="aviso">

**flex trabaja con bytes, no con letras.** En UTF-8, `á`, `ñ`, `ü`... ocupan **2 bytes**, así que `[a-z]` no los reconoce y `.` solo coge la mitad de una `ñ`

</div>

</div>

---

# Ejercicios: escribe la expresión regular

<div class="text-sm gris -mt-2 mb-3">Cada clic muestra la solución del siguiente ejercicio.</div>

<div class="ejercicios">

<div class="ej-n">1</div>
<div>

Un **entero** con signo opcional.
<div class="ej-ej">Sí: <code>42</code> <code>-3</code> <code>+7</code> · No: <code>-</code> <code>+-3</code> <code>3.5</code></div>

</div>
<div v-click>

`[+-]?[0-9]+`

</div>

<div class="ej-n">2</div>
<div>

Un **identificador de C++**: letra o `_`, y después letras, dígitos o `_`.
<div class="ej-ej">Sí: <code>x</code> <code>_tmp</code> <code>MAX_N</code> · No: <code>2x</code> <code>mi-var</code></div>

</div>
<div v-click>

`[a-zA-Z_][a-zA-Z0-9_]*`

</div>

<div class="ej-n">3</div>
<div>

Una **matrícula**: 4 dígitos y 3 consonantes mayúsculas (sin `Ñ` ni `Q`).
<div class="ej-ej">Sí: <code>1234BCD</code> · No: <code>1234ABC</code> <code>123BCD</code> <code>1234QWX</code></div>

</div>
<div v-click>

`[0-9]{4}[BCDFGHJKLMNPRSTVWXYZ]{3}`

</div>

<div class="ej-n">4</div>
<div>

<span class="dificil">DIFÍCIL</span> Un **número real de C++**, con exponente opcional.
<div class="ej-ej">Sí: <code>3.14</code> <code>.5</code> <code>2.</code> <code>1e10</code> <code>6.02E-23</code> · No: <code>42</code> <code>.</code> <code>1e</code></div>

</div>
<div v-click>

`([0-9]+"."[0-9]*|"."[0-9]+)([eE][+-]?[0-9]+)?|[0-9]+[eE][+-]?[0-9]+`
<div class="ej-ej">Con punto (y exponente opcional), o sin punto pero con exponente obligatorio: si no, <code>42</code> encajaría.</div>

</div>

<div class="ej-n">5</div>
<div>

<span class="dificil">DIFÍCIL</span> Un **comentario** `/* ... */` de C++: puede ocupar varias líneas y tener `*` sueltos.
<div class="ej-ej">Sí: <code>/**/</code> <code>/* a * b */</code> <code>/* x **/</code> · No: <code>/* a */ */</code></div>

</div>
<div v-click>

`"/*"([^*]|"*"+[^*/])*"*"+"/"`
<div class="ej-ej">Dentro: un carácter que no es <code>*</code>, o varias <code>*</code> seguidas de algo que no es <code>/</code>. <code>"/*".*"*/"</code> no vale: <code>.</code> no pasa de línea y se comería hasta el último <code>*/</code>.</div>

</div>

</div>

<style>
.ejercicios {
  display: grid;
  grid-template-columns: 1.2rem 1fr 1fr;
  gap: 0.55rem 1.2rem;
  align-items: start;
  font-size: 0.85rem;
}
.ejercicios p { margin: 0; }
.ej-n { font-weight: 700; }
.ej-ej { font-size: 0.72rem; color: #64748b; margin-top: 0.1rem; }
.ej-ej code { font-size: 0.68rem; }
.dificil {
  display: inline-block;
  font-size: 0.6rem;
  font-weight: 700;
  padding: 0 0.4rem;
  border-radius: 999px;
  background: #fee2e2;
  color: #991b1b;
}
</style>
