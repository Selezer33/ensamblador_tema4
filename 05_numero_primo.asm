; Programa: Identificador de Numeros Primos
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Indica si un numero mayor a 1 es primo o compuesto.
; Descripcion: Prueba divisores desde 2 hasta que divisor*divisor sea mayor al numero.
; Plataforma: Windows x64 con NASM y funciones de la biblioteca C.
; Entradas: numero entero sin signo.
; Salidas: mensaje de primo o compuesto.

bits 64                         ; codigo para 64 bits
default rel                     ; direccionamiento relativo a etiquetas

; Funciones externas usadas por el programa.
extern printf
extern scanf
extern fflush
extern system
global main

section .data
    ; Primer divisor posible para probar primalidad.
    DIVISOR_INICIAL equ 2

    ; Mensajes de entrada y salida.
    mensaje_pedir db "Ingrese un numero entero mayor a 1: ", 0
    formato_entero db "%u", 0
    mensaje_primo db "El numero es primo", 10, 0
    mensaje_compuesto db "El numero es compuesto", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Variable donde se almacena el numero capturado.
    numero resd 1

section .text
main:
    ; Guardar registros usados y reservar shadow space.
    push rbx
    push rsi
    push r12
    sub rsp, 32

    ; Solicitar el numero al usuario.
    lea rcx, [mensaje_pedir]
    xor eax, eax
    call printf

    ; Leer el valor como entero sin signo.
    lea rcx, [formato_entero]
    lea rdx, [numero]
    xor eax, eax
    call scanf

    ; Los numeros menores que 2 no se consideran primos.
    mov ebx, [numero]
    cmp ebx, 2
    jb marcar_compuesto

    ; Iniciar prueba de divisores.
    mov esi, DIVISOR_INICIAL
    mov r12d, 1                 ; r12d = 1 si sigue siendo primo

probar_divisor:
    ; Si divisor^2 es mayor al numero, ya no hay divisores posibles.
    mov eax, esi
    imul eax, esi               ; calcula divisor * divisor para limitar el ciclo
    cmp eax, ebx
    ja mostrar_resultado

    ; Dividir numero entre divisor y revisar residuo.
    mov eax, ebx
    xor edx, edx
    mov ecx, esi
    div ecx                     ; divide numero entre divisor; si residuo es 0, es compuesto
    cmp edx, 0
    je marcar_compuesto

    ; Probar el siguiente divisor.
    inc esi
    jmp probar_divisor

marcar_compuesto:
    ; Bandera en 0 significa que no es primo.
    xor r12d, r12d

mostrar_resultado:
    ; Elegir el mensaje final segun la bandera.
    cmp r12d, 1
    jne imprimir_compuesto

    lea rcx, [mensaje_primo]
    xor eax, eax
    call printf
    jmp fin_programa

imprimir_compuesto:
    lea rcx, [mensaje_compuesto]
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
