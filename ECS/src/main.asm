SECTION "Entry point", ROM0[$150]

;; Idea del profesor para cambiar entre escenas estilo pokemon
;;scenes:
;; DW sc_game_run
;; DW sc_overworld_run
;;
;; current_scene: DS 2

main::

   call sc_game_init
   call sc_game_run
   di     
   halt  
