#!/bin/bash
# Compila todos los ejemplos y los ejecuta con entradas de prueba.
# Uso: bash probar.sh      (necesita flex y gcc en el PATH)
OUT=$(mktemp -d)
cd "$(dirname "$0")"
for f in *.l; do
  b=${f%.l}
  flex -o "$OUT/$b.c" "$f" || { echo "FLEX FALLA: $f"; continue; }
  gcc -o "$OUT/$b" "$OUT/$b.c" || echo "GCC FALLA: $f"
done
echo "=== 00-plantilla";   printf "hola 12 x\n" > "$OUT/p.txt"; "$OUT/00-plantilla" "$OUT/p.txt"
echo "=== 01-username";    echo "hola username, adiós" | "$OUT/01-username"
echo "=== 02-contador";    printf "hola\nmundo\n" | "$OUT/02-contador"
echo "=== 03-zapme";       echo "hola zap me adiós zap me!" | "$OUT/03-zapme"
echo "=== 04-espacios";    printf "uno   dos \t\n" | "$OUT/04-espacios" | cat -A
echo "=== 05-pascal";      "$OUT/05-pascal" 05-prueba.pas
echo "=== 06-mayor";       echo "if ifa i 42if" | "$OUT/06-mayor"; echo
echo "=== 07-return";      echo "hola 123 mundo! 7" | "$OUT/07-return"
echo "=== 08-lineas";      printf "primera\nsegunda\n\ncuarta\n" | "$OUT/08-lineas"
echo "=== 09-yytext";      echo "Hola mundo, adios!" | "$OUT/09-yytext"
echo "=== 10-orden";       echo "if ifa" | "$OUT/10-orden"; echo
echo "=== 11-practica";    echo "3.14 7. x.y" | "$OUT/11-practica"; echo
echo "=== 12-mayusculas";  echo "BEGIN Begin end ending" | "$OUT/12-mayusculas"; echo
echo "=== ej1";            "$OUT/ej1-estadisticas" ej1-entrada.txt
echo "=== ej2";            "$OUT/ej2-validador" ej2-entrada.txt
echo "=== ej3";            "$OUT/ej3-pascal" ej3-entrada.pas
rm -rf "$OUT"
