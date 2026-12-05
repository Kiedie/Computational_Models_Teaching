# Flex

Diapositivas en [Slidev](https://sli.dev) para aprender flex con C++ (`flex++`), con los ejemplos del guion y ejercicios resueltos.

## Ver las diapositivas

```bash
npm install
npm run dev        # abre la presentación en el navegador
npx slidev export --output flex.pdf
```

## Estructura

| Fichero | Contenido |
|---|---|
| `slides.md` | portada, índice y lista de páginas |
| `pages/01-que-es.md` | qué es flex, compilar y ejecutar |
| `pages/02-estructura.md` | las tres secciones, `yytext`, `ECHO` y los primeros ejemplos del guion |
| `pages/03-patrones-basicos.md` | patrones sencillos y resumen |
| `pages/04-patrones.md` | definiciones, repeticiones, precedencia, escapes y trampas |
| `pages/05-emparejamiento.md` | cómo elige flex la regla |
| `pages/06-acciones.md` | acciones y `return` |
| `pages/07-entrada-salida.md` | `yyin`, `yylineno`, `noyywrap`, `case-insensitive` |
| `pages/08-pascal.md` | el escáner de Pascal del guion |
| `pages/09`–`11-ej*.md` | ejercicios resueltos 1, 2 y 3 |
| `pages/12-cierre.md` | chuleta, errores frecuentes y qué viene después |
| `components/` | `Tokens.vue` (cómo se parte la entrada en tokens) y `Flujo.vue` (`.l` → `flex` → `gcc`) |
| `setup/` | resaltado de sintaxis de ficheros `.l` (Shiki no trae uno) |
| `ejemplos/` | todos los programas de las diapositivas, listos para compilar |

## Ejemplos

Cada programa de las diapositivas está en `ejemplos/`. Para compilar uno:

```bash
cd ejemplos
flex ej1-estadisticas.l
gcc lex.yy.c -o ej1-estadisticas
./ej1-estadisticas ej1-entrada.txt
```

`bash ejemplos/probar.sh` compila y ejecuta todos de una vez (necesita `flex` y `gcc`). Todos se han probado con flex 2.6.4 y gcc. `10-orden.l` da a propósito el aviso `rule cannot be matched`.
