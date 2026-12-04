; This is a basic template file for writing 48K Spectrum code.

AppFilename             equ "Suma de Matrices"                   ; What we're called (for file generation)

AppFirst                equ $8000                       ; First byte of code (uncontended memory)

                        zeusemulate "48K","ULA+"        ; Set the model and enable ULA+


; Start planting code here. (When generating a tape file we start saving from here)


;------------------------------------------Programa 3. Suma de matrices-----------------------------------------------------------------

; 1 · Definición de variables:

                        org AppFirst                      ; Comienzo del código

Dimension:              equ 9                             ; Igualaremos a 9 la variable Dimension ya que será nuestro contador,
                                                          ; una matriz 3x3 tiene 9 elementos por ello la dimensión es 9.

MATRIZ_A:               defb 1,4,7, 2,5,6, 3,0,8          ; Definimos la matrizA, 3 filas en un vector fila de 9.
MATRIZ_B:               defb 3,3,5, 2,9,8, 0,1,1          ; Definimos la matrizB, 3 filas en un vector fila de 9.
MATRIZ_Z:               defs 9                            ; Reservamos 9 bites para la matriz resultado.

AppEntry:               LD IX, MATRIZ_A                   ; Cargamos en el registro IX la dirección de la Matriz A
                        LD IY, MATRIZ_B                   ; Cargamos en el registro IY la dirección de la Matriz B
                        LD HL, MATRIZ_Z                   ; Cargamos en el registro HL la dirección de la Matriz Resultado   ´
                        LD B, Dimension                   ; Cargamos la dimensión de las matrices, nuestro contador para DJNZ.

MiBucle:                CALL SumaElementos                ; Llamamos a la rutina SumaElementos para que vaya sumando número a número
                        ;Incrementamos los punteros para pasar al siguiente valor de la variable
                        INC IX
                        INC IY
                        INC HL
                        DJNZ MiBucle                    ; En el momento en el que nuestro contador llegue a cero paramos el bucle
                                                        ; DJNZ, trabaja con el registro B, si B es difrente a 0 salta a MiBucle sino no salta y siempre decrementa un valor de B.
Final                   HALT                            ; Replace these lines with your code
                        JP Final                        ;

SumaElementos:          LD A, (IX)                      ; Cargamos en el Acumulador el contenido de IX para poder hacer la suma ya que en los registros no se pueden hacer operaciones aritméticas
                        ADD A, (IY)                     ; Sumamos al acumulador el contenido de IY de tal manera que IX se suma a IY
                        LD (HL), A                      ; Cargamos en HL el contenido del Acumulador de tal manera que vaya almacenando los resultados
                        RET                             ; Retornamos para volver al bucle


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


