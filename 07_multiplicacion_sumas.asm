; Programa: Multiplicacion Iterativa Basica
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Multiplica dos enteros no negativos usando solo sumas sucesivas.
; Descripcion: Suma el multiplicando al acumulador tantas veces como indique el multiplicador.
; Plataforma: Windows x64 con NASM y funciones de la biblioteca C.
; Entradas: multiplicando y multiplicador capturados por teclado.
; Salidas: producto calculado por sumas.

bits 64                         ; modo de 64 bits
default rel                     ; referencias relativas a etiquetas

; Funciones externas usadas para entrada, salida y pausa.
extern printf
extern scanf
extern fflush
extern system
global main

section .data
    ; Mensajes y formatos para interactuar con el usuario.
    mensaje_a db "Ingrese el multiplicando: ", 0
    mensaje_b db "Ingrese el multiplicador no negativo: ", 0
    formato_entero db "%d", 0
    formato_salida db "Producto: %d", 10, 0
    mensaje_error db "Multiplicador negativo. Se usara su valor absoluto.", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Variables de entrada y resultado.
    multiplicando resd 1
    multiplicador resd 1
    producto resd 1

section .text
main:
    ; Guardar registros no volatiles y reservar shadow space.
    push rbx
    push rsi
    push rdi
    sub rsp, 32

    ; Pedir y leer el multiplicando.
    lea rcx, [mensaje_a]
    xor eax, eax
    call printf

    lea rcx, [formato_entero]
    lea rdx, [multiplicando]
    xor eax, eax
    call scanf

    ; Pedir y leer el multiplicador.
    lea rcx, [mensaje_b]
    xor eax, eax
    call printf

    lea rcx, [formato_entero]
    lea rdx, [multiplicador]
    xor eax, eax
    call scanf

    ; Cargar operandos en registros para operar mas rapido.
    mov ebx, [multiplicando]
    mov esi, [multiplicador]
    cmp esi, 0
    jge iniciar_sumas

    ; Si el multiplicador es negativo, se usa su absoluto y se ajusta el signo.
    lea rcx, [mensaje_error]
    xor eax, eax
    call printf
    neg esi
    neg ebx

iniciar_sumas:
    ; El producto inicia en cero y se incrementa con sumas repetidas.
    xor edi, edi                ; edi = acumulador del producto

ciclo_sumas:
    ; Repetir mientras queden sumas pendientes.
    cmp esi, 0
    jle imprimir_producto       ; termina cuando el contador llega a cero
    add edi, ebx                ; suma sucesiva: acumulador += multiplicando
    dec esi
    jmp ciclo_sumas

imprimir_producto:
    ; Guardar el resultado y mostrarlo.
    mov [producto], edi
    lea rcx, [formato_salida]
    mov edx, [producto]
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
