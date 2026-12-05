---
layout: section
---

<span class="parte">PARTE 3</span>

# Estructura de un fichero flex


---

# Las tres secciones de un fichero `.l`

Un fichero flex tiene **tres secciones**, separadas por líneas que solo contienen `%%`. `flex++` coloca cada una en un sitio distinto del fichero C++ que genera, `lex.yy.cc`:

<div class="grid grid-cols-2 gap-10 mt-6">

<div>

<div class="mini gris mb-1">lo que escribes: <code>fichero.l</code></div>

<div class="seccion" style="--c:#2563eb">
<div class="seccion-t">1 · Definiciones</div>

Código C++ literal, opciones y alias de expresiones regulares.

<p class="mini gris">También se declaran aquí las <em>condiciones de arranque</em> (<code>%x</code>, <code>%s</code>), que veremos más adelante.</p>
</div>

<div class="sep">%%</div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">2 · Reglas</div>

Pares **patrón → acción**: qué buscar y qué hacer al encontrarlo.
</div>

<div class="sep">%%</div>

<div class="seccion" style="--c:#9333ea">
<div class="seccion-t">3 · Código de usuario</div>

Funciones auxiliares y el `main()`.
</div>

</div>

<div>

<div class="mini gris mb-1">lo que genera <code>flex++</code>: <code>lex.yy.cc</code></div>

<div class="seccion" style="--c:#94a3b8">
<p class="gris">Cabeceras y macros de flex</p>
</div>

<div class="seccion mt-2" style="--c:#2563eb">

Tu bloque `%{ ... %}`, **copiado tal cual**
</div>

<div class="seccion mt-2" style="--c:#059669">

`yyFlexLexer::yylex()`: el autómata construido con tus patrones, con tus acciones dentro
</div>

<div class="seccion mt-2" style="--c:#9333ea">

Tu código de usuario, **copiado tal cual** al final
</div>

</div>

</div>

<div class="mt-5 text-sm">

La tercera sección es opcional: si no la pones, puedes omitir también el segundo `%%`.

</div>

---

# Sección 1 · Definiciones (I): código literal y opciones

<div class="grid grid-cols-2 gap-8 mt-2">

<div>

### Bloque de código C++ literal

Todo lo que va entre `%{` y `%}` se copia **intacto al principio** de `lex.yy.cc`, antes de `yylex()`. flex no lo mira: es C++ normal. Aquí va:

<div class="paso mb-2"><span class="paso-n">1</span><div>

Los `#include` y el `using namespace std;`
</div></div>

<div class="paso mb-2"><span class="paso-n">2</span><div>

Las **variables globales**, que comparten las acciones y el `main()`
</div></div>

<div class="paso mb-2"><span class="paso-n">3</span><div>

Los **prototipos** de las funciones de la sección 3 que usen las acciones (`yylex()` va antes que ellas en `lex.yy.cc`)
</div></div>

<div class="aviso mt-3 text-sm">

`%{` y `%}` van **al principio de la línea**, sin sangrar.

</div>

</div>

<div>

```lex
%{
#include <iostream>
#include <fstream>
using namespace std;

int nc = 0, np = 0, nl = 0;
void escribir_datos(int c, int p, int l);
%}
```

### Opciones

Líneas `%option` que cambian el comportamiento del analizador:

<div class="tabla-compacta">

| Opción | Efecto |
|---|---|
| `noyywrap` | al llegar al final de la entrada, termina |
| `yylineno` | lleva la cuenta del número de línea |
| `case-insensitive` | no distingue mayúsculas y minúsculas |

</div>

</div>

</div>

---

# Sección 1 · Definiciones (II): alias

<div class="grid grid-cols-2 gap-8 mt-2">

<div>

### Cómo se definen

Dan **nombre** a una expresión regular para usarla después en las reglas, escrita entre llaves `{ }`.

```lex
DIGITO    [0-9]
LETRA     [a-zA-Z]
ID        {LETRA}({LETRA}|{DIGITO})*
DECIMAL   {DIGITO}+"."{DIGITO}*
```

- Formato: `NOMBRE   expresión`, con el nombre al principio de la línea.
- Un alias puede usar otros ya definidos.
- `{NOMBRE}` se sustituye por `(expresión)`
</div>

<div>

### Cómo se usan

En la sección de reglas, escribiendo el nombre entre llaves:

```lex
%%
{DIGITO}+     { cout << "entero" << endl; }
{DECIMAL}     { cout << "real" << endl; }
{ID}          { cout << "identificador" << endl; }
```

