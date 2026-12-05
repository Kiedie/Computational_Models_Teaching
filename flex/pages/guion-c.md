# `yytext`, `yyleng` y `ECHO`

Cuando una regla encaja, flex deja el texto reconocido (el **lexema**) en dos variables globales:

<div class="grid grid-cols-2 gap-6 mt-4">

<div>

| Nombre | Qué es |
|---|---|
| `yytext` | (`char *`) el texto reconocido, terminado en `'\0'` |
| `yyleng` | (`int`) su longitud, es decir, `strlen(yytext)` |

<div class="mt-4">

Y dos acciones muy habituales:

| Acción | Efecto |
|---|---|
| `ECHO;` | copia `yytext` a la salida |
| *(vacía)* | descarta el texto |

</div>

</div>

<div>

```lex
%option noyywrap
%%
[a-zA-Z]+   printf("[%s|%d]", yytext, yyleng);
%%
int main(void) { yylex(); return 0; }
```

```console
$ echo "Hola mundo, adios!" | ./09-yytext
[Hola|4] [mundo|5], [adios|5]!
```

<div class="callout mt-3 text-sm">

El espacio, la coma y la `!` no encajan con `[a-zA-Z]+`, así que salen tal cual por la regla por defecto.

</div>

</div>

</div>

<div class="aviso mt-4 text-sm">

`yytext` **cambia con cada token**. Si quieres guardar su valor para después, cópialo: `strdup(yytext)`.

</div>

---

# Ejemplos del guion: borrar y comprimir

<div class="grid grid-cols-2 gap-8">

<div>

### Borrar todas las apariciones de "zap me"

```lex
%option noyywrap
%%
"zap me"
%%
int main(void) { yylex(); return 0; }
```

La regla tiene la **acción vacía**: el texto reconocido se descarta. Todo lo demás pasa por la regla por defecto.

```console
$ echo "hola zap me adiós zap me!" | ./03-zapme
hola  adiós !
```

</div>

<div>

### Comprimir blancos

Cambia cada grupo de espacios y tabuladores por **un** espacio, y borra los que hay al final de línea.

```lex
%option noyywrap
%%
[ \t]+      putchar(' ');
[ \t]+$     /* ignora este token */
%%
int main(void) { yylex(); return 0; }
```

- `[ \t]+` reconoce uno o más espacios o tabuladores.
- `$` significa "**al final de la línea**".
- Al final de una línea encajan las dos reglas con la misma longitud y gana la primera... **¿o no?** Lo vemos en el nivel 2 (el `$` cuenta).

</div>

</div>

---

# Ejemplo del guion: contar líneas y caracteres

<div class="grid grid-cols-2 gap-6">

<div>

```lex {all|3-5|7-8|10-16|all}
/* Cuenta las líneas y los caracteres de la entrada */
%option noyywrap
%{
int num_lineas = 0, num_caracteres = 0;
%}
%%
\n      ++num_lineas; ++num_caracteres;
.       ++num_caracteres;
%%
int main(void)
{
    yylex();
    printf("# de líneas = %d, # de caracteres = %d\n",
           num_lineas, num_caracteres);
    return 0;
}
```

</div>

<div>

<div class="paso mb-3"><span class="paso-n">1</span><div>

Las variables se declaran entre `%{ %}`: son **globales**, así que las ven tanto las acciones como `main()`.
</div></div>

<div class="paso mb-3"><span class="paso-n">2</span><div>

Dos reglas: `\n` (salto de línea) suma una línea y un carácter, y `.` (**cualquier carácter menos `\n`**) suma un carácter. Entre las dos cubren toda la entrada, así que no se imprime nada.
</div></div>

<div class="paso mb-3"><span class="paso-n">3</span><div>

`yylex()` procesa **toda** la entrada y vuelve cuando llega al final. Entonces `main()` escribe el resultado.
</div></div>

```console
$ printf "hola\nmundo\n" | ./02-contador
# de líneas = 2, # de caracteres = 11
```

</div>

</div>
