---
layout: section
---

<span class="nivel nivel-ej">EJERCICIO RESUELTO 1</span>

# Estadísticas de un texto

Palabras, números, emails y URLs

---
class: code-sm
---

# Ejercicio 1: enunciado

<div class="enunciado">

Escribe un programa en flex que lea un texto (de un fichero pasado como argumento, o de la entrada estándar) y cuente cuántas **palabras**, **números enteros**, **números reales**, **direcciones de correo** y **URLs** contiene. Además, debe **mostrar** cada email y cada URL que encuentre.

</div>

**Entrada de ejemplo** (`ej1-entrada.txt`):

```text
Hola, soy Ana y mi correo es ana.garcia@correo.ugr.es
La práctica 2 vale 2.5 puntos y se entrega el día 14.
Más información en https://www.ugr.es/estudiantes o en www.decsai.ugr.es.
Escribid a soporte@decsai.ugr.es si tenéis dudas (antes de las 23.59).
```

**Salida esperada:**

<div class="grid grid-cols-2 gap-6">

```console
$ ./ej1-estadisticas ej1-entrada.txt
  email: ana.garcia@correo.ugr.es
  url:   https://www.ugr.es/estudiantes
  url:   www.decsai.ugr.es
  email: soporte@decsai.ugr.es
```

```console
Palabras: 29
Enteros:  2
Reales:   2
Emails:   2
URLs:     2
```

</div>

---

# Ejercicio 1: análisis

Antes de escribir código, piensa **qué tokens hay** y **dónde pueden solaparse**.

<div class="mt-2">
<Tokens size="sm" :t="[['mi','PALABRA'],[' ',''],['correo','PALABRA'],[' ',''],['es','PALABRA'],[' ',''],['ana.garcia@correo.ugr.es','EMAIL'],['\n',''],['vale','PALABRA'],[' ',''],['2.5','REAL'],[' ',''],['puntos','PALABRA'],[' ',''],['día','PALABRA'],[' ',''],['14','ENTERO'],['.',''],['\n',''],['en','PALABRA'],[' ',''],['www.decsai.ugr.es','URL'],['.','']]" />
</div>

<div class="grid grid-cols-3 gap-4 mt-6 text-sm">

<div class="clave">

**Solapamientos.** Dentro de un email hay palabras (`ana`, `garcia`...); dentro de un real, un entero (`2`). **La coincidencia más larga lo resuelve:** el email entero es más largo que `ana`, y `2.5` más largo que `2`.

</div>

<div class="clave">

**El punto final.** En `www.decsai.ugr.es.` el último `.` es de la frase, no de la URL. Haremos que una URL **termine en letra, dígito o `/`**.

</div>

<div class="clave">

**El resto se ignora.** Espacios, comas, paréntesis... no cuentan. Una regla `.|\n` con acción vacía evita que la regla por defecto los copie a la salida.

</div>

</div>

<div class="aviso mt-4 text-sm">

**Las tildes.** `práctica`, `día`, `Más`... En UTF-8, `á` son **dos bytes**: `\xC3\xA1`. Si la palabra fuera solo `[a-zA-Z]+`, `práctica` contaría como **dos** palabras (`pr` y `ctica`).

</div>

---

# Ejercicio 1: las letras con tilde en UTF-8

flex lee **bytes**. En UTF-8, las letras de los idiomas europeos occidentales (`á é í ó ú ñ ü Á É Ñ Ü ç`...) se codifican con **2 bytes**: el primero es siempre `C3` y el segundo está entre `80` y `BF`.

<div class="grid grid-cols-2 gap-8 mt-4">

<div>

| Letra | Bytes en UTF-8 |
|---|---|
| `á` | `C3 A1` |
| `é` | `C3 A9` |
| `ñ` | `C3 B1` |
| `Ñ` | `C3 91` |
| `ü` | `C3 BC` |

</div>

<div>

Así que una letra con tilde es este patrón, usando los escapes hexadecimales `\x`:

```lex
TILDE     \xC3[\x80-\xBF]
```

y una palabra es una secuencia de letras normales **o** con tilde:

```lex
LETRA     [a-zA-Z]
PALABRA   ({LETRA}|{TILDE})+
```

<div class="text-sm gris mt-2">

Ese rango también incluye `×` y `÷`, pero en un texto normal no importa.

</div>

</div>

</div>

---
class: code-sm
---

# Ejercicio 1: definiciones

