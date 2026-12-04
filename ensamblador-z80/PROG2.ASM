; This is a basic template file for writing 48K Spectrum code.

AppFilename             equ "Cifrado por stack"                   ; What we're called (for file generation)

AppFirst                equ $8000                       ; First byte of code (uncontended memory)

                        zeusemulate "48K","ULA+"        ; Set the model and enable ULA+


; Start planting code here. (When generating a tape file we start saving from here)


;-----------------------------------Programa 2. Cifrado Romano usando el stack-----------------------------------------------------------------

                        org AppFirst                    ; Comienzo del código

; 1 · Definición de variables (mismas que el anterior programa pero con el texto distinto):

MesA                    defb 8                          ; Mes de nacimiento de Jesús
MesB                    defb 6                          ; Mes de nacimiento de Izan
Romankey                defb 0                          ; Aquí guardaremos la clave romana
Longitud                defb 0                          ; Aquí guardaremos la longitud del texto (la rutina machaca B, por eso la guardamos en memoria)
TextoOriginal           defb "BEATI HISPANI QUIBUS BIBERE VIVERE EST", 0 ; Texto a cifrar terminado en 0
TextoCifrado            defs 50, 0                      ; Reservamos 50 bytes para el texto cifrado
TextoDescifrado         defs 50, 0                      ; Y otros 50 para el descifrado



; 2 · Calculamos la clave romana primero (hecho en el anterior programa, por eso no hay comentarios)

AppEntry                LD A, (MesA)                      ;
                        LD C, A                          ;
                        LD A, (MesB)                     ;
                        ADD A, C                          ;
                        SRL A                             ;
                        LD (Romankey), A                  ;

; 3 · Calculamos la longitud del texto por medio de un bucle

                        LD HL, TextoOriginal    ; Cargamos al registro HL la dirección de memoria de TextoOriginal, de donde se abstraen los datos
                        LD B, 0                 ; Iniciamos el contador igual a 0

CalculaLongitud         LD A, (HL)              ; Cargamos el carácter actual en el Acumulador
                        CP 0                    ; Comprobamos si es fin de cadena
                        JP Z, FinLongitud       ; Si ya hemos llegado al final de la cadena nos salimos del bucle
                        INC HL                  ; Leemos el siguiente carácter
                        INC B                   ; Incrementamos en 1 el contador
                        JP CalculaLongitud      ; Volvemos al inicio del bucle

FinLongitud             LD A, B                 ; Cargamos la longitud en el Acumulador
                        LD (Longitud), A        ; Y la guardamos en memoria para usarla en las dos llamadas

; 4 · Cifrado
                        ; Pasamos al stack los parámetros para preparar el cifrado, en orden inverso al que nos pide el ejercicio,
                        ; ya que el último elemento que se guarda en el stack es el primero que se saca (LIFO)
                        LD A, 'C'                       ; Cargamos la operación C en el Acumulador
                        PUSH AF                         ; Hacemos un Push para pasar la operación al stack

                        LD A, (Romankey)                ; Cargamos en el Acumulador el contenido de la Romankey
                        PUSH AF                         ; Hacemos un Push para pasar la Romankey al stack

                        LD A, (Longitud)                ; Cargamos la longitud en el Acumulador
                        LD B, A                         ; La pasamos a B, que es la parte alta de BC
                        PUSH BC                         ; Hacemos un Push para pasar la longitud al stack (va en B)

                        LD HL, TextoCifrado             ; Cargamos en HL la dirección de TextoCifrado (destino)
                        PUSH HL                         ; Hacemos un Push para pasarla al stack

                        LD HL, TextoOriginal            ; Cargamos en HL la dirección de TextoOriginal (origen)
                        PUSH HL                         ; Hacemos un Push para pasarla al stack
                        CALL CifradoRomano              ; Llamamos a la rutina (A = 1 si ha ido bien, A = 0 si la operación no era válida)

