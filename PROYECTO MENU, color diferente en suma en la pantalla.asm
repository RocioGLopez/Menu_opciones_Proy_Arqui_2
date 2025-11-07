include emu8086.inc                                                                                                                                  
org 100h   

; ============================
;    MENSAJES Y VARIABLES
; ============================

.Data
msg1 db "1) Suma ",13, 10, "$"
msg2 db "2) Generador de Codigo ",13, 10, "$"
msg3 db "3) Manipulacion de Cadenas ",13, 10, "$"
msg4 db "4) Juego Interactivo ",13, 10, "$"
msg5 db "5) Salida ",13, 10, "$"  

msg6 db "1) Suma de dos digitos ",13, 10, "$"

msgIngreso1 db 13, 10,10, "Ingresa el primer numero (00-99): ","$"
msgIngreso2 db 13, 10, "Ingresa el segundo numero (00-99): ","$" 
msgResultado db 13,10,"El Resultado es: ","$"
msgError db 0Dh,0Ah, 'ERROR: solo se permiten numeros, ingrese nuevamente',0Dh,0Ah,'$'

msgSalir    db 13,10,"Presione ESC para salir  u otra tecla para regresar al Menu Pricipal",13, 10, "$"
msgPregunta db 13,10,"Ingrese una de las opciones del menu: ","$" 

n1        db 2 dup (?) ,"$"
n2        db 2 dup (?), "$"
                                                    
; ====================================
; VARIABLES PRINCIPALES DEL JUEGO
; ====================================
 
Reinicio_X db 14h                       ;0Fc  ;posicion de reinicio           
Reinicio_Y db 0Ch 

Pelota_X db 14h                         ;posicion inicial X (columna)
Pelota_Y db 0Ch                         ;posicion inicial Y (fila)

Incremento_X db 2
Incremento_Y db 1

TIEMPO_TEMP db 0                        ;variable para comparar tiempo

Ancho_ventana db 2ah                    ;4fh es para pantalla completa
Alto_ventana db 18h                     ;

Aumento_posicion_X db 2                 ;Velocidad de la pelota en eje x
Aumento_posicion_Y db 1                 ;Velocidad de la pelota en eje y

Paleta_izq_X db 03h         ;            ;posicion de la paleta izquierda
Paleta_izq_Y db 12h                     ;posicion vertical de la paleta izquierda

Paleta_der_X db 28h                     ;4Ch para pantalla completa
Paleta_der_Y db 12h                     ;posicion de la paleta derecha

Tamano_Paleta dw 5                      ;largo de las paletas
Velocidad_Paleta db 3                   ;velocidad de movimiento de la paleta

Colision_Paleta_izq_X db ?              ;guardara la informacion de la colision en x
Colision_Paleta_izq_Y db ?              ;guardara la info de colision en Y

Texto_Jugador_Uno dw "Jugador1: ", "$"  ;Texto en pantalla para contador de puntos ganados
Texto_Jugador_uno_x db 2bh              ;posicion del texto del jugador 1
Texto_Jugador_uno_y db 05h              ;posicion del texto del jugador 1

Puntaje_Jugador_Uno db 0                ;puntos del jugador 1
Puntaje_Jugador_Uno_X db 35h             ;posicion del puntaje del jugador 1, en X
Puntaje_Jugador_Uno_Y db 05h             ;posicion del puntaje del jugador 1, en Y                           

Texto_Jugador_Dos dw "Jugador2: ", "$"  ;Texto en pantalla para contador de puntos ganados
Texto_Jugador_Dos_x db 2bh              ;posicion del texto del jugador 2
Texto_Jugador_Dos_y db 07h              ;posicion del texto del jugador 2

Puntaje_Jugador_Dos db 0                ;puntos del jugador 2
Puntaje_Jugador_Dos_X db 35h             ;posicion del puntaje del jugador 2, en X
Puntaje_Jugador_Dos_Y db 07h             ;posicion del puntaje del jugador 2, en Y                           
                                          