```lex
/* Ejercicio 1: estadísticas de un texto
   Cuenta palabras, enteros, reales, emails y URLs,
   y lista los emails y URLs que encuentra. */
%option noyywrap
%{
int palabras = 0, enteros = 0, reales = 0, emails = 0, urls = 0;
%}

LETRA     [a-zA-Z]
TILDE     \xC3[\x80-\xBF]
DIGITO    [0-9]
PALABRA   ({LETRA}|{TILDE})+
ENTERO    {DIGITO}+
REAL      {DIGITO}+"."{DIGITO}+
USUARIO   [a-zA-Z0-9._%+-]+
DOMINIO   [a-zA-Z0-9-]+("."[a-zA-Z0-9-]+)*"."{LETRA}{2,}
EMAIL     {USUARIO}"@"{DOMINIO}
URL       ("http://"|"https://"|"www.")[a-zA-Z0-9./_?=&%#~-]*[a-zA-Z0-9/]
```

<div class="grid grid-cols-3 gap-4 mt-3 text-sm">

<div>

**`REAL`** exige dígitos **a los dos lados** del punto: `14.` al final de una frase es el entero `14` seguido de un punto.

</div>

<div>

**`EMAIL`**: un usuario (letras, dígitos y `. _ % + -`), una `@` y un dominio: partes separadas por puntos que terminan en **2 o más letras** (`es`, `com`, `info`).

</div>

<div>

**`URL`**: empieza por `http://`, `https://` o `www.`, sigue con caracteres válidos en una URL y **acaba en letra, dígito o `/`**, para no tragarse el punto final de la frase.

</div>

</div>

---
class: code-xs
---

# Ejercicio 1: reglas y `main`

<div class="grid grid-cols-2 gap-6">

<div>

```lex
%%
{EMAIL}     { emails++;  printf("  email: %s\n", yytext); }
{URL}       { urls++;    printf("  url:   %s\n", yytext); }
{REAL}      reales++;
{ENTERO}    enteros++;
{PALABRA}   palabras++;
.|\n        /* el resto (espacios, signos...) se ignora */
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
    printf("\nPalabras: %d\n", palabras);
    printf("Enteros:  %d\n", enteros);
    printf("Reales:   %d\n", reales);
    printf("Emails:   %d\n", emails);
    printf("URLs:     %d\n", urls);
    return 0;
}
```

</div>

<div class="text-sm">

<div class="paso mb-3"><span class="paso-n">1</span><div>

Cada regla **suma 1** a su contador. Emails y URLs además se imprimen.
</div></div>

<div class="paso mb-3"><span class="paso-n">2</span><div>

**¿Importa el orden?** Casi nunca, porque los conflictos los resuelve la longitud. Pero ponemos lo más concreto (`EMAIL`, `URL`) arriba por costumbre y por si hay empates.
</div></div>

<div class="paso mb-3"><span class="paso-n">3</span><div>

`.|\n` va **la última**: reconoce un solo carácter, así que solo gana cuando nada más encaja.
</div></div>

<div class="paso mb-3"><span class="paso-n">4</span><div>

`yylex()` se llama **una vez** (no hay `return`) y, al acabar la entrada, `main` escribe el resumen.
</div></div>

**Compilar y ejecutar:**

```bash
flex ej1-estadisticas.l
gcc lex.yy.c -o ej1-estadisticas
./ej1-estadisticas ej1-entrada.txt
```

</div>

</div>

---

# Ejercicio 1: ¿por qué funciona?

Vamos a comprobar a mano los casos difíciles de la entrada:

<div class="tabla-compacta">

| Entrada | Reglas que encajan (longitud) | Gana | Motivo |
|---|---|---|---|
| `ana.garcia@correo.ugr.es` | `PALABRA` `ana` (3), `EMAIL` (24) | **EMAIL** | más larga |
| `2.5` | `ENTERO` `2` (1), `REAL` (3) | **REAL** | más larga |
| `14.` (fin de frase) | `ENTERO` `14` (2); `REAL` no encaja | **ENTERO** | luego `.` se ignora |
| `https://www.ugr.es/estudiantes` | `PALABRA` `https` (5), `URL` (30) | **URL** | más larga |
| `www.decsai.ugr.es.` | `PALABRA` `www` (3), `URL` `www.decsai.ugr.es` (17) | **URL** | el `.` final no puede cerrar la URL |
| `práctica` | `PALABRA` (9 bytes) | **PALABRA** | la `á` es `{TILDE}` |
| `23.59` | `ENTERO` `23` (2), `REAL` (5) | **REAL** | más larga |

</div>

<div class="grid grid-cols-2 gap-6 mt-4">

<div class="callout text-sm">

**Total de palabras:** 7 + 9 + 5 + 8 = **29**. Cuéntalas tú en la entrada: las palabras de dentro de los emails y las URLs **no** cuentan, porque ya forman parte de un token más largo.

</div>

<div class="text-sm">

### Para practicar

1. Cuenta también los **números de teléfono** (9 dígitos, que pueden ir en grupos `958 123 456`).
2. Distingue **palabras en mayúsculas** (siglas como `UGR`).
3. Haz que el programa diga cuál es la **palabra más larga**.

</div>

</div>
