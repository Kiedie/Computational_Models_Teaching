# ¿Cómo elige flex qué regla aplicar?

Muchas veces **varias reglas** encajan con el texto que viene a continuación. flex decide así:

<div class="grid grid-cols-2 gap-6 mt-6">

<div class="clave">

### 1 · La coincidencia más larga

Gana la regla que reconoce **más caracteres**.

</div>

<div class="clave">

### 2 · Si empatan, la primera

Si varias reconocen la misma longitud, gana la que está **escrita antes** en el fichero.

</div>

</div>

<div class="mt-8">

Después ejecuta la acción de esa regla, **avanza** por la entrada lo que ocupaba el token y vuelve a empezar con lo que queda.

</div>

<div class="callout mt-6">

Estas dos reglas son **lo más importante del nivel 2**. Casi todos los errores de "mi escáner no reconoce bien X" se explican con ellas.

</div>

---

# Las dos reglas en acción

<div class="grid grid-cols-2 gap-6">

<div>

```lex
%option noyywrap
%%
if          printf("[CLAVE:%s]", yytext);
[a-z]+      printf("[ID:%s]", yytext);
[0-9]+      printf("[NUM:%s]", yytext);
%%
int main(void) { yylex(); return 0; }
```

```console
$ echo "if ifa i 42if" | ./06-mayor
[CLAVE:if] [ID:ifa] [ID:i] [NUM:42][CLAVE:if]
```

</div>

<div class="text-sm">

<div class="paso mb-2"><span class="paso-n">1</span><div>

`if`: encajan `if` (2) y `[a-z]+` (2). **Empate** → gana la primera: **CLAVE**.
</div></div>

<div class="paso mb-2"><span class="paso-n">2</span><div>

El espacio no encaja con ninguna regla → **regla por defecto** (se copia).
</div></div>

<div class="paso mb-2"><span class="paso-n">3</span><div>

`ifa`: `if` reconoce 2 caracteres y `[a-z]+` reconoce 3. **Más larga** → **ID**.
</div></div>

<div class="paso mb-2"><span class="paso-n">4</span><div>

`i`: solo encaja `[a-z]+` → **ID**.
</div></div>

<div class="paso mb-2"><span class="paso-n">5</span><div>

`42if`: `[0-9]+` coge `42` y se para. Luego vuelve a empezar con `if` → **CLAVE**.
</div></div>

</div>

</div>

<div class="mt-4">
<Tokens :t="[['if','CLAVE'],[' ','ECHO'],['ifa','ID'],[' ','ECHO'],['i','ID'],[' ','ECHO'],['42','NUM'],['if','CLAVE']]" />
</div>

---

# Las palabras clave, antes que los identificadores

¿Qué pasa si escribimos las reglas al revés?

<div class="grid grid-cols-2 gap-6">

<div>

```lex
/* MAL a propósito: "if" va detrás de [a-z]+ */
%option noyywrap
%%
[a-z]+      printf("[ID:%s]", yytext);
if          printf("[CLAVE:%s]", yytext);
```

```console
$ flex 10-orden.l
10-orden.l:5: warning, rule cannot be matched
$ echo "if ifa" | ./10-orden
[ID:if] [ID:ifa]
```

</div>

<div>

- Con `if`, las dos reglas **empatan** (2 caracteres) y gana `[a-z]+` porque ahora va **antes**.
- La regla `if` no se aplicará **nunca**: siempre hay una regla anterior que reconoce lo mismo.
- flex lo detecta y avisa: **`rule cannot be matched`**.

</div>

</div>

<div class="clave mt-6">

**Norma práctica:** escribe primero las reglas **más concretas** (palabras clave, operadores) y después las **más generales** (identificadores, números). Al final, una regla `.` para lo que no se reconozca.

</div>

<div class="aviso mt-4 text-sm">

Si flex te da el aviso `rule cannot be matched`, **no lo ignores**: casi siempre es un error en el orden de las reglas.

</div>

---

# La coincidencia más larga, en otros casos

<div class="grid grid-cols-2 gap-8">

<div>

### Operadores de varios caracteres

```lex
"<"         return MENOR;
"<="        return MENOR_IGUAL;
":"         return DOS_PUNTOS;
":="        return ASIGNACION;
```

Con la entrada `a<=b`, la regla `"<="` (2 caracteres) gana a `"<"` (1) **aunque esté escrita después**. Para la regla 1 el orden da igual: la longitud manda.

<div class="callout mt-4 text-sm">

No hace falta ningún truco para distinguir `<` de `<=`: la regla de la coincidencia más larga lo resuelve sola.

</div>

</div>

<div>

### El contexto también cuenta

Volvamos al ejemplo de comprimir blancos:

```lex
[ \t]+      putchar(' ');
[ \t]+$     /* ignora este token */
```

Al final de una línea, `[ \t]+$` mira también el `\n` que viene detrás, así que su coincidencia es **un carácter más larga** y gana. El `\n` no entra en `yytext`, pero **sí cuenta para la longitud**.

```console
$ printf "uno   dos \t\n" | ./04-espacios | cat -A
uno dos$
```

<div class="text-sm gris">

`cat -A` marca el final de línea con `$`: no queda ningún espacio delante.

</div>

</div>

</div>

---

# Practica: ¿qué tokens salen?

Con estas reglas, ¿cómo se parte la entrada `3.14 7. x.y`?

<div class="grid grid-cols-2 gap-8 mt-4">

<div>

```lex
[0-9]+"."[0-9]+     printf("REAL ");
[0-9]+              printf("NUM ");
"."                 printf("PUNTO ");
[a-z]+              printf("ID ");
[ ]                 /* ignora espacios */
```

</div>

<div v-click>

<Tokens :t="[['3.14','REAL'],[' ',''],['7','NUM'],['.','PUNTO'],[' ',''],['x','ID'],['.','PUNTO'],['y','ID']]" />

<div class="mt-4 text-sm">

- `3.14`: `REAL` reconoce 4 caracteres; `NUM`, solo 1. Gana **REAL**.
- `7.`: `REAL` **no encaja** (necesita un dígito después del punto). `NUM` coge `7` y luego el `.` es un **PUNTO**.
- `x.y`: un `.` entre letras no es un número: **ID PUNTO ID**.

</div>

</div>

</div>