Texto_fin_juego dw 10,"JUEGO TERMINADO", "$"
Texto_Gana_JUG1 db 13,10,13,10, "JUGADOR 1 GANA", "$"
Texto_Gana_JUG2 db 13,10,13,10, "JUGADOR 2 GANA", "$"
Texto_Reiniciar db 13,10,13,10, "Desea Jugar de nuevo? (y/n): ", "$"

Puntaje_Ganador db 03h                  ;puntaje necesario para ganar


; ==========Macros==========
Define_clear_screen
DEFINE_SCAN_NUM 
DEFINE_PRINT_NUM 
DEFINE_PRINT_NUM_UNS                       
;==========Codigo========== 

.code

Menu: 
    mov ax, @data         ; Inicializar segmento de datos
    call clear_screen     ; limpiar PANTALLA

    lea dx, msg1
    call mensaje
     
    lea dx, msg2
    call mensaje
    
    lea dx, msg3
    call mensaje
    
    lea dx, msg4
    call mensaje
    
    lea dx, msg5
    call mensaje  
    
    lea dx, msgPregunta
    call mensaje  

    call pideDato    
    cmp al, "1"           ;compara si el dato ingresado es 1
    je SubMenu
 
    ;cmp al, "2"           ;compara si el dato ingresado es 2
    ;je cheksum
                
    ;cmp al, "3"           ;compara si el dato ingresado es 3
    ;je cadenaM
    
    cmp al, "4"           ;compara si el dato ingresado es 4
    je Juego
                
    cmp al, "5"           ;compara si el dato ingresado es 5
    je preguntar 
    
    ;si no es ninguna de las opciones repetir
    jmp menu 

SubMenu: 
    call clear_screen     ; limpiar PANTALLA
    call color 
    
    lea dx, msg6
    call mensaje    
    
    lea dx, msg5
    call mensaje 
      
    lea dx, msgPregunta
    call mensaje  

    call pideDato    
    
    cmp al,"1"
    je Suma
   
    cmp al, "5"
    je preguntar
     
    ;si no es ninguna de las opciones repetir
    jmp Submenu 

Suma:
    ;======== Primer numero ======== 
    lea dx,msgIngreso1
    call mensaje 
    xor cx, cx
    mov cx,2
    mov si,0            
    
Numero1:
    call pideDato    ;PIDE UN DATO que es Hexadecimal
     cmp al, 0dh      ; enter?
    je  fin_ciclo1    ; si es enter, sale del ciclo
    
    ;Verificar si es numero de 0..9
    cmp al, '0'
    jl numero1_invalido   ; Si es menor que '0' ? error
    cmp al, '9'
    jg numero1_invalido   ; Si es mayor que '9' ? error
 
   
    mov n1[si],al    ;guardar numero
    inc si
    loop Numero1    ;volver a leer, hasta que entren 2 numeros
    
fin_ciclo1:
    mov n1[si],24h  ;terminar cadena con $
    
    lea dx, n1
;    call mensaje
    lea dx,msgIngreso2
    call mensaje 
    xor cx, cx
    mov cx,2
    xor si,si   
    
Numero2:
    call pideDato    ;PIDE UN DATO que es Hexadecimal
    cmp al, 0dh      ; enter?
    je  fin_ciclo2    ; si es enter, sale del ciclo
        
    ;Verificar si es numero de 0..9
    cmp al, '0'
    jl numero1_invalido   ; Si es menor que '0' ? error
    cmp al, '9'
    jg numero1_invalido   ; Si es mayor que '9' ? error

    
    mov n2[si],al    ;guardar numero
    inc si
    loop Numero2    ;volver a leer, hasta que entren 2 numeros

