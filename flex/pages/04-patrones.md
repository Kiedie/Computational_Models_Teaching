---
layout: section
---

<span class="nivel nivel-2">NIVEL 2 · MEDIO</span>

# Escribir un analizador léxico de verdad

Definiciones, cómo elige flex la regla, acciones y entrada/salida

---

# Definiciones de nombres

En la **sección de definiciones** puedes dar nombre a una expresión regular y usarla después en las reglas escribiéndola entre llaves:

<div class="grid grid-cols-2 gap-8 mt-4">

<div>

```lex
DIGITO   [0-9]
LETRA    [a-zA-Z]
ID       {LETRA}({LETRA}|{DIGITO})*

%%

{DIGITO}+               printf("entero ");
{DIGITO}+"."{DIGITO}*   printf("real ");
{ID}                    printf("identificador ");
```

</div>

<div>

- Formato: `NOMBRE   definición`. El nombre empieza por letra o `_`; la definición es el resto de la línea.
- Una definición puede usar otras ya definidas (`ID` usa `LETRA` y `DIGITO`).
- Por convenio se escriben en **MAYÚSCULAS**.

<div class="clave mt-4">

`{NOMBRE}` se sustituye por **`(definición)` con paréntesis**. Así,
`{DIGITO}+"."{DIGITO}*` equivale a
`([0-9])+"."([0-9])*`.

</div>

</div>

</div>

<div class="callout mt-6 text-sm">

Las definiciones hacen las reglas **mucho más legibles** y evitan repetir la misma expresión. Úsalas siempre que una expresión aparezca más de una vez o sea larga.

</div>
