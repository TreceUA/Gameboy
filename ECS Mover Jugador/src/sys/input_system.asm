INCLUDE "utils/constants.inc"
INCLUDE "man/entity_manager.inc"

;;;=====================================================================
;;;=====================================================================
SECTION "Input System Code", ROM0
;;;=====================================================================
;;;=====================================================================

DEF PLAYER_MOVE_SPEED equ 1 ; Velocidad de movimiento (1 píxel/frame)
DEF PLAYER_ENTITY_IDX equ 0 ; sc_game_entity_1 es la primera entidad creada (índice 0)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; INIT
sys_input_init::
ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; UPDATE
;; Lee el joypad y actualiza el VY y VX del Jugador (Entidad 0)
sys_input_update::
    ; 1. Leer el Joypad (Direcciones)
    ld   a, $20      ; $20 = Seleccionar el D-Pad (direcciones)
    ld   [rP1], a    ; Escribir en el registro P1 ($FF00)
    ld   a, [rP1]    ; Leer el estado actual
    cpl              ; Invertir (activo en LOW se convierte a activo en HIGH)
    and  $0F         ; Máscara para mantener solo los 4 bits del D-Pad
    ld   b, a        ; B = Estado del D-Pad (bits 0-3: Right, Left, Up, Down)

    ; 2. Determinar la velocidad deseada (VY, VX)
    ld   d, 0        ; D = VY (Delta Y)
    ld   e, 0        ; E = VX (Delta X)
    
    ; Derecha (Bit 0)
    bit  0, b
    jr   z, .CheckLeft
    ld   e, PLAYER_MOVE_SPEED ; VX = +1
.CheckLeft:
    ; Izquierda (Bit 1)
    bit  1, b
    jr   z, .CheckUp
    ld   e, (-PLAYER_MOVE_SPEED) ; VX = -1
.CheckUp:
    ; Arriba (Bit 2)
    bit  2, b
    jr   z, .CheckDown
    ld   d, (-PLAYER_MOVE_SPEED) ; VY = -1
.CheckDown:
    ; Abajo (Bit 3)
    bit  3, b
    jr   z, .UpdatePhysics
    ld   d, PLAYER_MOVE_SPEED ; VY = +1
.UpdatePhysics:
    ; Si se pulsan dos direcciones opuestas, la última prevalece.
    ; Si se pulsan direcciones cruzadas (Arriba + Derecha), D y E contendrán valores.
    
    ; 3. Calcular la dirección del Componente de Física de la Entidad Jugador (Entidad 0)
    ; Dir = C200 + (IDX * SIZEOF_CMP) => C200 + (0 * 4) = C200
    ld   hl, (CMP_PHYSICS_H << 8) ; HL = C200
    
    ; 4. Actualizar VY (Byte 0 del CMP_PHYSICS)
    ld   a, d                ; A = VY deseada
    ld   [hl], a             ; Guardar VY en $C200 (CMP_PHYSICS_VY)
    
    ; 5. Actualizar VX (Byte 1 del CMP_PHYSICS)
    inc  hl                  ; HL = C201
    ld   a, e                ; A = VX deseada
    ld   [hl], a             ; Guardar VX en $C201 (CMP_PHYSICS_VX)

ret