fin_ciclo2:
    mov n2[si],24h  ;terminar cadena con $
    ;Si el usuario solo ingresa un digito, tratarlo como 0X
    cmp n1[1], 24h
    je corrigeN1
    
    cmp n2[1], 24h
    je corrigeN2
    
    jmp continua
    
    corrigeN1:
    mov al, n1[0]     ; leer el valor guardado en n1[0]
    mov n1[1], al     ; escribirlo en n1[1]

    mov n1[0], 30H
        
    cmp n2[1], 24h
    je corrigeN2
    
    jmp continua
    
    corrigeN2:
    mov al, n2[0]     ; leer el valor guardado en n1[0]
    mov n2[1], al     ; escribirlo en n1[1]

    mov n2[0], 30H 
                   

continua:  
; ===========================================
; Convertir ASCII a valor decimal real
; ===========================================
    sub n1[0], 30h
    sub n1[1], 30h
    sub n2[0], 30h
    sub n2[1], 30h 
        
    ;empieza la suma    
    mov AL, n1[0]       ;primer digito (decena)
    mov AH, 0
    mov BL, 10
    mul BL              ;AL = AL * 10
    add AL, n1[1]       ;AL = decena*10 + unidad
    mov n1, AL          ;guarda el numero real en n1
    
    
    mov AL, n2[0]       ;primer digito (decena)
    mov AH, 0
    mov BL, 10
    mul BL              ;AL = AL * 10
    add AL, n2[1]       ;AL = decena*10 + unidad
    mov n2, AL          ;guarda el numero real en n1
    
    ; Sumar los dos valores y mostrar con PRINT_NUM
    lea dx,msgResultado
    call mensaje 
    mov al, n1
    add al, n2
    mov ah, 0
    call PRINT_NUM      ;imprime el número completo (por ejemplo, 100)
    call esperar
    jmp Menu            ;opcional, para volver al menu

;inicio del juego ping pong
Juego:                 
    
    ;cargando en la pantalla el modo video 
    mov ah, 00h                      ;establecer modo de video.
    mov al, 03h                      ;modo texto (80 columnas x 25 filas)
    int 10h                          ;interrupcion video
    call color 
    
    mov Puntaje_Jugador_Uno, 00h      ;puntaje en cero 
    mov Puntaje_Jugador_Dos, 00h      ;puntaje en cero 
   
    ;Mostrara el texto (NO EL PUNTAJE)
    call Texto_Puntaje_Jugador
    
    Ciclo_Tiempo:
        
        call Borrar_Pelota           ;pone la pelota en su posicion anterior                  
        
        call mover_pelota            ;movimiento de pelota
        
        call dibujar_pelota          ;dibuja la nueva posicion de la pelotita
                     
        call mover_paleta             ;movimiento de barra
                
        call dibujar_paleta           ;dibujar barra
                
        call puntaje_jugador         ;puntaje de jugador
        
        mov cl, Puntaje_Ganador
        cmp Puntaje_jugador_Uno, cl  ;salta si el jugador 1 tiene el puntaje ganador
        je  Fin_Juego  
        
        mov cl, Puntaje_Ganador
        cmp Puntaje_jugador_Dos, cl  ;salta si el jugador 2 tiene el puntaje ganador
        je  Fin_Juego  
        
        jmp Ciclo_Tiempo 
        
    Fin_Juego:
            
        ; cargando la pantalla
        mov ah, 00h                  ;establecer modo de video
        mov al, 03h                  ;modo texto (80 columnas x 25 filas)
        int 10h
        
                
        lea dx, Texto_fin_juego      ;muestra el texto de fin del juego
        call mensaje
        
        mov cl, Puntaje_ganador
        cmp Puntaje_jugador_uno, cl   ;compara si el jugador 1 gano
        je  jugador_uno_gana          ;mostrar texto de: jugador 1 gana
 
        ;si jugador 1 no gana muestra texto de jugador 2 gana
        lea dx, Texto_gana_jug2       ;mostrar jugador 2 gana
        call mensaje
        
        jmp salir_o_reiniciar         ;saltar para que no se imprima texto jugador 1

;mostrar texto de jugador 1 gana
jugador_uno_gana:
            lea dx, Texto_gana_jug1
            call mensaje
            