; 5 · Descifrado
                        ; Mismos parámetros, pero ahora el origen es TextoCifrado, el destino TextoDescifrado y la operación D
                        LD A, 'D'                       ; Cargamos la operación D en el Acumulador
                        PUSH AF                         ; Hacemos un Push para pasar la operación al stack

                        LD A, (Romankey)                ; Cargamos en el Acumulador el contenido de la Romankey
                        PUSH AF                         ; Hacemos un Push para pasar la Romankey al stack

                        LD A, (Longitud)                ; Cargamos la longitud en el Acumulador
                        LD B, A                         ; La pasamos a B
                        PUSH BC                         ; Hacemos un Push para pasar la longitud al stack

                        LD HL, TextoDescifrado          ; Cargamos en HL la dirección de TextoDescifrado (destino)
                        PUSH HL                         ; Hacemos un Push para pasarla al stack

                        LD HL, TextoCifrado             ; Cargamos en HL la dirección de TextoCifrado (origen)
                        PUSH HL                         ; Hacemos un Push para pasarla al stack
                        CALL CifradoRomano              ; Llamamos a la rutina

; 6 · Terminar (loop infinito)
Final                   HALT                            ; Congela la ejecución del programa
                        JP Final                        ; Salto al final provocando el bucle infinito



;-----------------------------------Rutina CifradoRomano-----------------------------------------------------------------
; Parámetros en el stack (de arriba abajo): origen, destino, longitud, clave, operación ('C' cifrar / 'D' descifrar)
; Devuelve en A: 1 si la operación se ha hecho, 0 si la operación no era ni C ni D
;
; IMPORTANTE: al hacer CALL, el Z80 guarda en el stack la dirección de retorno encima de los parámetros.
; Por eso lo primero es sacar esa dirección (a IX), luego los parámetros, y volver a meterla antes del RET.
; Si no se hace así, el primer POP se lleva la dirección de retorno en vez del primer parámetro.

CifradoRomano           POP IX                          ; Sacamos la dirección de retorno y la guardamos en IX
                        POP HL                          ; Sacamos el puntero al texto de origen
                        POP DE                          ; Sacamos el puntero al texto de destino
                        POP BC                          ; Sacamos la longitud, que queda en B (será nuestro contador)
                        POP AF                          ; Sacamos la clave en el Acumulador
                        LD C, A                         ; Nos guardamos la Romankey en C para no perderla
                        POP AF                          ; Sacamos la operación C o D en el Acumulador
                        PUSH IX                         ; Volvemos a dejar la dirección de retorno en el stack para que el RET funcione

                ; Lo siguiente será comparar si la operación es C o D
                        CP 'C'                          ; Comprobamos si la operación es C
                        JP Z, hacerCifrado              ; Si es C saltamos a hacer el cifrado

                        CP 'D'                          ; Comprobamos si la operación es D
                        JP Z, hacerDescifrado           ; Si es D saltamos a hacer el descifrado

                ; En el caso de que no sea ninguna de las 2 devolveremos un 0 por el Acumulador indicando que es un error
                        LD A, 0                         ; Indicamos error, ya que la operación no es válida
                        RET                             ; Regresamos de la rutina con error (A = 0)

                ; 4.1 Cifrado: recorremos el texto tantas veces como su longitud (B) con DJNZ
hacerCifrado            LD A, B                         ; Cargamos la longitud en el Acumulador
                        CP 0                            ; Si la longitud es 0 no hay nada que cifrar
                        JP Z, finOperacion              ; (DJNZ con B = 0 daría 256 vueltas)

bucle_cifrado           LD A, (HL)                      ; Cargamos en A el carácter actual del texto de origen

                        ; 4.2 Comprobar si la letra es mayúscula (mayúsculas ASCII 65-90)
                        CP 'A'                          ; Comparamos el carácter con 'A' (ASCII 65)
                        JP C, guardar_cifrado           ; Si A < 'A' (flag de acarreo C) lo guardamos tal cual
                        CP 'Z'+1                        ; Comparamos el carácter con 'Z'+1 (ASCII 91)
                        JP NC, guardar_cifrado          ; Si A > 'Z' (flag NC) lo guardamos tal cual

                        ; 4.3 Si es mayúscula, se le aplica la clave romana
                        ADD A, C                        ; Sumamos la clave al carácter. Ejemplo: 'B' (66) + 7 = 'I' (73)
                                                        ; CP no modifica A, por eso no hace falta guardar una copia del carácter
                        CP 'Z'+1                        ; Si al sumar la clave nos pasamos de la 'Z'...
                        JP C, guardar_cifrado           ; (si no nos pasamos, ya está cifrado)
                        SUB 26                          ; ...damos la vuelta al abecedario. Ejemplo: 'T' (84) + 7 = 91 -> 91 - 26 = 'A'
                                                        ; Así el texto cifrado solo tiene mayúsculas y no se confunde con otros caracteres

                        ; 4.4 Guardamos el carácter (cifrado o tal cual) y pasamos al siguiente
