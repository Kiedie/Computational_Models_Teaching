---
layout: section
---

<span class="parte">PARTE 1</span>

# Breve introducción a Lex



---

# Lex y flex

<div class="grid grid-cols-5 gap-8 mt-4">

<div class="col-span-3">

- **Lex** es un programa que **genera analizadores léxicos**. 

- Estándar en los sistemas UNIX. 

- **flex** (*fast lexical analyzer*) es su versión de software libre, y es la que vamos a usar.

Con flex no escribimos el analizador a mano: escribimos una **plantilla**, un fichero con extensión **`.l`**, donde cada expresión regular va acompañada de la acción que se ejecuta cuando aparece en la entrada. La plantilla hay que diseñarla con cuidado, porque el orden y la forma de las reglas cambian el resultado.

A partir de la plantilla, flex genera el código del analizador, que contiene la función **`yylex()`**.

<div class="clave mt-4">

**En C++** se usa **`flex++`**: genera el fichero `lex.yy.cc`, y `yylex()` pasa a ser un método de la clase `yyFlexLexer`.

</div>

</div>

<div class="col-span-2">

<div class="seccion" style="--c:#64748b">
<div class="seccion-t">Instalación</div>

**Linux (Ubuntu/Debian):**

```bash
sudo apt install flex libfl-dev g++
```

`libfl-dev` trae la cabecera `FlexLexer.h`, que necesita `flex++`.

**Windows:** usa **WSL** (Ubuntu dentro de Windows) y sigue los pasos de Linux.

**macOS:** viene con las herramientas de Xcode (`xcode-select --install`).

Comprueba la instalación con `flex --version`.

</div>

</div>

</div>

---



# Analizador léxico y analizador sintáctico

Son las dos primeras fases de un compilador. El **analizador léxico** lee el código fuente carácter a carácter y lo agrupa en **tokens** (palabras clave, identificadores, números, operadores...), descartando espacios y comentarios. El **analizador sintáctico** comprueba que esos tokens van en un orden que respeta la gramática del lenguaje.

<div class="mt-5 mb-5">
<Frontal />
</div>

<div class="grid grid-cols-2 gap-8">

<div>

Por ejemplo, ante esta línea de C++

```cpp
if (x1 >= 42)
```

el léxico reconoce qué es cada trozo:

<div class="mt-2">
<Tokens :t="[['if','CLAVE'],[' ',''],['(','PAR.'],['x1','ID'],[' ',''],['>=','RELACION'],[' ',''],['42','NUM'],[')','PAR.']]" />
</div>

</div>

<div class="text-sm">

**Cómo trabajan juntos.** El que manda es el sintáctico: cada vez que necesita un token, le pide al léxico *«dame el siguiente token»*. El léxico lee solo lo necesario y le devuelve uno: primero `if`, luego `(`, luego `x1`... El sintáctico comprueba que tras `if` vienen `(`, una condición y `)`, y pasa la estructura del programa al resto de la parte frontal.

<div class="clave mt-3">

**flex genera el analizador léxico**: a partir de una expresión regular por cada tipo de token, produce la función `yylex()`, que responde a cada «dame el siguiente token».

</div>

</div>

</div>

---

# ¿Para qué sirve flex?

Usas flex cuando quieres escribir un programa que lea texto y reconozca patrones en él.  Usos típicos.

<div class="grid grid-cols-3 gap-5 mt-6">

<div class="seccion" style="--c:#2563eb">
<div class="seccion-t">Crear un lenguaje, intérprete o compilador</div>

Si diseñas un lenguaje nuevo, tu programa tiene que distinguir qué es un número, un identificador, una palabra clave o un operador. flex genera esa parte, el **analizador léxico**. La gramática la comprueba después el analizador sintáctico (por ejemplo, con bison).


</div>

<div class="seccion" style="--c:#059669">
<div class="seccion-t">Procesar ficheros de texto o de configuración</div>

Para extraer información estructurada de un fichero o comprobar que la entrada tiene el formato correcto.

<p class="gris">Ejemplo: decidir si cada línea es una fecha, un email o una dirección IP válida.</p>
</div>

<div class="seccion" style="--c:#d97706">
<div class="seccion-t">Filtrar y transformar texto</div>

Para contar palabras y líneas, eliminar comentarios o sustituir patrones de forma automática.

</div>

</div>

<div class="clave mt-8">

En los tres casos describes con **expresiones regulares** lo que buscas y escribes en **C++** qué hacer cuando aparece. flex se encarga del resto generando código automático en la función `yylex()`.

</div>

---

# ¿Qué hace flex?

flex recibe una lista de **reglas** de la forma

<div class="text-center text-xl my-4">

**expresión regular** → **código C que se ejecuta cuando aparece**

</div>

y genera un programa en C que busca esas expresiones en la entrada y, cada vez que encuentra una, ejecuta su código.

<div class="mt-8">
<Flujo />
</div>

<div class="grid grid-cols-2 gap-6 mt-8">

<div class="clave">

Flex convierte las expresiones regulares en un **autómata finito determinista** y lo guarda en unas tablas dentro de `lex.yy.c`. 

</div>

<div class="callout">
El programa generado define la función **`yylex()`**. Cada vez que la llamas, analiza la entrada aplicando tus reglas.
</div>

</div>
Supón que tu programa está en `ejemplo.l`:

```bash
flex ejemplo.l                 # genera lex.yy.c
gcc lex.yy.c -o ejemplo        # compila el C generado
./ejemplo < entrada.txt        # lo ejecuta leyendo entrada.txt
```

