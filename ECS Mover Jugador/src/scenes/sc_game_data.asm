INCLUDE "man/entity_manager.inc"

SECTION "Scene Game Data", ROM0

;; Fence: 2 tiles
sc_game_fence_tiles::
   DB $00, $00, $00, $00
   DB $3C, $3C, $7E, $74
   DB $7E, $7E, $7A, $5E
   DB $72, $4E, $72, $4E
   DB $72, $4E, $72, $4E
   DB $56, $4A, $4E, $42
   DB $6A, $46, $34, $6E
   DB $18, $3C, $00, $00

;; ENTITIES (TEMPLATES)
sc_game_entity_1::
;; RENDER, PHYSICS, ALIVE, USED
   DB ENTITY_WITH_ALL, TAG_MASK_PLAYER, 0, 0   ;; CMP_INFO
   DB 32, 16, $20, %00000000     ;; CMP_SPRITE
   DB 0, 0, 0, 0                 ;; CMP_PHYSICS

sc_game_entity_2::
   DB ENTITY_WITH_ALL, 0, 0, 0   ;; CMP_INFO
   DB 32, 120, $20, %00000000    ;; CMP_SPRITE
   DB -1, 0, 0, 0                ;; CMP_PHYSICS
