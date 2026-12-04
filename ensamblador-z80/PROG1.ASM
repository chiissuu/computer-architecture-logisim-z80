; This is a basic template file for writing 48K Spectrum code.

AppFilename             equ "NewFile"                   ; What we're called (for file generation)

AppFirst                equ $8000                       ; First byte of code (uncontended memory)

                        zeusemulate "48K","ULA+"        ; Set the model and enable ULA+


; Start planting code here. (When generating a tape file we start saving from here)



;------------------------------------------Programa 1. Cifrado Romano-----------------------------------------------------------------


                         org AppFirst                    ; Comienzo del código

; 1 · Definición de variables:

MesA:                    defb 8                                                 ; Definimos los bites del mes de Jesús
MesB:                    defb 6                                                 ; Definimos los bites del mes de Izan
RomanKey:                defb 0                                                 ; Definimos los bites de la clave romana.

TextoOriginal:           defb "THAIS HABET NIGROS NIVEOS LAECANIA DENTES", 0    ; Definimos los bites del texto El 0 es importante ya que es el bite 0 vacio con el que va a terminar la frase
TextoCifrado:            defs 50, 0                                             ; Reservamos 50 bites para el texto cifrado
TextoDescifrado:         defs 50, 0                                             ; Y otros 50 para el descifrado


; 2 · En primer lugar vamos a calcular la clave romana
; Para ello hay que hacer la media aritmética de los meses de nacimiento de los miembros del grupo
; (MesA + MesB) / 2

AppEntry:
                        LD A, (MesA)            ; Cargamos al registro A el contenido de la dirección de memoria de MesA (A=8)
                        LD B, A                 ; Cargamos al registro B el contenido de A, guardando en el resgitro B MesA
                        LD A, (MesB)            ; Cargamos al registro A el contenido de la dirección de memoria de MesB (B=6)
                        ADD A, B                ; Suma al valor del resgistro A al de B (A=8+6=14)
                        SRL A                   ; Dividimos entre 2 el registro A. (A=14/2=7)
                                ; Función no vista en clase para dividir entre 2 (más rápido en vez de hacer una rutina para dividir)
                        LD (RomanKey), A        ; Cargamos al contenido de la dirreción de memoria de la clave romana el resultado del registro A

; 3 · Cifrado del texto

                        LD HL, TextoOriginal    ; Cargamos al registro HL la dirección de memoria de TextoOriginal, de donde se abstraen los datos
                        LD DE, TextoCifrado     ; Cargamos al registro DE la dirección de memoria de TextoCifrado, aquí se escribirá el resultado
                                                ; En ambos registros se carga el primer carácter, por lo que hay que hacer un bucle que los recorra hasta el final.

; Bucle donde se cifra TextoOriginal carácter por carácter aplicando la RomanKey sacada anteriormente solo a letras mayúsculas.
; En el caso que se lea un espacio, una minúscula, un número u otros símbolos los copia tal cual.

                        ;Anotaciones importantes!
                        ;Las operaciones aritmeticas se hacen con el resgistro A (lo asume el ensamblador)
                        ;Z(zero): si A == número
                        ;C(carry): si A < número
                        ;NC (no carry): si A > número


                        ; 4.1 Comprobar si es fin de cadena
bucle_cifrado:          LD A, (HL)          ; Cargamos en el resgitro A el carácter actual de TextoOriginal en ASCII (A=NumeroDeLaLetraEnAscii)
                        CP 0                ; Compara A con el carácter 0 que es el fin de cadena
                        JP Z, descifrar     ; Si se cumple la condición anterior, termina el bucle y pasamos a descifrar lo cifrado (El Z-flag se activa si es 0 porque es el de las comparaciones)
                        LD C, A             ; Cargamos en el registro C el carácter actual almacenado en el registro A como respaldo

                        ; 4.2 Comprobar si la letra es mayúscula (mayúsculas ASCII 65-90)
                        CP 'A'              ; Comparamos el carácter almacenado en A con 'A' (ASCII 65)
                        JP C, copiar_cifrado    ; Si A < 'A' (Esto se comprueba con el Flag de acarreo C porque es el de menor) salta a copiar_cifrado
                        CP 'Z'+ 1               ; Compara A con 'Z'+1 (ASCII 91)
                        JP NC, copiar_cifrado   ; Si A > Z salta a copiar_cifrado (Flag de NC(nocarry) porque es el de mayor)

                        ; 4.3 Si pasa todas las verificaciones, se le aplica la clave romana
                        LD A, (RomanKey)    ; Se carga la clave romana al registro A
                        ADD A, C            ; Se suma la clave A al carácter original que habiamos dejado de reserva en C.
                        ; Ejemplo (C = 'T' = 66, RomanKey = 7 , A = 73 = 'I' ) 'B' se convierte en 'I'

                        ; 4.4 Cargamos el valor de A con la clave romana aplicada y la guardamos.
                        LD (DE), A          ; Cargamos el resultado que tenemos en el resgistro A en DE, que es la del TextoCifrado
                        INC HL              ; Incrementamos el valor de HL para pasar al siguiente carácter de TextoOriginal
                        INC DE              ; Incrementamos el valor de DE para guardar el siguiente valor del TextoCifrado
                        JP bucle_cifrado    ; Hacemos un salto a bucle_cifrado y repetimos el procedimiento

                        ; 4.5 Si no era una letra mayuscula, se guarda tal cual el valor actual.