guardar_cifrado         LD (DE), A                      ; Guardamos el resultado en el texto de destino
                        INC HL                          ; Pasamos al siguiente carácter del origen
                        INC DE                          ; Pasamos a la siguiente posición del destino
                        DJNZ bucle_cifrado              ; Restamos 1 a B y, si no es 0, repetimos el bucle
                        JP finOperacion                 ; Cuando B llega a 0 hemos terminado

                ; 5.1 Descifrado: mismo recorrido, pero restando la clave
hacerDescifrado         LD A, B                         ; Cargamos la longitud en el Acumulador
                        CP 0                            ; Si la longitud es 0 no hay nada que descifrar
                        JP Z, finOperacion              ;

bucle_descifrado        LD A, (HL)                      ; Cargamos en A el carácter actual del texto cifrado

                        ; 5.2 Solo se descifran las mayúsculas, igual que en el cifrado solo se cifraban ellas
                        CP 'A'                          ; Comparamos el carácter con 'A'
                        JP C, guardar_descifrado        ; Si A < 'A' lo guardamos tal cual (por ejemplo los espacios)
                        CP 'Z'+1                        ; Comparamos el carácter con 'Z'+1
                        JP NC, guardar_descifrado       ; Si A > 'Z' lo guardamos tal cual

                        ; 5.3 Restamos la clave romana
                        SUB C                           ; Ejemplo: 'I' (73) - 7 = 'B' (66)
                        CP 'A'                          ; Si al restar la clave nos quedamos por debajo de la 'A'...
                        JP NC, guardar_descifrado       ; (si no, ya está descifrado)
                        ADD A, 26                       ; ...damos la vuelta al abecedario hacia atrás. Ejemplo: 'A' (65) - 7 = 58 -> 58 + 26 = 'T'

                        ; 5.4 Guardamos el carácter y pasamos al siguiente
guardar_descifrado      LD (DE), A                      ; Guardamos el resultado en el texto de destino
                        INC HL                          ; Pasamos al siguiente carácter del texto cifrado
                        INC DE                          ; Pasamos a la siguiente posición del texto descifrado
                        DJNZ bucle_descifrado           ; Restamos 1 a B y, si no es 0, repetimos el bucle

finOperacion            LD A, 0                         ;
                        LD (DE), A                      ; Escribimos el 0 de fin de cadena al final del texto de destino
                        LD A, 1                         ; Indicamos que la operación se ha hecho correctamente
                        RET                             ; Terminamos el cifrado o descifrado según la operación




; Stop planting code after this. (When generating a tape file we save bytes below here)
AppLast                 equ *-1                         ; The last used byte's address

; Generate some useful debugging commands

                        profile AppFirst,AppLast-AppFirst+1     ; Enable profiling for all the code

; Setup the emulation registers, so Zeus can emulate this code correctly

Zeus_PC                 equ AppEntry                            ; Tell the emulator where to start
Zeus_SP                 equ $FF40                               ; Tell the emulator where to put the stack

; These generate some output files

                        ; Generate a SZX file
                        output_szx AppFilename+".szx",$0000,AppEntry    ; The szx file

                        ; If we want a fancy loader we need to load a loading screen
;                        import_bin AppFilename+".scr",$4000            ; Load a loading screen

                        ; Now, also generate a tzx file using the loader
                        output_tzx AppFilename+".tzx",AppFilename,"",AppFirst,AppLast-AppFirst,1,AppEntry ; A tzx file using the loader
