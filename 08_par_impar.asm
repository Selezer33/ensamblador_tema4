; Programa: Comprobacion de Paridad por Bits
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Determina si un numero de un digito es par o impar.
; Descripcion: Aplica una mascara AND con 1 para revisar el bit menos significativo.
; Plataforma: Windows x64 con NASM y funciones de la biblioteca C.
; Entradas: numero entero capturado por teclado.
; Salidas: mensaje "Es par" o "Es impar".

bits 64                         ; codigo para modo de 64 bits
default rel                     ; direccionamiento relativo para variables

; Funciones externas para entrada, salida y pausa.
extern printf
extern scanf
extern fflush
extern system
global main

section .data
    ; Mascara que conserva solo el bit menos significativo.
    MASCARA_PARIDAD equ 1

    ; Mensajes y formato de lectura.
    mensaje_pedir db "Ingrese un numero de un digito: ", 0
    formato_entero db "%d", 0
    mensaje_par db "Es par", 10, 0
    mensaje_impar db "Es impar", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Variable de entrada.
    numero resd 1

section .text
main:
    ; Reservar shadow space y mantener alineacion de pila para llamadas C.
    sub rsp, 40

    ; Solicitar el numero.
    lea rcx, [mensaje_pedir]
    xor eax, eax
    call printf

    ; Leer el entero ingresado.
    lea rcx, [formato_entero]
    lea rdx, [numero]
    xor eax, eax
    call scanf

    ; El bit 0 indica paridad: 0 = par, 1 = impar.
    mov eax, [numero]
    and eax, MASCARA_PARIDAD    ; revisa el bit menos significativo
    cmp eax, 0
    je imprimir_par

    ; Si el resultado del AND fue 1, el numero es impar.
    lea rcx, [mensaje_impar]
    xor eax, eax
    call printf
    jmp fin_programa

imprimir_par:
    ; Si el resultado del AND fue 0, el numero es par.
    lea rcx, [mensaje_par]
    xor eax, eax
    call printf

fin_programa:
    ; Limpiar salida, pausar consola y regresar 0.
    xor ecx, ecx
    call fflush                  ; vacia la salida antes de mostrar la pausa
    lea rcx, [comando_pausa]
    call system                  ; pausa para que el .exe no se cierre al abrirlo con doble clic

    xor eax, eax                 ; valor de retorno 0
    add rsp, 40
    ret
