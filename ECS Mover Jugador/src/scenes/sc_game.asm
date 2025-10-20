INCLUDE "man/entity_manager.inc"
INCLUDE "utils/constants.inc"
INCLUDE "utils/macros.inc"

DEF VRAM_TILE_20 equ VRAM_TILE_START + ($20 * VRAM_TILE_SIZE )


SECTION "Scene Game", ROM0

;;;;;;
;;; CREATE ONE ENTITY
;;; HL : Entity Template Data
create_one_entity::
    push hl ;; Save Template Address

    .reserve_space_for_entity
    call man_entity_alloc
    ;; HL: Component INFO Address

    .copy_info_cmp
    ld d, h
    ld e, l
    pop hl ;; HL -> Entity Template Data
    push hl
    push de
    ld b, SIZEOF_CMP
    call memcpy_256
    
    .copy_sprite_cmp
    pop de
    pop hl
    
    ld d, CMP_SPRITE_H
    ld bc, SIZEOF_CMP
    add hl, bc
    push hl
    push de
    ld b, c
    call memcpy_256

    .copy_physics_cmp
    pop de
    pop hl
    ld d, CMP_PHYSICS_H
    ld bc, SIZEOF_CMP
    add hl, bc
    ld b, c
    call memcpy_256
ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; SCENE GAME INIT
;;
sc_game_init::

    call lcd_off

    .init_managers_and_systems
    call man_entity_init
    call sys_render_init
    call sys_input_init

    .init_palettes_and_tiles
    SET_BGP DEFAULT_PAL
    SET_OBP1 DEFAULT_PAL
    MEMCPY_256 sc_game_fence_tiles, VRAM_TILE_20, 2*VRAM_TILE_SIZE

    .enable_objets
    ld hl, rLCDC
    set rLCDC_OBJ_ENABLE, [hl]
    set rLCDC_OBJ_16x8, [hl]
    
   .create_entities
    ld hl, sc_game_entity_1
    call create_one_entity
    ld hl, sc_game_entity_2
    call create_one_entity

    call lcd_on
    
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; SCENE GAME RUN
;;
sc_game_run::
    .loop:
    call sys_input_update
    call sys_render_update
    call sys_physics_update
    ;; sys.....
    jr .loop

    ret