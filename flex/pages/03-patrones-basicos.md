# Resumen del nivel 1

<div class="grid grid-cols-2 gap-8 mt-4">

<div>

### Lo que ya sabes

- flex genera un escáner en C (`lex.yy.c`) a partir de reglas `patrón  acción`.
- Se compila con `flex fichero.l` y luego `gcc lex.yy.c`.
- Un `.l` tiene tres secciones separadas por `%%`.
- `yytext` y `yyleng` contienen el texto reconocido y su longitud.
- Lo que no encaja con ninguna regla se copia a la salida (**regla por defecto**).
- Patrones: literales, `.`, clases `[...]`, `*`, `+`, `?`, `|`.

</div>

<div>

### Para practicar

1. Escribe un programa que cambie cada `a` por `4` y cada `e` por `3`.
2. Escribe un programa que **cuente las vocales** de un texto y escriba el total al final.
3. Escribe un programa que **borre los dígitos** de un texto.
4. Modifica el contador de líneas para que cuente también las **palabras** (secuencias de letras).

<div class="callout mt-4 text-sm">

Para el 2 y el 4 necesitarás una regla `.|\n` que descarte el resto del texto, para que no se copie a la salida.

</div>

</div>

</div>