flex sustituye cada `{NOMBRE}` por su expresión. Escribir `{DECIMAL}` es lo mismo que escribir `[0-9]+"."[0-9]*`.

<div class="callout mt-4 text-sm">

Los alias hacen las reglas **más legibles** y evitan repetir la misma expresión. Úsalos siempre que una expresión sea larga o aparezca más de una vez.

</div>

</div>

</div>

---

# Sección 2 · Reglas

Es el **corazón** del programa: cada regla dice **qué buscar** y **qué hacer** cuando lo encuentra. `flex++` convierte todas las reglas en la función `yylex()`.

<div class="regla mt-4">
  <div class="parte" style="--c:#059669">
    <code>{DIGITO}+</code>
    <span class="etq">PATRÓN</span>
    <span class="exp">una expresión regular: qué buscar</span>
  </div>
  <div class="parte" style="--c:#2563eb">
    <code>{ cout &lt;&lt; "número: " &lt;&lt; YYText() &lt;&lt; endl; }</code>
    <span class="etq">ACCIÓN</span>
    <span class="exp">código C++: qué hacer cuando aparece</span>
  </div>
</div>

<p class="text-center text-sm gris mt-3"><code>YYText()</code> devuelve el texto que ha encajado con el patrón, en este caso el número.</p>

<div class="grid grid-cols-2 gap-6 mt-4">

<div class="tarjeta" style="--c:#2563eb">
<div class="tarjeta-t">Regla por defecto</div>

Si un carácter de la entrada no encaja con ninguna de tus reglas, flex no lo descarta: lo **copia a la salida** tal cual.

Es como si al final de tus reglas hubiera siempre una más:

<div class="text-center my-2">

`.    { ECHO; }`

</div>

<p class="text-xs gris"><code>ECHO</code> escribe en la salida el texto leído.</p>
</div>

<div class="tarjeta" style="--c:#dc2626">
<div class="tarjeta-t">Cuidado con los espacios</div>

El patrón **termina en el primer espacio**. Para incluir uno:

<div class="es">
  <span>✅</span><code>"zap me"</code><span class="gris">entre comillas</span>
  <span>✅</span><code>zap\ me</code><span class="gris">escapado con <code>\</code></span>
  <span>❌</span><code>zap me</code><span class="gris">patrón <code>zap</code>, acción <code>me</code></span>
</div>

<p class="text-xs gris">El último lo acepta flex, pero g++ falla: <code>'me' was not declared in this scope</code>.</p>
</div>

</div>

<style>
.regla {
  display: flex;
  justify-content: center;
  gap: 1.2rem;
}
.parte {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.25rem;
}
.parte code {
  border: 2px solid var(--c);
  background: color-mix(in srgb, var(--c) 8%, white);
  border-radius: 0.45rem;
  padding: 0.45rem 0.9rem;
  font-size: 1.05rem;
}
.parte .etq {
  font-weight: 700;
  font-size: 0.75rem;
  letter-spacing: 0.08em;
  color: var(--c);
}
.parte .exp {
  font-size: 0.8rem;
  color: #64748b;
}
.tarjeta {
  border-top: 4px solid var(--c);
  border-radius: 0.5rem;
  background: #f8fafc;
  padding: 0.7rem 1rem 0.5rem;
  font-size: 0.9rem;
}
.tarjeta-t {
  font-weight: 700;
  color: var(--c);
  margin-bottom: 0.3rem;
}
.tarjeta p { margin: 0.3rem 0; }
.es {
  display: grid;
  grid-template-columns: auto auto 1fr;
  gap: 0.35rem 0.8rem;
  align-items: center;
  margin: 0.5rem 0;
}
</style>

---

# Sección 3 · Código de usuario

<div class="grid grid-cols-2 gap-8 mt-2">

<div>

Permite incluir las **funciones auxiliares** necesarias para procesar la entrada y la función **`main()`**, que abre los ficheros de entrada e invoca al analizador con `yylex()`.

<div class="clave mt-3 text-sm">

Se copia **tal cual al final** de `lex.yy.cc`, después de `yylex()`.

</div>

<div class="text-sm mt-4">

**El `main()` en C++:**

<div class="paso mb-2 mt-2"><span class="paso-n">1</span><div>

Abre el fichero con un `ifstream` y comprueba que se ha abierto.
</div></div>

<div class="paso mb-2"><span class="paso-n">2</span><div>

Crea el analizador: un objeto `yyFlexLexer` que lee del fichero. El `0` de la salida significa «usa `cout`».
</div></div>

<div class="paso mb-2"><span class="paso-n">3</span><div>