;mostrar texto para reiniciar
salir_o_reiniciar:
            lea dx, Texto_reiniciar
            call mensaje
            
            mov ah, 08h                ;esperar tecla, ASCII en AL y no se ve en pantalla
            int 21h
    
            cmp al, 79h                ;si la tecla es y (minuscula) salta
            je Juego
;salir del programa
;    mov ax, 4c00h
;    int 21h
            
preguntar:
    lea dx, msgSalir
    call mensaje   
    call esperar        ;espera tecla
    cmp al,27           ;si es ESC sale del programa
    je salir            ;sale 
    jmp menu            ;regresa al menu

salir:
    mov ah, 4Ch
    int 21h


; ===========================================
;   PROCEDIMIENTOS DEL JUEGO
; ===========================================

proc Dibujar_Pelota 
    mov dh, Pelota_y       ;establecer fila (y)
    mov dl, Pelota_x       ;establecer columna (x)
    mov bh, 00h            ;numero de pagina
    mov ah, 02h            ;establecer posicion del cursor
    int 10h

    mov ah, 0eh            ;imprimir caracter
    mov al, 03h            ;forma de la pelota
    mov bh, 00h
    int 10h

    ret
endp Dibujar_Pelota 
;---------------------------------------------------

proc borrar_pelota 
    mov dh, Pelota_y       ;fila de la pelota
    mov dl, Pelota_x       ;columna de la pelota
    mov bh, 00h
    mov ah, 02h            ;establecer cursor
    int 10h

    mov ah, 0eh
    mov al, ' '            ;imprimir espacio para borrar
    mov bh, 00h
    int 10h

    ret
endp borrar_pelota 
;---------------------------------------------------

proc mover_pelota   
        
    mov al, Aumento_posicion_x        ;cambiar posicion en x
    add Pelota_x, al 
    
    mov al, Aumento_posicion_y        ;cambiar posicion en y
    add Pelota_y, al
     
    ;comprobandro colision con paleta derecha
    mov al, Paleta_der_x
    cmp Pelota_x, al
    jl revisar_paleta_izq             ;si pelota_x es menor que la paleta en x    
                                                                              
    mov bl, Paleta_der_y
    mov cx, Tamano_paleta
  
colision_paleta_der_check:            ;ciclo sobre el tamano de la paleta
        mov Colision_paleta_izq_y, bl
        cmp Pelota_y, bl              ;si pelota_y coincide con paleta, revertir direccion
        je rebote_paleta_izq
        inc bl
        loop colision_paleta_der_check

revisar_paleta_izq:
    ; revisando colision con paleta izquierda
    mov al, Paleta_izq_x
    cmp Pelota_x, al
    jg otras_colisiones               ;si pelota_x es mayor que la paleta en x    
                                                                              
    mov bl, Paleta_izq_y
    mov cx, Tamano_paleta
    
colision_paleta_izq_check:            ;ciclo sobre el tamano de la paleta
        mov Colision_paleta_izq_x, bl
        cmp Pelota_y, bl              ;si pelota_y coincide con paleta, revertir direccion
        je rebote_paleta_der
        inc bl
        loop colision_paleta_izq_check
    
    
otras_colisiones:  
   
    ;revisando colision en eje x
    cmp Pelota_x, 0                   ;si pelota_x < 0
    jl rebote_x_reinicio_izq
    
    mov al, Ancho_ventana
    cmp Pelota_x, al                  ;si pelota_x > limite derecho
    jg rebote_x_reinicio_der

    ;revisando colision en eje y
    cmp Pelota_y, 0                   ;si pelota_y < 0
    jl rebote_y_arriba
    
    mov al, Alto_ventana
    cmp Pelota_y, al                  ;si pelota_y > limite inferior
    jg rebote_y_abajo
    
    ret
 
    
;manejo de rebotes
        
rebote_x_reinicio_izq:
        inc Puntaje_jugador_dos       ;sumar punto a jugador 2 si la pelota llega al borde izq
        mov al, Reinicio_x            ;reiniciar posicion en x
        mov Pelota_x, al
        mov al, Reinicio_y
        mov Pelota_y, al
        ret
               