copiar_cifrado:         LD A, C
                        LD (DE), A           ; Cargamos el valor actual de C en el TextoCifrado
                        INC HL               ; Incrementamos el valro de HL para pasar al siguiente caracter de TextoOriginal
                        INC DE               ; Incrementamos el valor de DE para guardar el siguiente valor del TextoCifrado
                        JP bucle_cifrado     ; Hacemos un salto a bucle_cifradi y repetimos el procedimiento


; 4 · Descifrado del texto cifrado
descifrar:
                        LD HL, TextoCifrado        ; Cargamos al registro HL la dirección de memoria de TextoCifrado, de donde se abstraen los datos
                        LD DE, TextoDescifrado     ; Cargamos al registro DE la dirección de memoria de TextoDescrifrado, aquí se escribirá el resultado
                                                ; En ambos registros se carga el primer carácter, por lo que hay que hacer un bucle que los recorra hasta el final.

; Bucle donde se descifra TextoCifrado caracter por caracter solo a letras mayusculas.
; En el caso que se lea un espacio, una miniscula, un numero u otros simbolos los copia tal cual.

                        ; 4.1 Comprobar si es final de linea
bucle_descifrado:       LD A, (HL)              ; Cargamos al registro A el caracter del registro HL del TextoCifrado
                        CP 0                    ; Lo comparamos con el final de línea
                        JP Z, Final             ; Si el flag Z se activa, se ha descifrado el TextoCifrado y se termina el programa

                        LD C, A                 ; Cargamos al resgistro C el caracter almacenado en A como respaldo

                        ; 4.2 Comprobar si es letra mayuscula
                        CP 'A'                   ; Comparamos el caracter almacenado en A con 'A' (ASCII 65)
                        JP C, copiar_descifrado  ; Si A < 'A' (Esto se comprueba con el Flag de acarreo C porque es el de menor) salta a copair_descifrado
                        CP 'Z'+7                 ; Compara A con 'Z'+1 (ASCII 91)
                        JP NC, copiar_descifrado ; Si A > Z salta a copiar_cifrado (Flag de NC(nocarry) porque es el de mayor)

                        ; 4.3 Descifrar
                        LD A, (RomanKey)        ; Cargamos en el resgistro A la clave romana
                        LD B, A                 ; Cargamos la clave romana almacenada en el resgistro A al B
                        LD A, C                 ; Cargamos en el registro A el valor de respaldo guardado en C
                        SUB B                   ; Restamos la clave el carácter del TextoCifrado descifrandolo
                        LD (DE), A              ; Guardamos el carácter descifrandolo al TextoCifrado

                        INC HL                  ; Incrementamos el valor de HL para pasar al siguiente carácter de TextoCifrado
                        INC DE                  ; Incrementamos el valor de DE para pasar al siguiente carácter de TextoDescifrado
                        JP bucle_descifrado     ; Hacemos un salto a bucle_descifrado y repetimos el procedimiento

                        ; 4.5 Si no era una letra mayuscula, se guarda tal cual el valor actual.
copiar_descifrado:      LD A, C                 ;  Cargamos en el resgistro A el valor de respaldo guardado anteriormente en C
                        LD (DE), A              ;  Cargamos el valor sin modificar almacenado en C a TextoDescifrado
                        INC HL                  ;  Incrementamos el valor de HL para pasar al siguiente carácter de TextoCifrado
                        INC DE                  ;  Incrementamos el valor de DE para pasar al siguiente carácter de TextoDescifrado
                        JP bucle_descifrado     ; Hacemos un salto a bucle_descifrado y repetimos el procedimiento

; 5 · Terminar (loop infinito)
Final:                  HALT                    ; Congela la ejecución del programa actual
                        JP Final                ; Salto al final provocando el bucle infito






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


