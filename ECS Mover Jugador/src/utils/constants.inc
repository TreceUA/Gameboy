;;; I/O Registers
DEF rLY                     equ $FF44
DEF rBGP                    equ $FF47
DEF rOBP1                   equ $FF48
DEF rOBP2                   equ $FF49
DEF rLCDC                   equ $FF40
DEF rP1                     equ $FF00

;; RAM PLACES
DEF OAM_START equ $FE00
DEF OAM_SIZE equ 4*40

;; rLCDC bits
DEF rLCDC_OBJ_ENABLE        equ 1
DEF rLCDC_OBJ_16x8        equ 2
DEF rLCDC_LCD_ENABLE        equ 7

DEF DEFAULT_PAL             equ %11100100
DEF VBLANK_START_LINE       equ $90
DEF VRAM_TILE_START         equ $8000
DEF VRAM_TILE_SIZE          equ $10
DEF VRAM_TILE20             equ VRAM_TILE_START + ($20 * VRAM_TILE_SIZE)