rebote_x_reinicio_der:
        inc Puntaje_jugador_uno       ;sumar punto a jugador 1 si la pelota llega al borde der
        mov al, Reinicio_x            ;reiniciar posicion en x
        mov Pelota_x, al
        mov al, Reinicio_y
        mov Pelota_y, al
        ret
        
;revertir la direccion y establecer nueva posicion
    
rebote_y_arriba:
        neg Aumento_posicion_y
        mov Pelota_y, 0
        ret
    
rebote_y_abajo:
        neg Aumento_posicion_y
        mov al, Alto_ventana
        mov Pelota_y, al
        ret

;manejando rebote con paleta izquierda    
rebote_paleta_izq:    
        neg Aumento_posicion_x                 ;cambiar direccion en eje x
        mov al, Colision_paleta_izq_y
        mov Pelota_y, al
        mov al, Paleta_der_x                   ;posicionar pelota donde choco
        mov Pelota_x, al                       ;con la paleta derecha        
        
        jmp revisar_paleta_izq                 ;volver a revisar paleta izq
        
        
;manejando rebote con paleta derecha    
rebote_paleta_der:    
        neg Aumento_posicion_x                 ;cambiar direccion en eje x
        mov al, Colision_paleta_izq_x
        mov Pelota_y, al
        mov al, Paleta_izq_x                   ;posicionar pelota donde choco
        mov Pelota_x, al                       ;con la paleta izquierda        
        
        jmp otras_colisiones                   ;continuar con otras colisiones
                                                 
    
endp mover_pelota 

;---------------------------------------------------

proc dibujar_paleta 
    
    ;dibujando barra izquierda
    mov dh, Paleta_izq_y          ;establecer fila (eje y)
    mov dl, Paleta_izq_x          ;establecer columna (eje x)
    mov cx, Tamano_paleta         ;tamanio de la paleta 

dibujar_cuerpo_izq:
        ; establecer posicion del cursor
        mov ah, 02h               ;funcion: establecer posicion del cursor
        mov bh, 00h               ;numero de pagina
        int 10h
    
        ;imprimir caracter
        mov ah, 0eh               ;funcion: imprimir caracter
        mov al, 02h               ;caracter a imprimir
        mov bh, 00h               ;numero de pagina
        int 10h
    
        inc dh                   
        loop dibujar_cuerpo_izq 
                
;---------------------------------------------------
    
    ;dibujando barra derecha
    
    ;establecer posicion del cursor
    mov dh, Paleta_der_y          ;establecer fila (eje y)
    mov dl, Paleta_der_x          ;establecer columna (eje x)
    mov cx, Tamano_paleta         ;tamano de la paleta

dibujar_cuerpo_der:
        
        mov ah, 02h               ;funcion: establecer posicion del cursor
        mov bh, 00h               ;numero de pagina
        int 10h
    
        ;imprimir caracter
        mov ah, 0eh               ;funcion: imprimir caracter
        mov al, 02h               ;caracter a imprimir
        mov bh, 00h               ;numero de pagina
        int 10h
    
        inc dh                 
        loop dibujar_cuerpo_der
        
    ret

endp dibujar_paleta 

;---------------------------------------------------

proc mover_paleta 
    
    mov ah, 01h                   ;revisar si alguna tecla esta presionada
    int 16h                       ;interrupcion para revisar teclas
    jz salida                     ;si zf=1 significa que no hay tecla presionada
                            
    mov ah, 00h                   ;obtener valor ascii de la tecla presionada
    int 16h                       ;queda guardado en al
    
    
    ;revisando control de paleta izquierda
    cmp al, 77h                   ;si tecla "w" (paleta izquierda arriba)
    je mover_paleta_izq_arriba
    
    cmp al, 73h                   ;si tecla "s" (paleta izquierda abajo)
    je mover_paleta_izq_abajo
    
    
    ;revisando control de paleta derecha
    cmp al, 6fh                   ;si tecla "o" (paleta derecha arriba)
    je mover_paleta_der_arriba
    
    cmp al, 6ch                   ;si tecla "l" (paleta derecha abajo)
    je mover_paleta_der_abajo
        
    