Llama a `yylex()`: analiza **toda** la entrada y vuelve al llegar al final.
</div></div>

<div class="paso"><span class="paso-n">4</span><div>

Usa los resultados que han dejado las acciones.
</div></div>

</div>

</div>

<div>

```cpp {all|3-7|8|9|10|all}
int main(int argc, char *argv[])
{
    ifstream fichero(argv[1]);
    if (!fichero) {
        cerr << "No se puede abrir el fichero" << endl;
        return 1;
    }
    yyFlexLexer flujo(&fichero, 0);
    flujo.yylex();
    escribir_datos(nc, np, nl);
    return 0;
}

void escribir_datos(int c, int p, int l)
{
    cout << "Líneas: " << l << endl;
    cout << "Palabras: " << p << endl;
    cout << "Caracteres: " << c << endl;
}
```

</div>

</div>

---

# Ejemplo: contar palabras y números

Cuenta cuántas palabras y cuántos números hay en un fichero de texto. Fichero `contar.l`:

<div class="grid grid-cols-2 gap-6 mt-3 code-sm">

<div>

<div class="seccion" style="--c:#2563eb">
<div class="seccion-t">1 · Definiciones</div>

```lex
%option noyywrap
%{
#include <iostream>
#include <fstream>
using namespace std;

int npalabras = 0, nnumeros = 0;
%}
LETRA    [a-zA-Z]
DIGITO   [0-9]
```
</div>

<div class="sep">%%</div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">2 · Reglas</div>

```lex
{LETRA}+     { npalabras++; }
{DIGITO}+    { nnumeros++; }
.|\n         { }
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
    if (argc != 2) {
        cerr << "Uso: " << argv[0] << " fichero" << endl;
        return 1;
    }
    ifstream fichero(argv[1]);
    if (!fichero) {
        cerr << "No se puede abrir " << argv[1] << endl;
        return 1;
    }
    yyFlexLexer flujo(&fichero, 0);
    flujo.yylex();
    cout << "Palabras: " << npalabras << endl;
    cout << "Números:  " << nnumeros << endl;
    return 0;
}
```
</div>

</div>

</div>


---

# Ejemplo: compilar y ejecutar

<div class="grid grid-cols-2 gap-8 mt-2">

<div>

```bash
flex++ contar.l             # genera lex.yy.cc
g++ lex.yy.cc -o contar     # compila el C++ generado
./contar texto.txt          # lo ejecuta sobre texto.txt
```

`texto.txt`:

```text
Hay 3 gatos y 12 perros.
En 2024 eran 5.
```

Salida:

```console
Palabras: 6
Números:  4
```

</div>

<div>

### Qué hace `yylex()` paso a paso

<div class="mt-3">
<Tokens :t="[['Hay','PALABRA'],[' ',''],['3','NUM'],[' ',''],['gatos','PALABRA'],[' ',''],['y','PALABRA'],[' ',''],['12','NUM'],[' ',''],['perros','PALABRA'],['.',''],['\n','']]" />
</div>

<div class="mt-4 text-sm">

<div class="paso mb-2"><span class="paso-n">1</span><div>

Lee `Hay`: encaja con `{LETRA}+` y ejecuta `npalabras++`.
</div></div>

<div class="paso mb-2"><span class="paso-n">2</span><div>

Lee el espacio: solo encaja con `.|\n`, y no hace nada.
</div></div>

<div class="paso mb-2"><span class="paso-n">3</span><div>

Lee `3`: encaja con `{DIGITO}+` y ejecuta `nnumeros++`.
</div></div>

<div class="paso mb-2"><span class="paso-n">4</span><div>

Así hasta el final del fichero. Entonces `yylex()` vuelve y el `main()` escribe los contadores.
</div></div>

</div>

</div>

</div>

---

# Ejemplo: `username`

Sustituir cada aparición de `username` por el nombre del usuario conectado.

<div class="grid grid-cols-2 gap-6">

<div>

```lex {all|7|3-5|9-13|all}
/* Sustituye cada "username" por el nombre del usuario */
%option noyywrap
%{
#include <unistd.h>   /* getlogin() */
%}
%%
username    printf("%s", getlogin());
%%
int main(void)
{
    yylex();
    return 0;
}
```

</div>

<div>

- **Una sola regla:** el patrón es `username` y la acción, el `printf`.
- `getlogin()` es una función de C que devuelve el nombre del usuario.
- El texto que no es `username` sale **intacto** por la regla por defecto.

```console
$ echo "hola username, adiós" | ./01-username
hola alumno, adiós
```

<div class="text-sm gris mt-2">

</div>

</div>

</div>
