INCLUDE "man/entity_manager.inc"

SECTION "Entity Manager Data", WRAM0[$C000]

components:
sprite_components: DS (MAX_ENTITIES*COMPONENT_SIZE)
sprite_components_end:

DEF SPRITE_COMPONENTS_SIZE equ sprite_components_end - sprite_components

alive_entities: DS 1

SECTION "Entity Manager Code", ROM0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Initialize Entity Manager
;; DESTROYS: AF, B, HL
man_entity_init::
    ;;Alive Entities = 0
    xor a
    ld [alive_entities], a

    ;;Zero all components
    ld hl, sprite_components
    ld b,  SPRITE_COMPONENTS_SIZE
    xor a
    call memset_256

    ;; Invalidate all components (FF in first item, Y-coordinate)
    ld hl, sprite_components
    ld de, COMPONENT_SIZE
    ld b, MAX_ENTITIES

    .loop:
        ld [hl], INVALID_COMPONENT
        add hl, de
        dec b
    jr nz, .loop
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Allocate space for one entity
;; 
;; RETURNS
;; HL: Address of allocated component
;; 
man_entity_alloc::
    ld hl, sprite_components
    ld de, COMPONENT_SIZE
    .loop
        ld a, [hl]  ;;A = Component_Sprite.Y
        cp INVALID_COMPONENT
    jr z, .found
    ;; Not Found
    add hl, de
    jr .loop

    .found:
    ;; HL Component Address
        ld [hl], RESERVED_COMPONENT
        ld hl, alive_entities
        inc [hl]
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Return the address of the sprite component array
;; 
;; RETURNS
;; HL: Address of Sprite Components Start
;; B: Sprite components size
;; 
man_entity_get_sprite_components::
    ld hl, sprite_components
    ld b, SPRITE_COMPONENTS_SIZE
    ret