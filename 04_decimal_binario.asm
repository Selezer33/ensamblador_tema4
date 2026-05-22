; Programa: Conversor Base 10 a Base 2
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Convierte un entero decimal positivo a su representacion binaria.
; Descripcion: Usa divisiones sucesivas entre 2 y despues imprime residuos al reves.
; Plataforma: Windows x64 con NASM y funciones de la biblioteca C.
; Entradas: numero decimal sin signo.
; Salidas: representacion binaria del numero capturado.

bits 64                         ; codigo para modo de 64 bits
default rel                     ; referencias relativas a RIP

; Funciones externas para entrada, salida y pausa.
extern printf
extern scanf
extern putchar
extern fflush
extern system
global main

section .data
    ; Constantes del algoritmo de conversion.
    BASE_BINARIA equ 2
    TAM_BITS     equ 32
    SALTO        equ 10

    ; Mensajes y formato de lectura.
    mensaje_pedir db "Ingrese un numero entero positivo: ", 0
    formato_entero db "%u", 0
    mensaje_salida db "Binario: ", 0
    mensaje_cero db "0", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; numero guarda la entrada; bits_guardados almacena residuos como caracteres.
    numero resd 1
    bits_guardados resb TAM_BITS

section .text
main:
    ; Guardar registros y reservar shadow space.
    push rbx
    push rsi
    push rdi
    sub rsp, 32

    ; Pedir el numero decimal.
    lea rcx, [mensaje_pedir]
    xor eax, eax
    call printf

    ; scanf("%u", &numero)
    lea rcx, [formato_entero]
    lea rdx, [numero]
    xor eax, eax
    call scanf

    ; Mostrar etiqueta de salida antes del resultado.
    lea rcx, [mensaje_salida]
    xor eax, eax
    call printf

    ; Caso especial: el binario de 0 es 0.
    mov ebx, [numero]
    cmp ebx, 0
    jne convertir_decimal

    lea rcx, [mensaje_cero]
    xor eax, eax
    call printf
    jmp fin_programa

convertir_decimal:
    ; ESI cuenta cuantos residuos se guardaron en el arreglo.
    xor esi, esi                ; esi = cantidad de residuos guardados
    lea rdi, [bits_guardados]   ; rdi = base del arreglo de residuos

ciclo_divisiones:
    ; Dividir repetidamente entre 2 hasta que el cociente sea 0.
    cmp ebx, 0
    je imprimir_binario

    mov eax, ebx
    xor edx, edx
    mov ecx, BASE_BINARIA
    div ecx                     ; divide EDX:EAX entre 2; residuo queda en EDX

    ; Convertir el residuo 0/1 a caracter ASCII y guardarlo.
    add dl, '0'
    mov [rdi + rsi], dl
    inc esi
    mov ebx, eax
    jmp ciclo_divisiones

imprimir_binario:
    ; Los residuos se guardaron de derecha a izquierda, por eso se imprimen al reves.
    dec esi

imprimir_residuo:
    cmp esi, 0
    jl imprimir_salto
    movzx ecx, byte [rdi + rsi]
    call putchar
    dec esi
    jmp imprimir_residuo

imprimir_salto:
    ; Terminar la linea del resultado.
    mov ecx, SALTO
    call putchar

fin_programa:
    ; Limpiar salida, pausar consola y regresar 0.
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
