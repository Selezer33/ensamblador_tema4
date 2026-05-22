; Programa: Sucesion de Fibonacci Iterativa
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Muestra los primeros n terminos de la serie de Fibonacci.
; Descripcion: Recorre la serie con variables temporales: actual, siguiente y suma.
; Plataforma: Windows x64 con NASM, enlazado contra la biblioteca C.
; Entradas: cantidad de terminos solicitada por el usuario, en el rango 1-46.
; Salidas: terminos de Fibonacci separados por coma.

bits 64                         ; genera instrucciones para modo de 64 bits
default rel                     ; usa direcciones relativas para etiquetas

; Funciones externas usadas para entrada, salida y pausa.
extern printf
extern scanf
extern fflush
extern system
global main

section .data
    ; Limites para evitar desbordamiento en enteros de 32 bits.
    MIN_TERMINOS equ 1
    MAX_TERMINOS equ 46

    ; Cadenas de entrada, salida y formatos para printf/scanf.
    mensaje_pedir db "Ingrese cuantos terminos de Fibonacci desea (1-46): ", 0
    formato_entero db "%d", 0
    formato_numero db "%d", 0
    formato_coma db ", ", 0
    salto_linea db 10, 0
    mensaje_error db "Cantidad invalida. Se usaran 10 terminos.", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Lugar donde scanf guarda la cantidad solicitada.
    cantidad resd 1

section .text
main:
    ; Guardar registros no volatiles y reservar espacio requerido por Win64.
    push rbx
    push rsi
    push rdi
    push r12
    sub rsp, 40

    ; Pedir la cantidad de terminos.
    lea rcx, [mensaje_pedir]
    xor eax, eax
    call printf

    ; Leer un entero desde teclado.
    lea rcx, [formato_entero]
    lea rdx, [cantidad]
    xor eax, eax
    call scanf

    ; Revisar que la cantidad este en el rango permitido.
    mov eax, [cantidad]
    cmp eax, MIN_TERMINOS
    jl usar_cantidad_default
    cmp eax, MAX_TERMINOS
    jg usar_cantidad_default
    jmp iniciar_fibonacci

usar_cantidad_default:
    ; Si la entrada no sirve, se toma 10 como valor seguro.
    lea rcx, [mensaje_error]
    xor eax, eax
    call printf
    mov dword [cantidad], 10

iniciar_fibonacci:
    ; Inicializacion de la serie: 0, 1, 1, 2...
    xor ebx, ebx                ; ebx = termino actual
    mov esi, 1                  ; esi = siguiente termino
    mov edi, 1                  ; edi = contador de terminos impresos
    mov r12d, [cantidad]        ; r12d = total solicitado

ciclo_fibonacci:
    ; Imprimir terminos hasta llegar a la cantidad solicitada.
    cmp edi, r12d
    jg terminar_fibonacci       ; termina cuando contador > cantidad

    ; printf("%d", actual)
    lea rcx, [formato_numero]
    mov edx, ebx
    xor eax, eax
    call printf

    ; Evitar la coma despues del ultimo termino.
    cmp edi, r12d
    je calcular_siguiente
    lea rcx, [formato_coma]
    xor eax, eax
    call printf

calcular_siguiente:
    ; Avanzar la ventana: actual = siguiente, siguiente = actual + siguiente.
    mov eax, ebx
    add eax, esi                ; suma = actual + siguiente
    mov ebx, esi
    mov esi, eax
    inc edi
    jmp ciclo_fibonacci

terminar_fibonacci:
    ; Imprimir salto final y pausar consola.
    lea rcx, [salto_linea]
    xor eax, eax
    call printf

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
