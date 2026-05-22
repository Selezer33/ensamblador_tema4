; Programa: Validador de Cadenas Palindromas
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Determina si una palabra o numero se lee igual en ambos sentidos.
; Descripcion: Compara caracteres con dos punteros que avanzan hacia el centro.
; Plataforma: Windows x64 con NASM y biblioteca C.
; Entradas: una cadena sin espacios, con maximo 127 caracteres.
; Salidas: mensaje indicando si la cadena es palindromo o no.

bits 64                         ; codigo de 64 bits
default rel                     ; direccionamiento relativo para simbolos locales

; Funciones externas de la biblioteca C.
extern printf
extern scanf
extern strlen
extern fflush
extern system
global main

section .data
    ; Tamano maximo del buffer de entrada.
    TAM_CADENA equ 128

    ; Mensajes y formato de lectura con limite para evitar desbordamiento.
    mensaje_pedir db "Ingrese una palabra o numero sin espacios: ", 0
    formato_cadena db "%127s", 0
    mensaje_si db "Es palindromo", 10, 0
    mensaje_no db "No es palindromo", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Buffer donde se guarda la palabra capturada.
    cadena resb TAM_CADENA

section .text
main:
    ; Guardar registros usados y reservar shadow space.
    push rbx
    push rsi
    push r12
    sub rsp, 32

    ; Solicitar la cadena al usuario.
    lea rcx, [mensaje_pedir]
    xor eax, eax
    call printf

    ; Leer una cadena sin espacios.
    lea rcx, [formato_cadena]
    lea rdx, [cadena]
    xor eax, eax
    call scanf

    ; Calcular longitud para ubicar el indice derecho.
    lea rcx, [cadena]
    call strlen

    ; Preparar indices para comparar extremos.
    xor ebx, ebx                ; ebx = indice izquierdo
    mov esi, eax
    dec esi                     ; esi = indice derecho
    mov r12d, 1                 ; r12d = 1 si sigue siendo palindromo
    lea rdx, [cadena]           ; rdx = base de la cadena para indexar en 64 bits

comparar_caracteres:
    ; Si los indices se cruzan, no hubo diferencias.
    cmp ebx, esi
    jge mostrar_resultado       ; se llego al centro sin diferencias

    ; Comparar caracter izquierdo contra caracter derecho.
    mov al, [rdx + rbx]
    mov cl, [rdx + rsi]
    cmp al, cl
    jne marcar_no_palindromo

    ; Avanzar ambos indices hacia el centro.
    inc ebx
    dec esi
    jmp comparar_caracteres

marcar_no_palindromo:
    ; Una diferencia basta para marcar la cadena como no palindroma.
    xor r12d, r12d

mostrar_resultado:
    ; Seleccionar el mensaje segun la bandera r12d.
    cmp r12d, 1
    jne imprimir_no

    lea rcx, [mensaje_si]
    xor eax, eax
    call printf
    jmp fin_programa

imprimir_no:
    lea rcx, [mensaje_no]
    xor eax, eax
    call printf

fin_programa:
    ; Limpiar salida, pausar consola y restaurar registros.
    xor ecx, ecx
    call fflush                  ; vacia la salida antes de mostrar la pausa
    lea rcx, [comando_pausa]
    call system                  ; pausa para que el .exe no se cierre al abrirlo con doble clic

    xor eax, eax                 ; valor de retorno 0
    add rsp, 32
    pop r12
    pop rsi
    pop rbx
    ret
