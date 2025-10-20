INCLUDE "utils/constants.inc"

;;;=====================================================================
;;;=====================================================================
SECTION "Physics System Code", ROM0
;;;=====================================================================
;;;=====================================================================

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; INIT
;;sys_physics_init::
;;ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; DE = Component Info Address of a Entity
sys_physics_update_one_entity::
    .hl_phy_de_spr
    ld h, CMP_PHYSICS_H
    ld l, e

    .y_plus_vy
    ld d, CMP_SPRITE_H
    ;;; ASSUME  FIRST BYTE => Y
    ld a, [de]  ;; A = Y
    add [hl]    ;; A = Y + VY
    ld [de], a  ;; Y = Y + VY

    ;;; ASSUME  SECOND BYTE => X    
    inc hl
    inc de

    .x_plus_vx
    ld a, [de]  ;; A = Y
    add [hl]    ;; A = Y + VY
    ld [de], a  ;; Y = Y + VY
ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; UPDATE
sys_physics_update::
    ld hl, sys_physics_update_one_entity
    call man_entity_for_each    
ret