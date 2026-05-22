; Programa: Alternador de Caso (Case Converter)
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Convierte una cadena predefinida de mayusculas a minusculas.
; Descripcion: Recorre la cadena y suma 32 a cada letra mayuscula ASCII.
; Plataforma: Windows x64 con NASM y funciones de la biblioteca C.
; Entradas: texto fijo declarado en .data.
; Salidas: texto copiado en minusculas cuando corresponde.

bits 64                         ; codigo para modo de 64 bits
default rel                     ; direccionamiento relativo para etiquetas

; Funciones externas para salida y pausa.
extern printf
extern fflush
extern system
global main

section .data
    ; Tamano del buffer de destino y diferencia entre mayusculas/minusculas ASCII.
    TAM_TEXTO equ 80
    DIFERENCIA_ASCII equ 32

    ; Texto de origen y formato para imprimir el resultado.
    texto_original db "LENGUAJES Y AUTOMATAS II - CODIGO OBJETO", 0
    mensaje_salida db "Texto convertido: %s", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Buffer donde se copia el texto convertido.
    texto_convertido resb TAM_TEXTO

section .text
main:
    ; Guardar registros usados y reservar shadow space.
    push rbx
    push rsi
    push rdi
    sub rsp, 32

    ; RSI apunta al origen y RDI al destino.
    lea rsi, [texto_original]   ; rsi = origen
    lea rdi, [texto_convertido] ; rdi = destino

convertir_caracter:
    ; Leer caracter actual y terminar si se encontro el byte nulo.
    mov al, [rsi]
    cmp al, 0
    je finalizar_cadena

    ; Si esta entre 'A' y 'Z', convertirlo a minuscula.
    cmp al, 'A'
    jb copiar_caracter
    cmp al, 'Z'
    ja copiar_caracter
    add al, DIFERENCIA_ASCII    ; transforma mayuscula en minuscula

copiar_caracter:
    ; Copiar caracter convertido o sin cambios al destino.
    mov [rdi], al
    inc rsi
    inc rdi
    jmp convertir_caracter

finalizar_cadena:
    ; Agregar terminador nulo para que printf lo trate como cadena C.
    mov byte [rdi], 0

    ; Mostrar el texto convertido.
    lea rcx, [mensaje_salida]
    lea rdx, [texto_convertido]
    xor eax, eax
    call printf

    ; Limpiar salida, pausar consola y restaurar registros.
    xor ecx, ecx
    call fflush                  ; vacia la salida antes de mostrar la pausa
    lea rcx, [comando_pausa]
    call system                  ; pausa para que el .exe no se cierre al abrirlo con doble clic

    xor eax, eax                 ; valor de retorno 0
    add rsp, 32
    pop rdi
    pop rsi
    pop rbx
    ret