salida:
    ret
    
;---------------------------------------------------  
 
;manejando paleta izquierda
                                                 
mover_paleta_izq_arriba:
    
        call remover_paleta_izq        ;eliminar paleta anterior
        
        mov al, Velocidad_paleta
        sub Paleta_izq_y, al           ;disminuir posicion en y
        
        cmp Paleta_izq_y, 00h
        jl sostener_paleta_izq_arriba  ;si y < 0, detener limite
        ret
        
sostener_paleta_izq_arriba:
        mov Paleta_izq_y, 00h          ;limitar en y = 0
        ret
        
mover_paleta_izq_abajo:
    
        call remover_paleta_izq
        
        mov al, Velocidad_paleta
        add Paleta_izq_y, al
        
        cmp Paleta_izq_y, 13h
        jg sostener_paleta_izq_abajo
        ret
        
sostener_paleta_izq_abajo:
        mov Paleta_izq_y, 14h
        ret            

;---------------------------------------------------

;manejando paleta derecha
      
mover_paleta_der_arriba:
    
        call remover_paleta_der         ;eliminar paleta derecha anterior
        
        mov al, Velocidad_paleta
        sub Paleta_der_y, al            ;disminuir y
        
        cmp Paleta_der_y, 00h
        jl sostener_paleta_der_arriba   ;si y < 0, detener limite
        ret
        
sostener_paleta_der_arriba:
        mov Paleta_der_y, 00h           ;limitar en 0
        ret
        
mover_paleta_der_abajo:
    
        call remover_paleta_der
        
        mov al, Velocidad_paleta
        add Paleta_der_y, al
        
        cmp Paleta_der_y, 13h
        jg sostener_paleta_der_abajo
        ret
        
sostener_paleta_der_abajo:
        mov Paleta_der_y, 14h
        ret
                                                         
endp mover_paleta 
          
;---------------------------------------------------
proc remover_paleta_izq 
    
    ;establecer posicion del cursor
    mov dh, Paleta_izq_y          ;establecer fila (eje y)
    mov dl, Paleta_izq_x          ;establecer columna (eje x)
    mov cx, Tamano_paleta         ;tamanio de la paleta

remover_cuerpo_izq:
        
        mov ah, 02h               ;funcion: establecer posicion del cursor
        mov bh, 00h               ;numero de pagina
        int 10h
    
        ;imprimir caracter para borrar
        mov ah, 0eh               ;funcion: imprimir caracter
        mov al, " "               ;caracter espacio para borrar
        mov bh, 00h               ;numero de pagina
        int 10h
    
        inc dh                   
        loop remover_cuerpo_izq
        
    ret
    
endp remover_paleta_izq 

;---------------------------------------------------
proc remover_paleta_der  
    
    ;establecer posicion del cursor
    mov dh, Paleta_der_y          ;establecer fila (eje y)
    mov dl, Paleta_der_x          ;establecer columna (eje x)
    mov cx, Tamano_paleta         ;tamanio de la paleta

remover_cuerpo_der:
        
        mov ah, 02h               ;funcion: establecer posicion del cursor
        mov bh, 00h               ;numero de pagina
        int 10h
    
        ;imprimir caracter para borrar
        mov ah, 0eh               ;funcion: imprimir caracter
        mov al, " "               ;caracter espacio para borrar
        mov bh, 00h               ;numero de pagina
        int 10h
    
        inc dh                 
        loop remover_cuerpo_der
        
    ret
    
endp remover_paleta_der 
;---------------------------------------------------
proc texto_puntaje_jugador  
    
    ;texto del jugador uno
    
    ;establecer posicion del cursor
    mov dh, Texto_jugador_uno_y       ;establecer fila (eje y)
    mov dl, Texto_jugador_uno_x       ;establecer columna (eje x)
    
    mov ah, 02h                       ;funcion: establecer posicion del cursor
    mov bh, 00h                       ;numero de pagina
    int 10h
    
    ; imprimir cadena de texto
    lea dx, Texto_jugador_uno         ;cargar texto del jugador uno
    call mensaje
        
