INCLUDE "utils/constants.inc"

;;;=====================================================================
;;;=====================================================================
SECTION "Render System Code", ROM0
;;;=====================================================================
;;;=====================================================================

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; INIT
sys_render_init::
    ld hl, OAM_START
    ld b, OAM_SIZE
    xor a
    call memset_256
ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; UPDATE
sys_render_update::
    call wait_vblank_start ;;;<<<<<<----------- ????

    call man_entity_get_sprite_components
    ;; HL: sprite components
    ;; B: sprite_components_size
    ld de, OAM_START
    call memcpy_256

    ret