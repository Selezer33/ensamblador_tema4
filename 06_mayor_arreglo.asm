; Programa: Busqueda del Numero Mayor en un Arreglo Unidimensional
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Recorre un arreglo predefinido y muestra el valor maximo.
; Descripcion: Usa un acumulador que se actualiza solo si el elemento actual es mayor.
; Plataforma: Windows x64 con NASM y funciones de la biblioteca C.
; Entradas: arreglo fijo declarado en la seccion .data.
; Salidas: numero mayor encontrado.

bits 64                         ; instrucciones de 64 bits
default rel                     ; direccionamiento relativo para variables

; Funciones externas de salida y pausa.
extern printf
extern fflush
extern system
global main

section .data
    ; Cantidad de elementos del arreglo.
    LONGITUD_ARREGLO equ 8

    ; Datos a analizar y mensajes del programa.
    arreglo dd 14, 3, 27, 9, 41, 18, 6, 35
    mensaje_salida db "El numero mayor del arreglo es: %d", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Variable auxiliar para pasar el resultado a printf.
    mayor resd 1

section .text
main:
    ; Guardar registros no volatiles y reservar shadow space.
    push rbx
    push rsi
    sub rsp, 40

    ; Tomar el primer elemento como maximo inicial.
    lea rdx, [arreglo]          ; rdx = base del arreglo para indexar en 64 bits
    mov ebx, [rdx]              ; ebx = acumulador con el primer elemento
    mov esi, 1                  ; esi = indice actual

recorrer_arreglo:
    ; Recorrer desde el segundo elemento hasta el final.
    cmp esi, LONGITUD_ARREGLO
    jge imprimir_mayor          ; termina al recorrer todos los elementos

    ; Cargar elemento actual y compararlo contra el maximo guardado.
    mov eax, [rdx + rsi * 4]
    cmp eax, ebx
    jle siguiente_elemento
    mov ebx, eax                ; actualiza el maximo si el elemento actual es mayor

siguiente_elemento:
    ; Avanzar al siguiente indice del arreglo.
    inc esi
    jmp recorrer_arreglo

imprimir_mayor:
    ; Guardar el maximo y mostrarlo con printf.
    mov [mayor], ebx
    lea rcx, [mensaje_salida]
    mov edx, [mayor]
    xor eax, eax
    call printf

    ; Limpiar salida, pausar consola y restaurar registros.
    xor ecx, ecx
    call fflush                  ; vacia la salida antes de mostrar la pausa
    lea rcx, [comando_pausa]
    call system                  ; pausa para que el .exe no se cierre al abrirlo con doble clic

    xor eax, eax                 ; valor de retorno 0
    add rsp, 40
    pop rsi
    pop rbx
    ret
