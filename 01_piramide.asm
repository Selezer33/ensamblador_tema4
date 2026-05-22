; Programa: Generador de Piramide Centrada de Asteriscos
; Autor: Bogsb
; Fecha: 19/05/2026
; Proposito: Solicita una altura y dibuja una piramide centrada con asteriscos.
; Descripcion: Usa ciclos anidados para imprimir primero espacios y despues asteriscos.
; Plataforma: Windows x64 con NASM, usando funciones de la biblioteca C.
; Entradas: altura solicitada al usuario, limitada al rango 1-9.
; Salidas: piramide impresa en consola.

bits 64                         ; genera codigo para arquitectura de 64 bits
default rel                     ; permite direccionamiento relativo a RIP en etiquetas

; Funciones externas tomadas de la biblioteca C.
extern printf                   ; imprime cadenas con formato
extern scanf                    ; lee datos desde teclado
extern putchar                  ; imprime un solo caracter
extern fflush                   ; limpia el buffer de salida
extern system                   ; ejecuta el comando pause al final
global main                     ; punto de entrada visible para el enlazador

section .data
    ; Constantes usadas para validar la altura y dibujar la figura.
    ALTURA_MIN equ 1
    ALTURA_MAX equ 9
    ASTERISCO  equ '*'
    ESPACIO    equ ' '
    SALTO      equ 10

    ; Mensajes y formatos terminados en cero para las funciones de C.
    mensaje_pedir db "Ingrese la altura de la piramide (1-9): ", 0
    formato_entero db "%d", 0
    mensaje_error db "Altura invalida. Se usara 5.", 10, 0
    comando_pausa db "pause", 0

section .bss
    ; Variable donde scanf guarda la altura capturada.
    altura resd 1

section .text
main:
    ; Prologo: se guardan registros no volatiles y se reserva shadow space.
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    sub rsp, 32

    ; Mostrar la indicacion para el usuario.
    lea rcx, [mensaje_pedir]
    xor eax, eax
    call printf

    ; Leer la altura usando scanf("%d", &altura).
    lea rcx, [formato_entero]
    lea rdx, [altura]
    xor eax, eax
    call scanf

    ; Validar que la altura este dentro del rango permitido.
    mov eax, [altura]
    cmp eax, ALTURA_MIN
    jl usar_altura_default
    cmp eax, ALTURA_MAX
    jg usar_altura_default
    jmp iniciar_piramide

usar_altura_default:
    ; Si el dato es invalido, se informa y se reemplaza por 5.
    lea rcx, [mensaje_error]
    xor eax, eax
    call printf
    mov dword [altura], 5

iniciar_piramide:
    mov ebx, 1                  ; ebx = fila actual

fila_piramide:
    ; Bucle externo: procesa una fila por iteracion.
    cmp ebx, [altura]
    jg fin_programa             ; termina cuando fila > altura

    ; Calcular espacios iniciales para centrar la fila.
    mov esi, [altura]
    sub esi, ebx                ; espacios = altura - fila

imprimir_espacios:
    ; Imprimir tantos espacios como indique ESI.
    cmp esi, 0
    jle preparar_asteriscos
    mov ecx, ESPACIO
    call putchar
    dec esi
    jmp imprimir_espacios

preparar_asteriscos:
    ; Cada fila usa una cantidad impar de asteriscos.
    mov edi, ebx
    shl edi, 1                  ; 2 * fila
    dec edi                     ; asteriscos = (2 * fila) - 1

imprimir_asteriscos:
    ; Imprimir los asteriscos calculados para la fila actual.
    cmp edi, 0
    jle terminar_fila
    mov ecx, ASTERISCO
    call putchar
    dec edi
    jmp imprimir_asteriscos

terminar_fila:
    ; Cerrar la fila con salto de linea y avanzar a la siguiente.
    mov ecx, SALTO
    call putchar
    inc ebx
    jmp fila_piramide

fin_programa:
    ; Limpiar salida, pausar consola y restaurar registros.
    xor ecx, ecx
    call fflush                  ; vacia la salida antes de mostrar la pausa
    lea rcx, [comando_pausa]
    call system                  ; pausa para que el .exe no se cierre al abrirlo con doble clic

    xor eax, eax                 ; valor de retorno 0
    add rsp, 32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