done_printing_one:
        
;---------------------------------------------------
        
    ;texto del jugador dos
    
    ;establecer posicion del cursor
    mov dh, Texto_jugador_dos_y       ;establecer fila (eje y)
    mov dl, Texto_jugador_dos_x       ;establecer columna (eje x)
    
    mov ah, 02h                       ;funcion: establecer posicion del cursor
    mov bh, 00h                       ;numero de pagina
    int 10h
    
    ; imprimir cadena de texto
    lea dx, Texto_jugador_dos         ;cargar texto del jugador dos
    call mensaje
            
    ret
        
endp texto_puntaje_jugador 

;---------------------------------------------------
proc puntaje_jugador 
    
    ; puntaje del jugador uno
    
    ; establecer posicion del cursor
    mov dh, Puntaje_jugador_uno_y     ;establecer fila (eje y)
    mov dl, Puntaje_jugador_uno_x     ;establecer columna (eje x)
    
    mov ah, 02h                       ;funcion: establecer posicion del cursor
    mov bh, 00h                       ;numero de pagina
    int 10h
    
    mov al, Puntaje_jugador_uno
    add al, 30h                       ;convertir a ascii ('0' = 30h)

    mov ah, 0eh                       ;imprimir caracter en la posicion del cursor
    int 10h 
    
    ;---------------------------------------------------
    
    ; puntaje del jugador dos
    
    ; establecer posicion del cursor
    mov dh, Puntaje_jugador_dos_y     ;establecer fila (eje y)
    mov dl, Puntaje_jugador_dos_x     ;establecer columna (eje x)
    
    mov ah, 02h                       ;funcion: establecer posicion del cursor
    mov bh, 00h                       ;numero de pagina
    int 10h
    
    mov al, Puntaje_jugador_dos
    add al, 30h                       ;convertir a ascii ('0' = 30h)

    mov ah, 0eh                       ;imprimir caracter en la posicion del cursor
    int 10h
           
    ret
        
endp puntaje_jugador 

 

;---------------------------------------------
;  Procedimiento: PIDE NUMERO DE NUEVO
;---------------------------------------------    
proc numero1_invalido
    lea dx, msgError    ;Mostrar mensaje de error
    call mensaje
    jmp suma            ;Volver a pedir número 
    ret 
endp numero1_invalido  

;---------------------------------------------
;  Procedimiento: ESPERA TECLA 
;---r------------------------------------------
Proc Esperar
    mov ah,0h          ;espera pulsacion de 1 tecla
    int 16h
    ret
endp Esperar
;---------------------------------------------
;  Procedimiento: imprimir mensaje            
;---------------------------------------------
proc mensaje
    mov ah,9
    int 21h
    ret
endp mensaje 
;---------------------------------------------
;  Procedimiento: PEDIR DATO 
;---------------------------------------------
proc pideDato
    mov ah,1          ;aqui pide instruccion y espera al numero lo guara en al
    int 21h       
    ret
endp
;---------------------------------------------
;  Procedimiento: MUESTRA CARACTER 
;---------------------------------------------
proc mostrar
    mov ah, 02h       ;Funcion imprimir un caracter
    int 21h           ;Muestra en pantalla
    ret
endp mostrar 
;-----------------------------------------------
;  Procedimiento: CAMBIA EL COLOR A LA PANTALLA 
;-----------------------------------------------
proc color
    mov ah, 06h       ;permite llenar la región con un color
    mov al, 00  
    mov bh, 71h       ;fondo blanco(7) con primer plano azul (1) 
    mov cx, 0000h     ;reglon y columnas iniciales 
    mov dx, 184fh     ;reglon y columnas finales
    int 10h
    ret  
endp color 
        
end
