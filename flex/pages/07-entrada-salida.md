# Entrada y salida: `yyin` y `yyout`

`yylex()` lee del fichero **`yyin`** y `ECHO` escribe en **`yyout`**. Son variables globales de tipo `FILE *` y por defecto valen `stdin` y `stdout`, pero puedes cambiarlas antes de llamar a `yylex()`.

<div class="grid grid-cols-2 gap-6 mt-2">

<div>

```c
int main(int argc, char **argv)
{
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (yyin == NULL) {
            perror(argv[1]);   /* explica el error */
            return 1;
        }
    }
    /* si no hay argumento, yyin sigue siendo stdin */

    yylex();
    return 0;
}
```

</div>

<div>

Con este `main` el programa funciona de las dos formas:

```console
$ ./programa datos.txt      # lee el fichero
$ ./programa < datos.txt    # lee de stdin
$ ./programa noexiste.txt
noexiste.txt: No such file or directory
```

<div class="callout mt-4 text-sm">

Para escribir el resultado en un fichero, haz `yyout = fopen("salida.txt", "w");`. Ojo: `ECHO` y la regla por defecto escriben en `yyout`, pero `printf` escribe **siempre** en `stdout`. Para usar `yyout` en tus acciones, escribe `fprintf(yyout, ...)`.

</div>

</div>

</div>

---

# Número de línea: `%option yylineno`

Con esta opción, flex mantiene en la variable global **`yylineno`** el número de la línea por la que va. Es imprescindible para dar **mensajes de error útiles**.

<div class="grid grid-cols-2 gap-6 mt-2">

<div>

```lex {all|2|4|5|all}
/* Numera las líneas de un fichero (como la orden nl) */
%option noyywrap yylineno
%%
^.*     printf("%4d  %s", yylineno, yytext);
\n      ECHO;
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

<div>

- `^.*` reconoce una línea entera **sin** su `\n`. Las líneas vacías no encajan (`.*` no puede reconocer la cadena vacía).
- `\n  ECHO;` copia el salto de línea.

```console
$ printf "primera\nsegunda\n\ncuarta\n" | ./08-lineas
   1  primera
   2  segunda

   4  cuarta
```

<div class="aviso mt-3 text-sm">

`yylineno` solo se actualiza cuando **una de tus reglas** reconoce un `\n`. Si quitas la regla `\n ECHO;`, los saltos de línea los copia la regla por defecto... y **todas las líneas salen numeradas como 1**.

</div>

</div>

</div>

---

# `yywrap()` y `%option noyywrap`

Cuando `yylex()` llega al final de `yyin`, llama a la función **`yywrap()`** para preguntar qué hacer:

- si `yywrap()` devuelve **1** → se acabó, `yylex()` devuelve 0;
- si devuelve **0** → `yywrap()` ha abierto otro fichero en `yyin` y el análisis continúa (sirve para procesar varios ficheros seguidos).

<div class="grid grid-cols-2 gap-6 mt-4">

<div>

En la práctica casi nunca la necesitamos. Hay tres formas de resolverlo:

1. `%option noyywrap` → se comporta como si `yywrap()` devolviera siempre 1. **(Recomendada)**
2. Compilar con `-lfl`, que trae un `yywrap()` que devuelve 1.
3. Escribir tú la función en la tercera sección:
   `int yywrap(void) { return 1; }`

</div>

<div>

Si no haces ninguna de las tres, el **enlazador** falla:

```console
$ gcc lex.yy.c -o prog
/usr/bin/ld: /tmp/ccPFXF9y.o: in function `yylex':
lex.yy.c:(.text+0x4ad): undefined reference to `yywrap'
collect2: error: ld returned 1 exit status
```

<div class="callout mt-3 text-sm">

Si ves `undefined reference to 'yywrap'`, te falta `%option noyywrap`.

</div>

</div>

</div>

---

# Sin distinguir mayúsculas: `case-insensitive`

Con esta opción (o `flex -i`), los patrones **no distinguen** mayúsculas de minúsculas. `yytext` conserva el texto **tal como estaba**.

<div class="grid grid-cols-2 gap-6 mt-2">

<div>

```lex
%option noyywrap case-insensitive
%%
begin|end   printf("<%s>", yytext);
%%
int main(void) { yylex(); return 0; }
```

```console
$ echo "BEGIN Begin end ending" | ./12-mayusculas
<BEGIN> <Begin> <end> <end>ing
```

</div>

<div>

Es útil en lenguajes como Pascal o SQL, donde `BEGIN`, `begin` y `Begin` son la misma palabra.

<div class="aviso mt-3 text-sm">

Mira la última palabra: `ending` se ha partido en `<end>` + `ing`. No hay ninguna regla para palabras, así que se aplica `begin|end` a `end` y luego `ing` sale por la regla por defecto.

**Solución:** añade una regla para palabras **detrás**:
`[a-z]+   ECHO;`
Ahora con `ending` gana `[a-z]+` (6 caracteres frente a 3).

</div>

</div>

</div>

---

# Resumen: opciones y variables más usadas

<div class="grid grid-cols-2 gap-8">

<div>

### Opciones (`%option` en la sección 1)

| Opción | Efecto |
|---|---|
| `noyywrap` | no hace falta `yywrap()` ni `-lfl` |
| `yylineno` | mantiene el número de línea en `yylineno` |
| `case-insensitive` | no distingue mayúsculas (`flex -i`) |

Se pueden poner varias en la misma línea:

```lex
%option noyywrap yylineno case-insensitive
```

<div class="mt-2 text-sm">

En la línea de órdenes, `flex -o escaner.c fichero.l` cambia el nombre del fichero generado.

</div>

</div>

<div>

### Variables y funciones

| Nombre | Qué es |
|---|---|
| `yylex()` | el escáner; devuelve 0 al final |
| `yytext` | texto del último token |
| `yyleng` | longitud de `yytext` |
| `yyin` | fichero de entrada (`stdin`) |
| `yyout` | fichero de salida (`stdout`) |
| `yylineno` | línea actual (con la opción) |
| `ECHO` | escribe `yytext` en `yyout` |

</div>

</div>
