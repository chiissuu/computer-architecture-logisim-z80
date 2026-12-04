# Arquitectura de Ordenadores: ALU en Logisim y ensamblador Z80

Prácticas de la asignatura **Arquitectura de Ordenadores** (1.º de Ingeniería del Software, U-TAD, curso 2024-2025), hechas en pareja.

| Carpeta | Práctica | Herramienta |
|---|---|---|
| [`logisim-alu-4bits/`](logisim-alu-4bits) | ALU de 4 bits construida a partir de puertas lógicas | Logisim 2.7.1 |
| [`ensamblador-z80/`](ensamblador-z80) | Cuatro programas en ensamblador Z80 para el ZX Spectrum 48K | Zeus |

## 1. ALU de 4 bits en Logisim

La ALU se monta por partes, y cada subcircuito reutiliza los anteriores:

| Archivo | Qué hace |
|---|---|
| `Subcircuito 1 (S1bit).circ` | Sumador completo de 1 bit |
| `Subcircuito 2 (S4bits).circ` | Sumador de 4 bits |
| `Subcircuito 3 (UL1bit).circ` | Unidad lógica de 1 bit, con una función personalizada hecha como suma de productos |
| `Subcircuito 4 (UA4bits).circ` | Unidad aritmética de 4 bits: complemento a 2, restador, bit de paridad y comparador de dos números de 4 bits |
| `Circuito principal Nuestra ALU.circ` | Une la unidad lógica y la aritmética en la ALU completa |

**Cómo abrirlo:** con Logisim 2.7.1 (o Logisim-evolution), abre `Circuito principal Nuestra ALU.circ`. Los subcircuitos se cargan como bibliotecas por su nombre de archivo, así que hay que mantener los cinco `.circ` juntos y sin renombrar.

## 2. Ensamblador Z80

| Programa | Qué hace |
|---|---|
| `PROG1.ASM` | **Cifrado romano** (tipo César). La clave es la media de los meses de nacimiento de los dos autores (7). Cifra solo las letras mayúsculas, deja igual el resto de caracteres y después descifra el texto. |
| `PROG2.ASM` | El mismo cifrado hecho como **rutina con parámetros en la pila**: textos de origen y destino, longitud, clave y operación (`C` cifrar / `D` descifrar) se pasan con `PUSH` y la rutina los recoge con `POP`, recorre el texto con `DJNZ` y da la vuelta al abecedario al pasar de la `Z`. Devuelve `A = 1` si todo va bien y `A = 0` si la operación no es válida. Este programa se terminó después de la entrega. |
| `PROG3.ASM` | **Suma de dos matrices 3×3**, guardadas como vectores de 9 bytes y recorridas con `DJNZ`. |
| `PROG4.ASM` | **Multiplicación de una matriz 3×3 por un escalar** mediante sumas sucesivas, porque el Z80 no tiene instrucción de multiplicar. |

**Cómo ejecutarlo:** los programas usan las directivas del ensamblador **Zeus** (`zeusemulate "48K","ULA+"`) y se ensamblan y emulan con él. Los resultados se ven en la memoria del emulador. Zeus no se incluye en el repositorio.

> Los comentarios del código estaban en Windows-1252 y se han convertido a UTF-8 para que se lean bien en GitHub.

## Memorias

Cada carpeta incluye la memoria en PDF que entregamos, con la explicación de cada parte y capturas de los resultados. Los vídeos explicativos no se publican en este repositorio por privacidad.

## Qué aprendimos

- Diseñar circuitos combinacionales desde puertas lógicas y componerlos en subcircuitos reutilizables.
- Aritmética binaria en hardware: suma con acarreo, complemento a 2, resta, paridad y comparación.
- Programar a bajo nivel con los registros y flags del Z80, saltos condicionales, bucles con `DJNZ` y paso de parámetros por la pila con `PUSH`/`POP` y `CALL`/`RET`.

## Autores

- **Jesús León Romero** · [@chiissuu](https://github.com/chiissuu)
- **Izan Cuervo Leiva** · [@IzanCuervo](https://github.com/IzanCuervo)

Los enunciados y el material de clase no se incluyen porque pertenecen al profesorado de la asignatura.