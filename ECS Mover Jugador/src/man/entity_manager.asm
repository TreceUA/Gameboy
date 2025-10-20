INCLUDE "man/entity_manager.inc"

;;;=====================================================================
;;;=====================================================================
SECTION "Entity Manager Data", WRAM0[$C000]
;;;=====================================================================
;;;=====================================================================

;;----------------------------------------------------------------------
components:
;;$C000
EXPORT DEF CMP_INFO_H       = HIGH(@)
components_info:    DS SIZEOF_ARRAY_CMP
DS ALIGN[8]
;;----------------------------------------------------------------------
;;$C100
EXPORT DEF CMP_SPRITE_H      = HIGH(@)
components_sprite:  DS SIZEOF_ARRAY_CMP
DS ALIGN[8]
;;----------------------------------------------------------------------
;;$C200
EXPORT DEF CMP_PHYSICS_H     = HIGH(@)
components_physics: DS SIZEOF_ARRAY_CMP
DS ALIGN[8]
alive_entities: DS 1

;;;=====================================================================
;;;=====================================================================
SECTION "Entity Manager Code", ROM0
;;;=====================================================================
;;;=====================================================================

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Initialize Entity Manager
;; DESTROYS: AF, B, HL
man_entity_init::
    .zero_alive_entties
    ;;Alive Entities = 0
    xor a
    ld [alive_entities], a
    
    .zero_cmps_info
    ld hl, components_info
    ld b,  SIZEOF_ARRAY_CMP
    xor a
    call memset_256

    .zero_cmps_sprite
    ld hl, components_sprite
    ld b,  SIZEOF_ARRAY_CMP
    call memset_256
ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Allocate space for one entity
;; 
;; RETURNS
;; HL: Address of allocated component
;; 
man_entity_alloc::
    .one_more_alive_entity
    ld hl, alive_entities
    inc [hl]

    .find_first_free_slot
    ld hl, (components_info - SIZEOF_CMP)
    ld de, SIZEOF_CMP
    .loop
        add hl, de
        bit CMP_BIT_USED, [hl]
    jr nz, .loop

    .found_free_slot:
    ;; HL Component Address
        ld [hl], RESERVED_COMPONENT
ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Return the address of the sprite component array
;; 
;; RETURNS
;; HL: Address of Sprite Components Start
;; B: Sprite components size
;; 
man_entity_get_sprite_components::
    ld hl, components_sprite
    ld b, SIZEOF_ARRAY_CMP
ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Process all alive entities
;; 
;; INPUT
;; HL: Address or processing routine
;; 
man_entity_for_each::
    ld a, [alive_entities]
    .check_if_zero_entities
    cp 0
    ret z
    .process_alive_entities
    ld de, components_info ;; DONT GO OUT OF $CX00!
    ld b, a 
    .loop:
        .check_if_valid
        ld a, [de]  ;; CMPS
        and VALID_ENTITY
        cp VALID_ENTITY
        jr nz, .next
        .process
        push bc
        push hl
        push de
        call simulated_call_hl
        pop de
        pop hl
        pop bc
        .check_end
        dec b
        ret z
        .next:
            ld a, e ;; ONLY VALID FOR 64 ENTITIES
            add SIZEOF_CMP
            ld e, a
    jr .loop
ret