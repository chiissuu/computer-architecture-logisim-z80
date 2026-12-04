; This is a basic template file for writing 48K Spectrum code.

AppFilename             equ "Multiplicacion por un escalar"                   ; What we're called (for file generation)

AppFirst                equ $8000                       ; First byte of code (uncontended memory)

                        zeusemulate "48K","ULA+"        ; Set the model and enable ULA+


;------------------------------------------Programa 4. Multiplicación por un escalar-----------------------------------------------------------------


                        org AppFirst                    ; Comienzo del código

; 1 · Definición de variables:

Dimension               equ 9                           ; Igualaremos a 9 la variable Dimension ya que será nuestro contador, una matriz 3x3 tiene 9 elementos por ello la dimensión es 9

MATRIZ_A                defb 1,4,7,2,5,6,3,0,8          ; Definimos fila por fila la matriz 3x3 en un vector fila de 9.
ESCALAR                 equ 3                           ; Definimos el escalar por ejemplo al número 3
MATRIZ_Z                defs 9                          ; Reservamos memoria para la matriz resultado


; 2 · Cargamos los registros

AppEntry:               LD IX, MATRIZ_A                 ; Cargamos en el registro IX la dirección de la Matriz A
                        LD HL, MATRIZ_Z                 ; Cargamos en el registro HL la dirección de la Matriz Resultado   ´
                        LD B, Dimension                 ; Cargamos la dimension de las matrices, nuestro contador

; 3 · Bucle principal del programa
MiBucle:                CALL SumaElementos              ; Llamamos a la rutina SumaElementos para que vaya sumando numero a numero

                        ;Incrementamos los punteros para que no se multiplique constantemente el mismo número
                        INC IX
                        INC HL
                        DJNZ MiBucle                    ; En el momento en el que nuestro contador llegue a cero paramos el bucle

Final:                  halt                            ; Final del programa
                        jp Final                        ;

SumaElementos:          LD D, ESCALAR-1                 ; Cargamos en B el escalar que queremos multiplicar menos uno ya que al cargar en el acumulador el valor de IX solo necesitamos sumarle a ese nuemero él mismo 1 vez menos
                        LD A, (IX)                      ; Cargamos en el Acumulador el contenido de IX para poder hacer la suma ya que en los registros no se pueden hacer operaciones aritméticas

BucleMult:              ADD A, (IX)                     ; Sumamos al acumulador el contenido de IX de tal manera que le vamos sumando al numero él mismo
                        DEC D                           ; Una vez el Escalar llegue a 0 nos salimos del bucle, no podemos usar DJNZ ya que lo estamos ya usando en el AppEntry, si lo usasemos se romperia el bucle principal
                        JP NZ, BucleMult                ; En su lugar, decrementaremos el Escalar y cuando llegue a cero haremos un salto a NZ
                                                        ; NZ, si el resultado anterior NO fue cero, salto a BucleMult.
                        LD (HL), A                      ; Cargamos en HL el contenido del Acumulador de tal manera que vaya almacenando los resultados
                        RET                             ; Retornamos para volver al bucle de AppEntry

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


