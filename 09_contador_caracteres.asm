; Programa: Analizador de Cadenas Alfanumericas
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Cuenta vocales, consonantes y digitos dentro de una frase.
; Descripcion: Recorre la cadena caracter por caracter usando rangos ASCII.
; Plataforma: Windows x64 con NASM y funciones de la biblioteca C.
; Entradas: frase de hasta 127 caracteres.
; Salidas: total de vocales, consonantes y digitos.

bits 64                         ; codigo de 64 bits
default rel                     ; direccionamiento relativo para etiquetas

; Funciones externas para entrada, salida y pausa.
extern printf
extern scanf
extern fflush
extern system
global main

section .data
    ; Tamano del buffer de frase.
    TAM_FRASE equ 128

    ; Formato "%127[^\n]" lee una linea hasta salto de linea con limite de tamano.
    mensaje_pedir db "Ingrese una frase: ", 0
    formato_frase db "%127[^", 10, "]", 0
    formato_salida db "Vocales: %d", 10, "Consonantes: %d", 10, "Digitos: %d", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Buffer donde se guarda la frase capturada.
    frase resb TAM_FRASE

section .text
main:
    ; Guardar registros usados y reservar shadow space.
    push rbx
    push rsi
    push rdi
    push r12
    sub rsp, 40

    ; Pedir la frase.
    lea rcx, [mensaje_pedir]
    xor eax, eax
    call printf

    ; Leer la frase completa hasta Enter.
    lea rcx, [formato_frase]
    lea rdx, [frase]
    xor eax, eax
    call scanf

    ; Inicializar puntero y contadores.
    lea rsi, [frase]            ; rsi = puntero al caracter actual
    xor ebx, ebx                ; ebx = contador de vocales
    xor edi, edi                ; edi = contador de consonantes
    xor r12d, r12d              ; r12d = contador de digitos

analizar_caracter:
    ; Leer caracter actual y terminar si es el byte nulo.
    mov al, [rsi]
    cmp al, 0
    je imprimir_conteos         ; termina al encontrar fin de cadena

    ; Primero revisar si el caracter es un digito ASCII.
    cmp al, '0'
    jb revisar_letra
    cmp al, '9'
    ja revisar_letra
    inc r12d
    jmp siguiente_caracter

revisar_letra:
    ; Descartar caracteres que no esten en rangos de letras ASCII.
    cmp al, 'A'
    jb siguiente_caracter
    cmp al, 'Z'
    jbe convertir_a_minuscula
    cmp al, 'a'
    jb siguiente_caracter
    cmp al, 'z'
    ja siguiente_caracter
    jmp clasificar_letra

convertir_a_minuscula:
    ; Normalizar mayusculas para comparar solo contra vocales minusculas.
    add al, 32                  ; convierte A-Z a a-z usando la diferencia ASCII

clasificar_letra:
    ; Comparar contra cada vocal; si no coincide, es consonante.
    cmp al, 'a'
    je contar_vocal
    cmp al, 'e'
    je contar_vocal
    cmp al, 'i'
    je contar_vocal
    cmp al, 'o'
    je contar_vocal
    cmp al, 'u'
    je contar_vocal
    inc edi
    jmp siguiente_caracter

contar_vocal:
    ; Incrementar contador de vocales.
    inc ebx

siguiente_caracter:
    ; Avanzar al siguiente byte de la cadena.
    inc rsi
    jmp analizar_caracter

imprimir_conteos:
    ; Imprimir tres enteros: vocales, consonantes y digitos.
    lea rcx, [formato_salida]
    mov edx, ebx
    mov r8d, edi
    mov r9d, r12d
    xor eax, eax
    call printf

    ; Limpiar salida, pausar consola y restaurar registros.
    xor ecx, ecx
    call fflush                  ; vacia la salida antes de mostrar la pausa
    lea rcx, [comando_pausa]
    call system                  ; pausa para que el .exe no se cierre al abrirlo con doble clic

    xor eax, eax                 ; valor de retorno 0
    add rsp, 40
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
