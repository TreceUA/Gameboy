def VRAM_TILE_DEF_START equ $8000 ;;$8190 
def VRAM_TILE_DEF_1_START equ VRAM_TILE_DEF_START + (1 * $10)
def VRAM_TILEMAP_START equ $9800
def CHARACTER_TILE equ $01
def BLANK_TILE equ $00
def rJOYP equ $FF00
def rLY  equ $FF44
def SELECT_BUTTONS equ %00010000
def INIT_X  equ $10
def STANDARD_PALETTE equ %11100100
def rBG_PAL equ $FF47

SECTION "Datos", WRAM0
x: ds 1

SECTION "Entry point", ROM0[$150]

my_tile:
   DB $07, $FF, $19, $F8, $7E, $E0, $A9, $A4
   DB $5A, $40, $ED, $80, $D7, $88, $EF, $80

   DB $E0, $FF, $54, $1F, $BF, $0E, $6F, $15
   DB $FF, $0A, $FD, $07, $AF, $5B, $5D, $A7

   DB $DF, $80, $FB, $E4, $F1, $D4, $DA, $8D
   DB $E4, $9A, $FB, $B5, $78, $EF, $3F, $D7

   DB $AF, $5B, $F5, $0F, $BB, $2F, $5C, $B7
   DB $2D, $5F, $5B, $AF, $1E, $F7, $FC, $EB



;;---------------------
;; HL: Leer
;; DE: Escribir
;; C: NUm bytes
memcpy:
      ld a, [hl+]
      ld [de], a
      inc de
      dec c
   jr nz, memcpy
   ret

render:
   ld hl, VRAM_TILEMAP_START
   ld [hl], CHARACTER_TILE
   inc l
   ld [hl], $02
   ld hl, $9820
   ld [hl], $03
   inc l
   ld [hl], $04
   
   ret

check_keyboard:
   ld a, SELECT_BUTTONS ;; $10
   ld [rJOYP], a  ;; Select BUttons (Start, Select, B, A)
   ld a, [rJOYP]
   ld a, [rJOYP]
   ld a, [rJOYP]
   bit 0, a
   ;; TODO :Anotate keyboard
   ret

initialize:
   ld a, STANDARD_PALETTE
   ld[rBG_PAL], a
   
   call wait_vblank
   
   ld hl, my_tile
   ld de, VRAM_TILE_DEF_1_START
   ld c, $40
   call memcpy


   ld a, INIT_X
   ld [x], a ;; X = 0
   ret

simulate:
   ld a, [x]
   dec a
   ld [x], a
   ret

wait_vblank:
   ld hl, rLY
   ld a, 144
   .do:
      cp a, [hl]
      jr nz, .do
   ret

consume_time:
   ld b, 255
   .do:
      nop
      nop
      dec b
   jr nz, .do
   ret

;; E=> Times
wait_vblank_ntimes:
   .do:
      call wait_vblank
      call consume_time
      dec e
   jr nz, .do
   ret

main::

   call initialize

   .mainloop::
   ld e, 8
   call wait_vblank_ntimes
   call render
   call check_keyboard
   ;;call simulate
   ;call consume_time
   jr .mainloop

   .endmainloop:

   di     ;; Disable Interrupts
   halt   ;; Halt the CPU (stop procesing here)
