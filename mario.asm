[org 0x0100]

jmp start

; Game Constants
screen_width equ 320
screen_height equ 200
screen_size equ 32000
buffer_size equ 4000
tile_size equ 16
start_lives equ 3
max_lives equ 99
start_time equ 300
camera_max equ 640
flagpole_x equ 888

; Keyboard Scan Codes
key_esc equ 0x01
key_enter equ 0x1C
key_shift equ 0x2A
key_rshift equ 0x36
key_space equ 0x39
key_p equ 0x19
key_r equ 0x13
key_up equ 0x48
key_left equ 0x4B
key_right equ 0x4D
key_down equ 0x50

; Game State Constants (Module 14)
state_title equ 0
state_playing equ 1
state_paused equ 2
state_dying equ 3
state_life_lost equ 4
state_level_complete equ 5
state_game_over equ 6

; Colour Constants
color_transparent equ 0
color_black equ 0
color_blue equ 1
color_green equ 2
color_cyan equ 3
color_red equ 4
color_magenta equ 5
color_brown equ 6
color_light_gray equ 7
color_dark_gray equ 8
color_sky equ 9
color_light_green equ 10
color_light_cyan equ 11
color_light_red equ 12
color_yellow equ 14
color_white equ 15

; ==========================================
; GAME VARIABLES
; ==========================================

; State Machine Variables (Module 14)
game_state: db state_title
state_timer: dw 0
win_bonus_done: db 0
blink_counter: db 0

; Jump Table for Game States (Module 14)
state_jump_table:
dw StateTitle
dw StatePlaying
dw StatePaused
dw StateDying
dw StateLifeLost
dw StateLevelComplete
dw StateGameOver

; Interrupt Vectors & Keyboard/Timer State (Modules 7 & 8)
old_int09_off: dw 0
old_int09_seg: dw 0
old_int1c_off: dw 0
old_int1c_seg: dw 0
hooks_installed: db 0

key_e0_flag: db 0
key_state: times 128 db 0
key_hit: times 128 db 0

timer_ticks: dw 0
last_tick: dw 0

; Hero Variables
health: db 1
mario_x: dw 32
mario_y: dw 144
mario_vy: dw 0
mario_on_ground: db 1
mario_dir: dw 0
mario_state: db 0
mario_invuln: db 0
mario_moving: db 0
anim_counter: db 0
anim_frame: db 0
stomp_chain: db 0

; Enemy Tables (Fixed-Size Records: 12 bytes each)
enemy_count equ 6
enemy_rec_size equ 12
enemy_table:
db 1, 0
dw 180, 144, -1, 0
db 0, 0

db 1, 0
dw 420, 144, -1, 0
db 0, 0

db 1, 0
dw 620, 144, -1, 0
db 0, 0

db 1, 0
dw 760, 144, -1, 0
db 0, 0

db 2, 0
dw 320, 144, -1, 0
db 0, 0

db 2, 0
dw 690, 144, -1, 0
db 0, 0

; Mushroom Entity Record
mush_active: db 0
mush_x: dw 0
mush_y: dw 0
mush_vx: dw 1
mush_vy: dw 0

; Scores
score: dd 0
lives: dw start_lives
coins: db 0

; Clock
time_left: dw start_time
time_tick_cnt: db 0

; HUD & Screen Strings (Modules 13 & 14)
hud_str_mario: db 'MARIO', 0
hud_str_world: db 'WORLD', 0
hud_str_wval: db '1-1', 0
hud_str_time: db 'TIME', 0
hud_str_hp: db 'HP', 0
hud_str_x: db 'X', 0

str_title_1: db 'SUPER MARIO BROS', 0
str_title_2: db 'WORLD 1-1 ASSEMBLY EDITION', 0
str_title_start: db 'PRESS ENTER TO START', 0
str_title_ctrl1: db 'ARROWS: MOVE   SPACE: JUMP', 0
str_title_ctrl2: db 'SHIFT: RUN   P: PAUSE   ESC: QUIT', 0

str_paused: db 'GAME PAUSED', 0
str_pause_opt1: db 'P: RESUME   R: RESTART', 0
str_pause_opt2: db 'ESC: TITLE SCREEN', 0

str_life_lost: db 'MARIO X ', 0
str_game_over: db 'GAME OVER', 0
str_final_score: db 'FINAL SCORE:', 0
str_restart_hint: db 'ENTER: PLAY AGAIN   ESC: QUIT', 0

str_level_clear: db 'COURSE CLEAR', 0
str_time_bonus: db 'TIME BONUS:', 0

; Complete 5x7 Bitmap Font (ASCII 32..90: Space through 'Z')
; 5 bytes per character, column-major bitmasks (bits 0..6)
font_5x7:
db 0x00, 0x00, 0x00, 0x00, 0x00 ; 32 ' '
db 0x00, 0x00, 0x5F, 0x00, 0x00 ; 33 '!'
db 0x00, 0x07, 0x00, 0x07, 0x00 ; 34 '"'
db 0x14, 0x7F, 0x14, 0x7F, 0x14 ; 35 '#'
db 0x24, 0x2A, 0x7F, 0x2A, 0x12 ; 36 '$'
db 0x23, 0x13, 0x08, 0x64, 0x62 ; 37 '%'
db 0x36, 0x49, 0x55, 0x22, 0x50 ; 38 '&'
db 0x00, 0x05, 0x03, 0x00, 0x00 ; 39 '''
db 0x00, 0x1C, 0x22, 0x41, 0x00 ; 40 '('
db 0x00, 0x41, 0x22, 0x1C, 0x00 ; 41 ')'
db 0x14, 0x08, 0x3E, 0x08, 0x14 ; 42 '*'
db 0x08, 0x08, 0x3E, 0x08, 0x08 ; 43 '+'
db 0x00, 0x50, 0x30, 0x00, 0x00 ; 44 ','
db 0x08, 0x08, 0x08, 0x08, 0x08 ; 45 '-'
db 0x00, 0x60, 0x60, 0x00, 0x00 ; 46 '.'
db 0x20, 0x10, 0x08, 0x04, 0x02 ; 47 '/'
db 0x3E, 0x51, 0x49, 0x45, 0x3E ; 48 '0'
db 0x00, 0x42, 0x7F, 0x40, 0x00 ; 49 '1'
db 0x42, 0x61, 0x51, 0x49, 0x46 ; 50 '2'
db 0x21, 0x41, 0x45, 0x4B, 0x31 ; 51 '3'
db 0x18, 0x14, 0x12, 0x7F, 0x10 ; 52 '4'
db 0x27, 0x45, 0x45, 0x45, 0x39 ; 53 '5'
db 0x3C, 0x4A, 0x49, 0x49, 0x30 ; 54 '6'
db 0x01, 0x71, 0x09, 0x05, 0x03 ; 55 '7'
db 0x36, 0x49, 0x49, 0x49, 0x36 ; 56 '8'
db 0x06, 0x49, 0x49, 0x29, 0x1E ; 57 '9'
db 0x00, 0x36, 0x36, 0x00, 0x00 ; 58 ':'
db 0x00, 0x56, 0x36, 0x00, 0x00 ; 59 ';'
db 0x08, 0x14, 0x22, 0x41, 0x00 ; 60 '<'
db 0x14, 0x14, 0x14, 0x14, 0x14 ; 61 '='
db 0x00, 0x41, 0x22, 0x14, 0x08 ; 62 '>'
db 0x02, 0x01, 0x51, 0x09, 0x06 ; 63 '?'
db 0x32, 0x49, 0x79, 0x41, 0x3E ; 64 '@'
db 0x7E, 0x11, 0x11, 0x11, 0x7E ; 65 'A'
db 0x7F, 0x49, 0x49, 0x49, 0x36 ; 66 'B'
db 0x3E, 0x41, 0x41, 0x41, 0x22 ; 67 'C'
db 0x7F, 0x41, 0x41, 0x22, 0x1C ; 68 'D'
db 0x7F, 0x49, 0x49, 0x49, 0x41 ; 69 'E'
db 0x7F, 0x09, 0x09, 0x09, 0x01 ; 70 'F'
db 0x3E, 0x41, 0x49, 0x49, 0x7A ; 71 'G'
db 0x7F, 0x08, 0x08, 0x08, 0x7F ; 72 'H'
db 0x00, 0x41, 0x7F, 0x41, 0x00 ; 73 'I'
db 0x20, 0x40, 0x41, 0x3F, 0x01 ; 74 'J'
db 0x7F, 0x08, 0x14, 0x22, 0x41 ; 75 'K'
db 0x7F, 0x40, 0x40, 0x40, 0x40 ; 76 'L'
db 0x7F, 0x02, 0x0C, 0x02, 0x7F ; 77 'M'
db 0x7F, 0x04, 0x08, 0x10, 0x7F ; 78 'N'
db 0x3E, 0x41, 0x41, 0x41, 0x3E ; 79 'O'
db 0x7F, 0x09, 0x09, 0x09, 0x06 ; 80 'P'
db 0x3E, 0x41, 0x51, 0x21, 0x5E ; 81 'Q'
db 0x7F, 0x09, 0x19, 0x29, 0x46 ; 82 'R'
db 0x46, 0x49, 0x49, 0x49, 0x31 ; 83 'S'
db 0x01, 0x01, 0x7F, 0x01, 0x01 ; 84 'T'
db 0x3F, 0x40, 0x40, 0x40, 0x3F ; 85 'U'
db 0x1F, 0x20, 0x40, 0x20, 0x1F ; 86 'V'
db 0x3F, 0x40, 0x38, 0x40, 0x3F ; 87 'W'
db 0x63, 0x14, 0x08, 0x14, 0x63 ; 88 'X'
db 0x07, 0x08, 0x70, 0x08, 0x07 ; 89 'Y'
db 0x61, 0x51, 0x49, 0x45, 0x43 ; 90 'Z'

; 8x8 Heart Bitmap (1 = draw pixel, 0 = transparent)
heart_bitmap:
db 0,1,1,0,0,1,1,0
db 1,1,1,1,1,1,1,1
db 1,1,1,1,1,1,1,1
db 1,1,1,1,1,1,1,1
db 0,1,1,1,1,1,1,0
db 0,0,1,1,1,1,0,0
db 0,0,0,1,1,0,0,0
db 0,0,0,0,0,0,0,0

; Frame Buffer & Camera Variables
buffer_seg: dw 0
render_seg: dw 0xA000
map_col: dw 0

; Level Constants
map_width equ 60
map_height equ 12
map_size equ 720

; Camera and scrolling variables
mario_world_x: dw 32
camera_x: dw 0
mario_screen_x: dw 0

; Original Level (60 columns x 12 rows = 720 bytes exact)
level_original:

; Row 0 (60 cols)
times 60 db 0

; Row 1 (60 cols)
times 60 db 0

; Row 2 (60 cols) - Flagpole pole tile 1 (col 56)
times 56 db 0
db 12
times 3 db 0

; Row 3 (60 cols) - Flagpole pole tile 2 (col 56)
times 56 db 0
db 12
times 3 db 0

; Row 4 (60 cols) - Early Mushroom Question Block (col 14), Flagpole pole tile 3
times 14 db 0
db 4
times 41 db 0
db 12
times 3 db 0

; Row 5 (60 cols) - 3 Free Coins (cols 21-23), Stairs top (col 49), Flagpole pole tile 4
times 21 db 0
db 11, 11, 11
times 25 db 0
db 10
times 6 db 0
db 12
times 3 db 0

; Row 6 (60 cols) - Stairs step 3 (cols 49-50), Flagpole pole tile 5
times 49 db 0
db 10, 10
times 5 db 0
db 12
times 3 db 0

; Row 7 (60 cols)
times 9 db 0
db 2, 2, 2, 3, 3
times 4 db 0
db 6, 7
times 11 db 0
db 2, 2, 2, 4
times 5 db 0
db 11, 11, 11, 11
times 5 db 0
db 10, 10, 10
times 4 db 0
db 12
times 3 db 0

; Row 8 (60 cols)
times 12 db 0
db 3
times 5 db 0
db 8, 9
times 6 db 0
db 11, 11, 11
times 8 db 0
db 6, 7
times 10 db 0
db 10, 10, 10, 10
times 3 db 0
db 12
times 3 db 0

; Row 9 (60 cols)
times 18 db 0
db 8, 9
times 17 db 0
db 8, 9
times 17 db 0
db 12
times 3 db 0

; Row 10 (60 cols) - Ground with Pit 1 (cols 22-24) and Pit 2 (cols 42-44)
times 22 db 1
times 3 db 0
times 17 db 1
times 3 db 0
times 15 db 1

; Row 11 (60 cols) - Ground bottom with Pit 1 and Pit 2
times 22 db 1
times 3 db 0
times 17 db 1
times 3 db 0
times 15 db 1

; Working Level
level_working:
times map_size db 0


; ==========================================
; PROGRAM ENTRY POINT
; ==========================================

start:

; Setup safe stack inside COM segment
cli
mov ax, cs
mov ss, ax
mov sp, stack_top
sti

; Shrink COM memory block
mov bx, program_end
add bx, 15
mov cl, 4
shr bx, cl

mov ax, cs
mov es, ax
mov ah, 0x4A
int 0x21

jc near terminate_no_free

; Allocate Off-Screen Buffer
mov bx, buffer_size
mov ah, 0x48
int 0x21

jc near terminate_no_free

mov [buffer_seg], ax
mov [render_seg], ax

; Install Keyboard (INT 09h) & Timer (INT 1Ch) Interrupt Handlers (Modules 7 & 8)
call InstallInterrupts

; Enter VGA Mode 13h (320x200x256)
mov ax, 0x0013
int 0x10

; Initialize full game state and start at Title Screen
call NewGame
mov byte [game_state], state_title

mov ax, [timer_ticks]
mov [last_tick], ax


; ==========================================
; MAIN FRAME LOOP (MODULE 14 STATE DISPATCH)
; ==========================================

main_loop:

; Wait for next hardware timer tick (Module 8)
wait_tick:
mov ax, [timer_ticks]
cmp ax, [last_tick]
je wait_tick
mov [last_tick], ax

call UpdateSpriteFrame

; Dispatch current game_state through state_jump_table
xor bx, bx
mov bl, [game_state]
cmp bl, state_game_over
jbe state_index_ok
mov bl, state_title
mov [game_state], bl

state_index_ok:
shl bx, 1
call [state_jump_table+bx]

; Copy off-screen buffer to VGA video memory
call copy_buffer

jmp main_loop


; ==========================================
; MODULE 7 - KEYBOARD INTERRUPT HANDLER
; ==========================================

; KeyboardISR Procedure (INT 09h)
; Purpose: Reads raw scan codes from port 60h, handles E0h prefix, updates key_state[128]
;          and latches one-shot presses in key_hit[128] (ignoring typematic auto-repeat)
; Input: Hardware IRQ1
; Output: key_state and key_hit updated
; Registers changed: None (all preserved)

KeyboardISR:

push ax
push bx
push ds

mov ax, cs
mov ds, ax

in al, 0x60

; Check for extended E0h prefix
cmp al, 0xE0
jne kbd_check_e0
mov byte [key_e0_flag], 1
jmp kbd_ack

kbd_check_e0:
mov byte [key_e0_flag], 0

; Bit 7 = 1 indicates key release (break code)
test al, 0x80
jnz kbd_key_release

; Key press (make code): latch key_hit only on initial down transition
and al, 0x7F
xor bh, bh
mov bl, al
cmp byte [key_state+bx], 1
je kbd_ack
mov byte [key_state+bx], 1
mov byte [key_hit+bx], 1
jmp kbd_ack

kbd_key_release:
and al, 0x7F
xor bh, bh
mov bl, al
mov byte [key_state+bx], 0

kbd_ack:
; Acknowledge keyboard controller and send EOI to PIC
in al, 0x61
mov ah, al
or al, 0x80
out 0x61, al
mov al, ah
out 0x61, al

mov al, 0x20
out 0x20, al

pop ds
pop bx
pop ax
iret


; IsKeyPressed Procedure
; Purpose: Consumes latched key_hit event and returns AL = 1 once per physical press
; Input (stack): [bp+4] = scan code
; Output: AL = 1 if newly pressed, 0 otherwise
; Registers changed: AX

IsKeyPressed:

push bp
mov bp, sp
push bx

mov bx, [bp+4]
and bx, 0x7F

xor ax, ax
cmp byte [key_hit+bx], 1
jne is_key_pressed_done
mov byte [key_hit+bx], 0
mov al, 1

is_key_pressed_done:
pop bx
pop bp
ret 2


; ClearKeyStates Procedure
; Purpose: Zeroes both key_state and key_hit tables
; Input: None
; Output: key_state and key_hit cleared
; Registers changed: None (preserved)

ClearKeyStates:

push ax
push cx
push di
push es

push ds
pop es

xor ax, ax
mov di, key_state
mov cx, 128
cld
rep stosb

mov di, key_hit
mov cx, 128
rep stosb

pop es
pop di
pop cx
pop ax
ret


; ==========================================
; MODULE 8 - TIMER INTERRUPT HANDLER
; ==========================================

; TimerISR Procedure (INT 1Ch)
; Purpose: Increments timer_ticks at 18.2 Hz and chains to original INT 1Ch handler
; Input: Hardware timer tick
; Output: timer_ticks incremented
; Registers changed: None (preserved)

TimerISR:

push ax
push ds

mov ax, cs
mov ds, ax

inc word [timer_ticks]

pop ds
pop ax

jmp far [cs:old_int1c_off]


; InstallInterrupts Procedure
; Purpose: Saves original INT 09h and INT 1Ch vectors, installs custom handlers,
;          and flushes any pending keyboard scan code from port 60h
; Input: None
; Output: Interrupt vectors hooked, hooks_installed = 1
; Registers changed: None (preserved)

InstallInterrupts:

push ax
push bx
push dx
push es

cmp byte [hooks_installed], 1
je install_int_done

; Save original INT 09h vector
mov ax, 0x3509
int 0x21
mov [old_int09_off], bx
mov [old_int09_seg], es

; Save original INT 1Ch vector
mov ax, 0x351C
int 0x21
mov [old_int1c_off], bx
mov [old_int1c_seg], es

; Install custom INT 09h and INT 1Ch handlers
cli
mov dx, KeyboardISR
mov ax, 0x2509
int 0x21

mov dx, TimerISR
mov ax, 0x251C
int 0x21

; Flush any unread byte in keyboard port 60h and acknowledge PIC
in al, 0x60
mov al, 0x20
out 0x20, al
sti

mov byte [hooks_installed], 1

install_int_done:
pop es
pop dx
pop bx
pop ax
ret


; RestoreInterrupts Procedure
; Purpose: Restores original INT 09h and INT 1Ch vectors on every exit path
; Input: None
; Output: Original BIOS/DOS interrupt vectors restored
; Registers changed: None (preserved)

RestoreInterrupts:

push ax
push dx
push ds

cmp byte [cs:hooks_installed], 1
jne restore_int_done

cli
mov dx, [cs:old_int09_off]
mov ax, [cs:old_int09_seg]
mov ds, ax
mov ax, 0x2509
int 0x21

mov dx, [cs:old_int1c_off]
mov ax, [cs:old_int1c_seg]
mov ds, ax
mov ax, 0x251C
int 0x21
sti

mov byte [cs:hooks_installed], 0

restore_int_done:
pop ds
pop dx
pop ax
ret


; ==========================================
; MODULE 14 - GAME STATES, SCREENS & MENUS
; ==========================================

; DrawBoxBorder Procedure
; Purpose: Draws a framed UI panel with outer border and dark interior
; Input (stack): [bp+4]=X, [bp+6]=Y, [bp+8]=W, [bp+10]=H, [bp+12]=fill_color, [bp+14]=border_color
; Output: Framed box drawn to frame buffer
; Registers changed: None (preserved)

DrawBoxBorder:

push bp
mov bp, sp
push ax
push bx

; Outer border rectangle
push word [bp+14]
push word [bp+10]
push word [bp+8]
push word [bp+6]
push word [bp+4]
call FillRect

; Inner fill rectangle (inset by 2 pixels)
push word [bp+12]
mov ax, [bp+10]
sub ax, 4
push ax
mov ax, [bp+8]
sub ax, 4
push ax
mov ax, [bp+6]
add ax, 2
push ax
mov ax, [bp+4]
add ax, 2
push ax
call FillRect

pop bx
pop ax
pop bp
ret 12


; StateTitle Procedure (State 0)
; Purpose: Renders Title Screen and transitions to Playing on ENTER/SPACE or exits on ESC

StateTitle:

push ax

; Check ESC to exit cleanly
push word key_esc
call IsKeyPressed
cmp al, 1
je near terminate

; Check ENTER or SPACE to start new game
push word key_enter
call IsKeyPressed
cmp al, 1
je start_new_session

push word key_space
call IsKeyPressed
cmp al, 1
jne render_title_screen

start_new_session:
call NewGame
mov byte [game_state], state_playing
pop ax
ret

render_title_screen:
; Sky backdrop + ground strip at bottom
push word color_sky
push word 168
push word 320
push word 0
push word 0
call FillRect

push word color_green
push word 32
push word 320
push word 168
push word 0
call FillRect

push word color_light_green
push word 4
push word 320
push word 168
push word 0
call FillRect

; Top HUD bar
call DrawHUD

; Title Banner Box
push word color_yellow
push word color_red
push word 48
push word 232
push word 34
push word 44
call DrawBoxBorder

push word str_title_1
push word 46
push word 112
call DrawString5x7

push word str_title_2
push word 62
push word 82
call DrawString5x7

; Decorative Sprites on Title Screen
push word 0
push word 0
push word sprite_mario
push word 16
push word 16
push word 152
push word 72
call DrawSprite

push word 0
push word 0
push word sprite_mushroom
push word 16
push word 16
push word 152
push word 116
call DrawSprite

push word 0
push word 0
push word sprite_goomba
push word 16
push word 16
push word 152
push word 188
call DrawSprite

push word 0
push word 0
push word sprite_koopa
push word 16
push word 16
push word 152
push word 228
call DrawSprite

; Smoothly Blinking Start Prompt (visible 12 frames, hidden 6 frames)
inc byte [blink_counter]
cmp byte [blink_counter], 18
jb check_blink_visible
mov byte [blink_counter], 0

check_blink_visible:
cmp byte [blink_counter], 12
jae skip_blink_start
push word str_title_start
push word 96
push word 100
call DrawString5x7

skip_blink_start:
; Controls Box
push word color_blue
push word color_black
push word 32
push word 244
push word 112
push word 38
call DrawBoxBorder

push word str_title_ctrl1
push word 120
push word 82
call DrawString5x7

push word str_title_ctrl2
push word 132
push word 61
call DrawString5x7

pop ax
ret


; StatePlaying Procedure (State 1)
; Purpose: Runs active gameplay frame order (Pause/Reset check, Timer, Input/Physics,
;          Camera, Entities, Collision, Win/Lose triggers, Render)

StatePlaying:

push ax
push bx
push cx
push dx

; Check P for Pause
push word key_p
call IsKeyPressed
cmp al, 1
jne playing_check_reset
mov byte [game_state], state_paused
jmp near state_playing_done

playing_check_reset:
; Check R for full restart
push word key_r
call IsKeyPressed
cmp al, 1
jne playing_check_esc
call NewGame
jmp near state_playing_done

playing_check_esc:
; Check ESC to return to Title Screen
push word key_esc
call IsKeyPressed
cmp al, 1
jne playing_update_clock
mov byte [game_state], state_title
jmp near state_playing_done

playing_update_clock:
; Decrement countdown clock and trigger death if time reaches 0
call UpdateTimer
cmp word [time_left], 0
jne playing_handle_input
call TriggerDeath
jmp near state_playing_done

playing_handle_input:
; Process simultaneous multi-key movement (Left, Right, Shift Sprint, Space/Up Jump)
call UpdateMarioPhysics

; Check Pit Fall (mario_y > 192)
cmp word [mario_y], 192
jle playing_check_flag
call TriggerDeath
jmp near state_playing_done

playing_check_flag:
; Check Flagpole Goal Reached (mario_world_x >= flagpole_x)
cmp word [mario_world_x], flagpole_x
jl playing_update_camera
call TriggerWin
jmp near state_playing_done

playing_update_camera:
; Calculate Mario Screen X and advance camera forward when crossing center (160)
mov ax, [mario_world_x]
sub ax, [camera_x]
mov [mario_screen_x], ax

cmp word [mario_screen_x], 160
jbe playing_camera_done

mov ax, [mario_world_x]
sub ax, 160

cmp ax, camera_max
jbe playing_camera_forward
mov ax, camera_max

playing_camera_forward:
cmp ax, [camera_x]
jbe playing_camera_done
mov [camera_x], ax

playing_camera_done:
mov ax, [mario_world_x]
sub ax, [camera_x]
mov [mario_screen_x], ax

; Render Scene
call clear_buffer

push word [camera_x]
call DrawMap

call UpdateMushroom
call DrawMushroom
call CheckCoinOverlap

call UpdateEnemies
call DrawEnemies

; Check if enemy collision triggered death state
cmp byte [game_state], state_playing
jne state_playing_done

call DrawActiveMario
call DrawHUD

state_playing_done:
pop dx
pop cx
pop bx
pop ax
ret


; StatePaused Procedure (State 2)
; Purpose: Renders frozen game world with a centered PAUSED dialog overlay

StatePaused:

push ax

; Resume on P
push word key_p
call IsKeyPressed
cmp al, 1
jne pause_check_restart
mov byte [game_state], state_playing
pop ax
ret

pause_check_restart:
; Restart game on R
push word key_r
call IsKeyPressed
cmp al, 1
jne pause_check_esc
call NewGame
mov byte [game_state], state_playing
pop ax
ret

pause_check_esc:
; Return to Title Screen on ESC
push word key_esc
call IsKeyPressed
cmp al, 1
jne render_paused_overlay
mov byte [game_state], state_title
pop ax
ret

render_paused_overlay:
call clear_buffer
push word [camera_x]
call DrawMap
call DrawMushroom
call DrawEnemies
call DrawActiveMario
call DrawHUD

; Centered Pause Box
push word color_white
push word color_black
push word 52
push word 220
push word 74
push word 50
call DrawBoxBorder

push word str_paused
push word 84
push word 127
call DrawString5x7

push word str_pause_opt1
push word 100
push word 94
call DrawString5x7

push word str_pause_opt2
push word 112
push word 109
call DrawString5x7

pop ax
ret


; StateDying Procedure (State 3)
; Purpose: Plays Mario upward death hop and fall off screen before Life-Lost / Game-Over

StateDying:

push ax

; Brief freeze for first 8 frames, then fall
cmp word [state_timer], 42
ja dying_render

mov ax, [mario_vy]
add [mario_y], ax
inc word [mario_vy]

dying_render:
call clear_buffer
push word [camera_x]
call DrawMap
call DrawEnemies

; Draw Small Mario falling in front of scene
push word 0
push word [mario_dir]
push word sprite_mario_jump
push word 16
push word 16
push word [mario_y]
push word [mario_screen_x]
call DrawSprite

call DrawHUD

dec word [state_timer]
jnz state_dying_done

; Transition to Game-Over if lives == 0, else Life-Lost screen
cmp word [lives], 0
je go_to_game_over

mov word [state_timer], 45
mov byte [game_state], state_life_lost
jmp state_dying_done

go_to_game_over:
mov byte [game_state], state_game_over

state_dying_done:
pop ax
ret


; StateLifeLost Procedure (State 4)
; Purpose: Displays remaining lives screen briefly, then calls ResetLevel

StateLifeLost:

push ax

call clear_buffer
call DrawHUD

push word color_white
push word color_black
push word 44
push word 180
push word 78
push word 70
call DrawBoxBorder

push word hud_str_world
push word 88
push word 128
call DrawString5x7

push word hud_str_wval
push word 88
push word 164
call DrawString5x7

push word str_life_lost
push word 104
push word 124
call DrawString5x7

push word 2
push word 0
push word [lives]
push word 104
push word 172
call DrawNumberDec

dec word [state_timer]
jnz state_life_lost_done

call ResetLevel
mov byte [game_state], state_playing

state_life_lost_done:
pop ax
ret


; StateLevelComplete Procedure (State 5)
; Purpose: Converts remaining time to bonus points and displays victory screen

StateLevelComplete:

push ax
push bx

; Slide Mario down flagpole to ground if still elevated
cmp word [mario_y], 144
jge flag_slide_done
add word [mario_y], 2
cmp word [mario_y], 144
jle flag_slide_done
mov word [mario_y], 144

flag_slide_done:
; Tally remaining time into score (+50 per second) once landed
cmp word [mario_y], 144
jl render_win_screen

cmp word [time_left], 0
je mark_bonus_done

dec word [time_left]
push word 50
call AddScore
jmp render_win_screen

mark_bonus_done:
mov byte [win_bonus_done], 1

render_win_screen:
call clear_buffer
push word [camera_x]
call DrawMap
call DrawActiveMario
call DrawHUD

cmp byte [win_bonus_done], 1
jne state_win_done

; Victory Overlay Box
push word color_yellow
push word color_blue
push word 68
push word 228
push word 66
push word 46
call DrawBoxBorder

push word str_level_clear
push word 76
push word 124
call DrawString5x7

push word str_final_score
push word 94
push word 96
call DrawString5x7

push word 6
push word [score+2]
push word [score]
push word 94
push word 174
call DrawNumberDec

push word str_restart_hint
push word 114
push word 73
call DrawString5x7

; Allow replay or exit once bonus tally finishes
push word key_enter
call IsKeyPressed
cmp al, 1
jne win_check_r
call NewGame
mov byte [game_state], state_playing
jmp state_win_done

win_check_r:
push word key_r
call IsKeyPressed
cmp al, 1
jne win_check_esc
call NewGame
mov byte [game_state], state_playing
jmp state_win_done

win_check_esc:
push word key_esc
call IsKeyPressed
cmp al, 1
je near terminate

state_win_done:
pop bx
pop ax
ret


; StateGameOver Procedure (State 6)
; Purpose: Displays Game Over screen with final score and replay/exit options

StateGameOver:

push ax

call clear_buffer
call DrawHUD

push word color_red
push word color_black
push word 68
push word 228
push word 66
push word 46
call DrawBoxBorder

push word str_game_over
push word 78
push word 133
call DrawString5x7

push word str_final_score
push word 96
push word 96
call DrawString5x7

push word 6
push word [score+2]
push word [score]
push word 96
push word 174
call DrawNumberDec

push word str_restart_hint
push word 116
push word 73
call DrawString5x7

push word key_enter
call IsKeyPressed
cmp al, 1
jne gameover_check_r
call NewGame
mov byte [game_state], state_playing
jmp state_gameover_done

gameover_check_r:
push word key_r
call IsKeyPressed
cmp al, 1
jne gameover_check_esc
call NewGame
mov byte [game_state], state_playing
jmp state_gameover_done

gameover_check_esc:
push word key_esc
call IsKeyPressed
cmp al, 1
je near terminate

state_gameover_done:
pop ax
ret


; ==========================================
; MARIO MOVEMENT, TILE COLLISION & RENDERING
; ==========================================

; IsPointSolid Procedure
; Purpose: Checks if world pixel (px, py) lies inside a solid map tile
; Input (stack): [bp+4] = px, [bp+6] = py
; Output: AX = 1 if solid, 0 otherwise
; Registers changed: AX

IsPointSolid:

push bp
mov bp, sp

push word [bp+6]
push word [bp+4]
call GetTile

push ax
call IsSolidTile

pop bp
ret 4


; UpdateMarioPhysics Procedure
; Purpose: Handles multi-key movement (Left/Right + Shift sprint + Space/Up jump)
;          and full tile collision against ground, bricks, blocks, pipes, and stairs
; Input: None
; Output: mario_world_x, mario_y, mario_vy, mario_on_ground, mario_dir updated
; Registers changed: None (preserved)

UpdateMarioPhysics:

push ax
push bx
push cx
push dx
push si

; Determine horizontal move speed: 3 px/frame normal, 5 px/frame with Shift
mov cx, 3
cmp byte [key_state+key_shift], 1
je sprint_active
cmp byte [key_state+key_rshift], 1
jne walk_speed_ready
sprint_active:
mov cx, 5

walk_speed_ready:
mov byte [mario_moving], 0

; Mario hitbox height: 16 (Small) or 32 (Super)
mov si, 16
cmp byte [mario_state], 1
jne mario_phys_h_ok
mov si, 32

mario_phys_h_ok:
; Check Left Key
cmp byte [key_state+key_left], 1
jne near check_right_key

mov word [mario_dir], 1
mov byte [mario_moving], 1
sub [mario_world_x], cx

; Prevent moving past left camera edge
mov ax, [camera_x]
cmp [mario_world_x], ax
jge check_left_wall_col
mov [mario_world_x], ax

check_left_wall_col:
; Sample left edge at top+3 and bottom-3
mov ax, [mario_y]
add ax, 3
push ax
mov ax, [mario_world_x]
add ax, 2
push ax
call IsPointSolid
cmp ax, 1
je resolve_left_wall

mov ax, [mario_y]
add ax, si
sub ax, 3
push ax
mov ax, [mario_world_x]
add ax, 2
push ax
call IsPointSolid
cmp ax, 1
jne near check_right_key

resolve_left_wall:
mov ax, [mario_world_x]
add ax, 2
and ax, 0xFFF0
add ax, 14
mov [mario_world_x], ax

check_right_key:
; Check Right Key
cmp byte [key_state+key_right], 1
jne near check_jump_key

mov word [mario_dir], 0
mov byte [mario_moving], 1
add [mario_world_x], cx

cmp word [mario_world_x], 944
jle check_right_wall_col
mov word [mario_world_x], 944

check_right_wall_col:
; Sample right edge at top+3 and bottom-3
mov ax, [mario_y]
add ax, 3
push ax
mov ax, [mario_world_x]
add ax, 13
push ax
call IsPointSolid
cmp ax, 1
je resolve_right_wall

mov ax, [mario_y]
add ax, si
sub ax, 3
push ax
mov ax, [mario_world_x]
add ax, 13
push ax
call IsPointSolid
cmp ax, 1
jne near check_jump_key

resolve_right_wall:
mov ax, [mario_world_x]
add ax, 13
and ax, 0xFFF0
sub ax, 14
mov [mario_world_x], ax

check_jump_key:
; Check Jump (Space or Up Arrow) when grounded
cmp byte [mario_on_ground], 1
jne apply_vertical_motion

cmp byte [key_state+key_space], 1
je trigger_mario_jump
cmp byte [key_state+key_up], 1
jne apply_vertical_motion

trigger_mario_jump:
mov word [mario_vy], -12
mov byte [mario_on_ground], 0

apply_vertical_motion:
; Advance running animation counter when moving on ground
cmp byte [mario_on_ground], 1
jne reset_run_anim
cmp byte [mario_moving], 1
jne reset_run_anim

inc byte [anim_counter]
cmp byte [anim_counter], 4
jb vertical_step
mov byte [anim_counter], 0
xor byte [anim_frame], 1
jmp vertical_step

reset_run_anim:
mov byte [anim_counter], 0
mov byte [anim_frame], 0

vertical_step:
; Apply vertical velocity
mov ax, [mario_vy]
add [mario_y], ax

; Check upward head hit on blocks when rising (vy < 0)
cmp word [mario_vy], 0
jge apply_gravity_accel

call CheckHeadHit

; If head hit ceiling tile, snap below tile bottom
mov ax, [mario_y]
push ax
mov ax, [mario_world_x]
add ax, 4
push ax
call IsPointSolid
cmp ax, 1
je snap_below_ceiling

mov ax, [mario_y]
push ax
mov ax, [mario_world_x]
add ax, 11
push ax
call IsPointSolid
cmp ax, 1
jne apply_gravity_accel

snap_below_ceiling:
mov ax, [mario_y]
and ax, 0xFFF0
add ax, 16
mov [mario_y], ax
cmp word [mario_vy], 0
jge apply_gravity_accel
mov word [mario_vy], 1

apply_gravity_accel:
inc word [mario_vy]
cmp word [mario_vy], 10
jle check_floor_support
mov word [mario_vy], 10

check_floor_support:
; Check two foot points beneath Mario: (world_x + 3, y + height) and (world_x + 12, y + height)
mov dx, [mario_y]
add dx, si

; Do not snap to floor while moving upward
cmp word [mario_vy], 0
jl mario_in_air

push dx
mov ax, [mario_world_x]
add ax, 3
push ax
call IsPointSolid
cmp ax, 1
je mario_landed

push dx
mov ax, [mario_world_x]
add ax, 12
push ax
call IsPointSolid
cmp ax, 1
je mario_landed

mario_in_air:
mov byte [mario_on_ground], 0
jmp mario_phys_done

mario_landed:
; Snap feet cleanly onto top of supporting tile
mov ax, dx
and ax, 0xFFF0
sub ax, si
mov [mario_y], ax
mov word [mario_vy], 0
mov byte [mario_on_ground], 1
mov byte [stomp_chain], 0

mario_phys_done:
pop si
pop dx
pop cx
pop bx
pop ax
ret


; DrawActiveMario Procedure
; Purpose: Selects Small/Super and Stand/Run/Jump sprite and draws Mario with invulnerability blink

DrawActiveMario:

push ax
push bx
push cx

cmp byte [mario_state], 1
je draw_select_super

; Small Mario (16x16)
mov bx, 16
cmp byte [mario_on_ground], 0
jne small_on_ground
mov ax, sprite_mario_jump
jmp draw_mario_ready

small_on_ground:
mov ax, sprite_mario
cmp byte [anim_frame], 1
jne draw_mario_ready
mov ax, sprite_mario_run
jmp draw_mario_ready

draw_select_super:
; Super Mario (16x32)
mov bx, 32
cmp byte [mario_on_ground], 0
jne super_on_ground
mov ax, sprite_super_mario_jump
jmp draw_mario_ready

super_on_ground:
mov ax, sprite_super_mario
cmp byte [anim_frame], 1
jne draw_mario_ready
mov ax, sprite_super_mario_run

draw_mario_ready:
xor cx, cx
cmp byte [mario_invuln], 0
je active_mario_no_blink
dec byte [mario_invuln]
mov cx, 1

active_mario_no_blink:
push cx
push word [mario_dir]
push ax
push bx
push word 16
push word [mario_y]
push word [mario_screen_x]
call DrawSprite

pop cx
pop bx
pop ax
ret


; ==========================================
; MODULE 15 - WIN, LOSE, RESTART & CLEAN EXIT
; ==========================================

; TriggerDeath Procedure
; Purpose: Initiates Mario death sequence, decrements lives, and switches to StateDying
; Input: None
; Output: lives decremented, game_state = state_dying
; Registers changed: None (preserved)

TriggerDeath:

push ax

cmp byte [game_state], state_dying
je trigger_death_done

mov byte [mario_state], 0
mov byte [health], 0
mov byte [mario_invuln], 0
mov word [mario_vy], -10
mov byte [mario_on_ground], 0
mov word [state_timer], 50

cmp word [lives], 0
je set_dying_state
dec word [lives]

set_dying_state:
mov byte [game_state], state_dying

trigger_death_done:
pop ax
ret


; TriggerWin Procedure
; Purpose: Initiates level completion sequence at flagpole
; Input: None
; Output: game_state = state_level_complete
; Registers changed: None (preserved)

TriggerWin:

push ax

cmp byte [game_state], state_level_complete
je trigger_win_done

mov word [mario_world_x], flagpole_x
mov ax, [mario_world_x]
sub ax, [camera_x]
mov [mario_screen_x], ax
mov word [mario_vy], 0
mov byte [win_bonus_done], 0
mov byte [game_state], state_level_complete

trigger_win_done:
pop ax
ret


; ResetLevel Procedure
; Purpose: Re-initializes map, enemies, mushroom, clock, camera, and Mario for a new life
; Input: None
; Output: Level state reset while preserving score, coins, and lives
; Registers changed: None (preserved)

ResetLevel:

push ax

call ResetMap
call InitEnemies
call ClearKeyStates

mov byte [mush_active], 0
mov byte [mario_state], 0
mov byte [health], 1
mov byte [mario_invuln], 0
mov byte [mario_moving], 0
mov byte [anim_counter], 0
mov byte [anim_frame], 0
mov byte [stomp_chain], 0

mov word [time_left], start_time
mov byte [time_tick_cnt], 0
mov word [map_col], 0

mov word [mario_world_x], 32
mov word [camera_x], 0
mov word [mario_screen_x], 32
mov word [mario_y], 144
mov word [mario_vy], 0
mov word [mario_dir], 0
mov byte [mario_on_ground], 1

pop ax
ret


; NewGame Procedure
; Purpose: Resets score, coins, lives, and calls ResetLevel for a fresh game session
; Input: None
; Output: Complete game state initialized
; Registers changed: None (preserved)

NewGame:

mov word [score], 0
mov word [score+2], 0
mov byte [coins], 0
mov word [lives], start_lives
mov byte [win_bonus_done], 0

call ResetLevel
ret


; Clean Exit Paths (Restores Interrupts, Video Mode, and Memory)

terminate:

call RestoreInterrupts

mov ax, 0x0003
int 0x10

; Free Allocated Buffer
mov ax, [buffer_seg]
mov es, ax

mov ah, 0x49
int 0x21

mov ax, 0x4c00
int 0x21


terminate_no_free:

call RestoreInterrupts

mov ax, 0x0003
int 0x10

mov ax, 0x4c00
int 0x21


; ==========================================
; MODULE 3 - MAP & TILE PROCEDURES
; ==========================================

ResetMap:

push ax
push cx
push si
push di
push es

push ds
pop es

mov si, level_original
mov di, level_working
mov cx, map_size

cld
rep movsb

pop es
pop di
pop si
pop cx
pop ax
ret


GetTile:

push bp
mov bp, sp
push bx
push cx
push si

mov bx, [bp+4]
cmp bx, 0
jl get_tile_oob

mov cl, 4
shr bx, cl

cmp bx, map_width
jae get_tile_oob

mov ax, [bp+6]
cmp ax, 0
jl get_tile_oob

shr ax, cl

cmp ax, map_height
jae get_tile_oob

mov si, ax
mov cl, 6
shl si, cl

mov cx, ax
shl cx, 1
shl cx, 1

sub si, cx
add si, bx

xor ax, ax
mov al, [level_working+si]
jmp get_tile_done

get_tile_oob:
xor ax, ax

get_tile_done:
pop si
pop cx
pop bx
pop bp
ret 4


PutPixel:

push bp
mov bp, sp
push ax
push bx
push cx
push dx
push di
push es

mov ax, [bp+4]
cmp ax, 0
jl putpixel_exit
cmp ax, screen_width
jge putpixel_exit

mov bx, [bp+6]
cmp bx, 0
jl putpixel_exit
cmp bx, screen_height
jge putpixel_exit

mov dx, [bp+8]

mov di, bx
mov cl, 8
shl di, cl

mov ax, bx
mov cl, 6
shl ax, cl

add di, ax
add di, [bp+4]

mov ax, [render_seg]
mov es, ax
mov [es:di], dl

putpixel_exit:
pop es
pop di
pop dx
pop cx
pop bx
pop ax
pop bp
ret 6


; FillRect Procedure (Fast REP STOSB Row Fill with Screen Clipping)
; Input (stack): [bp+4]=X, [bp+6]=Y, [bp+8]=W, [bp+10]=H, [bp+12]=color

FillRect:

push bp
mov bp, sp
push ax
push bx
push cx
push dx
push si
push di
push es

mov ax, [render_seg]
mov es, ax
mov si, [bp+4]
mov di, [bp+6]
mov bx, [bp+8]
mov dx, [bp+10]

cmp si, 0
jge fr_left_ok
add bx, si
xor si, si

fr_left_ok:
mov ax, si
add ax, bx
cmp ax, screen_width
jle fr_right_ok
mov bx, screen_width
sub bx, si

fr_right_ok:
cmp di, 0
jge fr_top_ok
add dx, di
xor di, di

fr_top_ok:
mov ax, di
add ax, dx
cmp ax, screen_height
jle fr_bottom_ok
mov dx, screen_height
sub dx, di

fr_bottom_ok:
cmp bx, 0
jle fill_done
cmp dx, 0
jle fill_done

mov ax, di
mov cl, 8
shl ax, cl
mov cl, 6
shl di, cl
add di, ax
add di, si
mov al, [bp+12]
cld

fr_row:
mov cx, bx
push di
rep stosb
pop di
add di, screen_width
dec dx
jnz fr_row

fill_done:
pop es
pop di
pop si
pop dx
pop cx
pop bx
pop ax
pop bp
ret 10


DrawTile:

push bp
mov bp, sp
push ax
push bx
push cx
push dx

mov ax, [bp+8]

cmp ax, 0
je near draw_sky
cmp ax, 1
je near draw_ground
cmp ax, 2
je near draw_brick
cmp ax, 3
je near draw_qblock
cmp ax, 4
je near draw_qblock
cmp ax, 5
je near draw_empty_block
cmp ax, 6
je near draw_pipe_top_left
cmp ax, 7
je near draw_pipe_top_right
cmp ax, 8
je near draw_pipe_body_left
cmp ax, 9
je near draw_pipe_body_right
cmp ax, 10
je near draw_stair
cmp ax, 11
je near draw_coin_tile
cmp ax, 12
je near draw_flagpole

jmp near draw_tile_done

draw_sky:
push word color_sky
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect
jmp near draw_tile_done

draw_ground:
push word color_green
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_light_green
push word 3
push word 16
push word [bp+6]
push word [bp+4]
call FillRect
jmp near draw_tile_done

draw_brick:
push word color_brown
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

mov ax, [bp+6]
add ax, 7
push word color_black
push word 1
push word 16
push ax
push word [bp+4]
call FillRect

mov ax, [bp+6]
add ax, 15
push word color_black
push word 1
push word 16
push ax
push word [bp+4]
call FillRect
jmp near draw_tile_done

draw_qblock:
push word color_yellow
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

mov ax, [bp+4]
add ax, 6
mov bx, [bp+6]
add bx, 4
push word color_brown
push word 8
push word 4
push bx
push ax
call FillRect
jmp near draw_tile_done

draw_empty_block:
push word color_dark_gray
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_light_gray
push word 12
push word 12
mov ax, [bp+6]
add ax, 2
push ax
mov ax, [bp+4]
add ax, 2
push ax
call FillRect
jmp near draw_tile_done

draw_pipe_top_left:
push word color_green
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_light_green
push word 16
push word 3
push word [bp+6]
mov ax, [bp+4]
add ax, 2
push ax
call FillRect
jmp near draw_tile_done

draw_pipe_top_right:
push word color_green
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_black
push word 16
push word 2
push word [bp+6]
mov ax, [bp+4]
add ax, 14
push ax
call FillRect
jmp near draw_tile_done

draw_pipe_body_left:
push word color_sky
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_green
push word 16
push word 14
push word [bp+6]
mov ax, [bp+4]
add ax, 2
push ax
call FillRect

push word color_light_green
push word 16
push word 2
push word [bp+6]
mov ax, [bp+4]
add ax, 4
push ax
call FillRect
jmp near draw_tile_done

draw_pipe_body_right:
push word color_sky
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_green
push word 16
push word 14
push word [bp+6]
push word [bp+4]
call FillRect
jmp near draw_tile_done

draw_stair:
push word color_brown
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_yellow
push word 2
push word 14
mov ax, [bp+6]
add ax, 1
push ax
mov ax, [bp+4]
add ax, 1
push ax
call FillRect
jmp near draw_tile_done

draw_coin_tile:
push word color_sky
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word 0
push word 0
push word sprite_coin
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call DrawSprite
jmp near draw_tile_done

draw_flagpole:
push word color_sky
push word 16
push word 16
push word [bp+6]
push word [bp+4]
call FillRect

push word color_white
push word 16
push word 4
push word [bp+6]
mov ax, [bp+4]
add ax, 6
push ax
call FillRect

cmp word [bp+6], 32
jne check_flag_base

push word color_light_green
push word 10
push word 10
mov ax, [bp+6]
add ax, 2
push ax
mov ax, [bp+4]
sub ax, 4
push ax
call FillRect

check_flag_base:
cmp word [bp+6], 144
jne draw_tile_done

push word color_brown
push word 8
push word 16
mov ax, [bp+6]
add ax, 8
push ax
push word [bp+4]
call FillRect

draw_tile_done:
pop dx
pop cx
pop bx
pop ax
pop bp
ret 6


DrawMap:

push bp
mov bp, sp
sub sp, 10

push ax
push bx
push cx
push dx
push si
push di

mov ax, [bp+4]
mov cl, 4
shr ax, cl
mov [bp-6], ax

mov ax, [bp+4]
and ax, 15
mov [bp-8], ax

mov word [bp-10], 20
cmp word [bp-8], 0
je draw_map_count_ready
mov word [bp-10], 21

draw_map_count_ready:
mov word [bp-2], 0

draw_row:
mov word [bp-4], 0

draw_column:
mov ax, [bp-2]
mov cl, 6
shl ax, cl

mov bx, [bp-2]
mov cl, 2
shl bx, cl

sub ax, bx

mov bx, [bp-6]
add bx, [bp-4]
add ax, bx

mov si, ax
xor ax, ax
mov al, [level_working+si]

push ax

mov ax, [bp-2]
mov cl, 4
shl ax, cl
push ax

mov ax, [bp-4]
mov cl, 4
shl ax, cl
sub ax, [bp-8]
push ax

call DrawTile

inc word [bp-4]
mov ax, [bp-4]
cmp ax, [bp-10]
jb draw_column

inc word [bp-2]
cmp word [bp-2], 12
jb draw_row

pop di
pop si
pop dx
pop cx
pop bx
pop ax

mov sp, bp
pop bp
ret 2


; ==========================================
; MODULE 4 - SPRITE SYSTEM
; ==========================================

frame_phase: db 0

DrawSprite:

push bp
mov bp, sp
sub sp, 12

push ax
push bx
push cx
push dx
push si
push di
push es

cmp word [bp+16], 0
je sprite_start

cmp byte [frame_phase], 0
je sprite_start

jmp near sprite_done

sprite_start:
mov word [bp-2], 0

sprite_row:
mov word [bp-4], 0

sprite_column:
mov ax, [bp-4]

cmp word [bp+14], 0
je sprite_normal

mov bx, [bp+8]
dec bx
sub bx, ax
mov ax, bx

sprite_normal:
mov [bp-6], ax

mov ax, [bp-2]
mov bx, [bp+8]
mul bx

add ax, [bp-6]

mov si, [bp+12]
add si, ax

mov al, [si]
mov [bp-12], al

cmp al, color_transparent
je sprite_next

mov ax, [bp+4]
add ax, [bp-4]
mov [bp-8], ax

cmp ax, 0
jl sprite_next
cmp ax, screen_width
jge sprite_next

mov ax, [bp+6]
add ax, [bp-2]
mov [bp-10], ax

cmp ax, 0
jl sprite_next
cmp ax, screen_height
jge sprite_next

mov ax, [bp-10]
mov bx, ax

mov cl, 8
shl ax, cl

mov cl, 6
shl bx, cl

add ax, bx
add ax, [bp-8]
mov di, ax

mov ax, [render_seg]
mov es, ax

mov al, [bp-12]
mov [es:di], al

sprite_next:
inc word [bp-4]
mov ax, [bp-4]
cmp ax, [bp+8]
jb sprite_column

inc word [bp-2]
mov ax, [bp-2]
cmp ax, [bp+10]
jae sprite_done

jmp near sprite_row

sprite_done:
pop es
pop di
pop si
pop dx
pop cx
pop bx
pop ax

mov sp, bp
pop bp
ret 14


UpdateSpriteFrame:
push ax
xor byte [frame_phase], 1
pop ax
ret


; ==========================================
; MODULE 5 - FRAME BUFFER
; ==========================================

clear_buffer:

push ax
push cx
push di
push es

mov ax, [buffer_seg]
mov es, ax

xor di, di
mov ax, 0
mov cx, screen_size

cld
rep stosw

pop es
pop di
pop cx
pop ax
ret


copy_buffer:

push ax
push cx
push si
push di
push ds
push es

mov ax, [cs:buffer_seg]
mov ds, ax

mov ax, 0xA000
mov es, ax

xor si, si
xor di, di

mov cx, screen_size

cld
rep movsw

pop es
pop ds
pop di
pop si
pop cx
pop ax
ret


; ==========================================
; MODULE 11 - ENEMIES AND SHELLS
; ==========================================

InitEnemies:

push ax
push bx
push cx

mov bx, enemy_table

; Goomba 0
mov byte [bx+0], 1
mov byte [bx+1], 0
mov word [bx+2], 180
mov word [bx+4], 144
mov word [bx+6], -1
mov word [bx+8], 0
mov byte [bx+10], 0
add bx, enemy_rec_size

; Goomba 1
mov byte [bx+0], 1
mov byte [bx+1], 0
mov word [bx+2], 420
mov word [bx+4], 144
mov word [bx+6], -1
mov word [bx+8], 0
mov byte [bx+10], 0
add bx, enemy_rec_size

; Goomba 2
mov byte [bx+0], 1
mov byte [bx+1], 0
mov word [bx+2], 620
mov word [bx+4], 144
mov word [bx+6], -1
mov word [bx+8], 0
mov byte [bx+10], 0
add bx, enemy_rec_size

; Goomba 3
mov byte [bx+0], 1
mov byte [bx+1], 0
mov word [bx+2], 760
mov word [bx+4], 144
mov word [bx+6], -1
mov word [bx+8], 0
mov byte [bx+10], 0
add bx, enemy_rec_size

; Koopa 0
mov byte [bx+0], 2
mov byte [bx+1], 0
mov word [bx+2], 320
mov word [bx+4], 144
mov word [bx+6], -1
mov word [bx+8], 0
mov byte [bx+10], 0
add bx, enemy_rec_size

; Koopa 1
mov byte [bx+0], 2
mov byte [bx+1], 0
mov word [bx+2], 690
mov word [bx+4], 144
mov word [bx+6], -1
mov word [bx+8], 0
mov byte [bx+10], 0

pop cx
pop bx
pop ax
ret


IsSolidTile:

push bp
mov bp, sp

mov ax, [bp+4]
cmp ax, 0
je not_solid_tile
cmp ax, 11
je not_solid_tile
cmp ax, 12
je not_solid_tile

mov ax, 1
jmp is_solid_done

not_solid_tile:
xor ax, ax

is_solid_done:
pop bp
ret 2


UpdateEnemies:

push ax
push bx
push cx
push dx
push si
push di

mov bx, enemy_table
mov cx, enemy_count

enemy_update_loop:

push cx

cmp byte [bx+0], 0
je near next_enemy_record
cmp byte [bx+1], 4
je near next_enemy_record

mov dx, [camera_x]

cmp byte [bx+1], 0
jne enemy_active_check

mov ax, dx
add ax, 336
cmp [bx+2], ax
jg near next_enemy_record

mov byte [bx+1], 1
jmp enemy_active_check

enemy_active_check:
cmp word [bx+4], 200
jle check_left_despawn
mov byte [bx+1], 4
jmp near next_enemy_record

check_left_despawn:
mov ax, dx
sub ax, 64
cmp [bx+2], ax
jge check_flat_timer
mov byte [bx+1], 4
jmp near next_enemy_record

check_flat_timer:
cmp byte [bx+0], 1
jne check_kick_grace
cmp byte [bx+1], 2
jne check_kick_grace

dec byte [bx+10]
jnz near next_enemy_record
mov byte [bx+1], 4
jmp near next_enemy_record

check_kick_grace:
cmp byte [bx+0], 2
jne enemy_move_step
cmp byte [bx+1], 3
jne enemy_move_step

cmp byte [bx+10], 0
je enemy_move_step
dec byte [bx+10]

enemy_move_step:
cmp byte [bx+1], 1
je do_enemy_horiz
cmp byte [bx+1], 3
je do_enemy_horiz
jmp enemy_gravity_step

do_enemy_horiz:
mov ax, [bx+6]
add [bx+2], ax

cmp word [bx+6], 0
jl check_enemy_wall_left

mov ax, [bx+4]
add ax, 8
push ax
mov ax, [bx+2]
add ax, 15
push ax
call GetTile

push ax
call IsSolidTile
cmp ax, 1
jne enemy_gravity_step

neg word [bx+6]
mov ax, [bx+6]
add [bx+2], ax
jmp enemy_gravity_step

check_enemy_wall_left:
cmp word [bx+2], 0
jge check_left_tile_solid
mov word [bx+2], 0
neg word [bx+6]
jmp enemy_gravity_step

check_left_tile_solid:
mov ax, [bx+4]
add ax, 8
push ax
push word [bx+2]
call GetTile

push ax
call IsSolidTile
cmp ax, 1
jne enemy_gravity_step

neg word [bx+6]
mov ax, [bx+6]
add [bx+2], ax

enemy_gravity_step:
mov ax, [bx+4]
add ax, 16
push ax
mov ax, [bx+2]
add ax, 8
push ax
call GetTile

push ax
call IsSolidTile
cmp ax, 1
je enemy_on_floor

inc word [bx+8]
mov ax, [bx+8]
add [bx+4], ax
jmp check_shell_vs_enemies

enemy_on_floor:
mov word [bx+8], 0
mov ax, [bx+4]
and ax, 0xFFF0
mov [bx+4], ax

cmp byte [bx+1], 1
jne check_shell_vs_enemies

cmp word [bx+6], 0
jl check_ledge_left

mov ax, [bx+4]
add ax, 16
push ax
mov ax, [bx+2]
add ax, 16
push ax
call GetTile
push ax
call IsSolidTile
cmp ax, 1
je check_shell_vs_enemies
neg word [bx+6]
jmp check_shell_vs_enemies

check_ledge_left:
mov ax, [bx+4]
add ax, 16
push ax
mov ax, [bx+2]
dec ax
push ax
call GetTile
push ax
call IsSolidTile
cmp ax, 1
je check_shell_vs_enemies
neg word [bx+6]

check_shell_vs_enemies:
cmp byte [bx+0], 2
jne check_mario_enemy_col
cmp byte [bx+1], 3
jne check_mario_enemy_col

mov si, enemy_table
mov di, enemy_count

shell_hit_loop:
cmp si, bx
je next_shell_target

cmp byte [si+0], 0
je next_shell_target
cmp byte [si+1], 1
jb next_shell_target
cmp byte [si+1], 3
ja next_shell_target

mov ax, [bx+2]
add ax, 16
cmp ax, [si+2]
jle next_shell_target

mov ax, [si+2]
add ax, 16
cmp ax, [bx+2]
jle next_shell_target

mov ax, [bx+4]
add ax, 16
cmp ax, [si+4]
jle next_shell_target

mov ax, [si+4]
add ax, 16
cmp ax, [bx+4]
jle next_shell_target

mov byte [si+1], 4
push word 500
call AddScore

next_shell_target:
add si, enemy_rec_size
dec di
jnz shell_hit_loop

check_mario_enemy_col:
cmp byte [bx+0], 1
jne do_mario_aabb
cmp byte [bx+1], 2
je near next_enemy_record

do_mario_aabb:
mov si, [mario_world_x]

mov di, 16
cmp byte [mario_state], 1
jne mario_box_ready
mov di, 32

mario_box_ready:
mov ax, [bx+2]
add ax, 16
cmp si, ax
jge near next_enemy_record

mov ax, si
add ax, 16
cmp ax, [bx+2]
jle near next_enemy_record

mov ax, [bx+4]
add ax, 16
cmp [mario_y], ax
jge near next_enemy_record

mov ax, [mario_y]
add ax, di
cmp ax, [bx+4]
jle near next_enemy_record

cmp word [mario_vy], 0
jle handle_mario_hazard

mov ax, [mario_y]
add ax, di
mov dx, [bx+4]
add dx, 8
cmp ax, dx
jg handle_mario_hazard

mov word [mario_vy], -8
mov byte [mario_on_ground], 0

mov cl, [stomp_chain]
cmp cl, 3
jbe stomp_shift_ok
mov cl, 3
stomp_shift_ok:
mov ax, 100
shl ax, cl
push ax
call AddScore
inc byte [stomp_chain]

cmp byte [bx+0], 1
jne stomp_koopa

mov byte [bx+1], 2
mov word [bx+6], 0
mov byte [bx+10], 20
jmp near next_enemy_record

stomp_koopa:
mov byte [bx+1], 2
mov word [bx+6], 0
mov byte [bx+10], 0
jmp near next_enemy_record

handle_mario_hazard:
cmp byte [bx+0], 2
jne damage_mario
cmp byte [bx+1], 2
jne check_sliding_grace

mov byte [bx+1], 3
mov byte [bx+10], 8
push word 400
call AddScore

mov ax, si
add ax, 8
mov dx, [bx+2]
add dx, 8
cmp ax, dx
jl kick_shell_right

mov word [bx+6], -6
jmp near next_enemy_record

kick_shell_right:
mov word [bx+6], 6
jmp near next_enemy_record

check_sliding_grace:
cmp byte [bx+1], 3
jne damage_mario
cmp byte [bx+10], 0
jne near next_enemy_record

damage_mario:
cmp byte [mario_invuln], 0
jne near next_enemy_record

cmp byte [mario_state], 1
jne kill_mario_attempt

mov byte [mario_state], 0
mov byte [health], 1
add word [mario_y], 16
mov byte [mario_invuln], 45
jmp near next_enemy_record

kill_mario_attempt:
call TriggerDeath
pop cx
jmp enemy_update_done

next_enemy_record:
pop cx
add bx, enemy_rec_size
dec cx
jnz near enemy_update_loop

enemy_update_done:
pop di
pop si
pop dx
pop cx
pop bx
pop ax
ret


DrawEnemies:

push ax
push bx
push cx
push dx
push si

mov bx, enemy_table
mov cx, enemy_count

draw_enemy_loop:
push cx

cmp byte [bx+0], 0
je near next_draw_enemy
cmp byte [bx+1], 0
je near next_draw_enemy
cmp byte [bx+1], 4
je near next_draw_enemy

mov dx, [bx+2]
sub dx, [camera_x]

cmp dx, -16
jl near next_draw_enemy
cmp dx, screen_width
jge near next_draw_enemy

cmp byte [bx+0], 1
jne select_koopa_sprite

mov si, sprite_goomba
cmp byte [bx+1], 2
jne do_draw_enemy_sprite
mov si, sprite_goomba_flat
jmp do_draw_enemy_sprite

select_koopa_sprite:
mov si, sprite_koopa
cmp byte [bx+1], 2
je use_shell_sprite
cmp byte [bx+1], 3
je use_shell_sprite
jmp do_draw_enemy_sprite

use_shell_sprite:
mov si, sprite_koopa_shell

do_draw_enemy_sprite:
xor ax, ax
cmp word [bx+6], 0
jle push_enemy_sprite_args
mov ax, 1

push_enemy_sprite_args:
push word 0
push ax
push si
push word 16
push word 16
push word [bx+4]
push dx
call DrawSprite

next_draw_enemy:
pop cx
add bx, enemy_rec_size
dec cx
jnz near draw_enemy_loop

pop si
pop dx
pop cx
pop bx
pop ax
ret


; ==========================================
; MODULE 12 - BLOCKS, COINS AND POWER-UPS
; ==========================================

CollectCoin:

push ax

inc byte [coins]
push word 200
call AddScore

cmp byte [coins], 100
jb collect_coin_done

sub byte [coins], 100
cmp word [lives], max_lives
jae collect_coin_done
inc word [lives]

collect_coin_done:
pop ax
ret


CheckHeadHit:

push ax
push bx
push cx
push dx
push si

mov bx, [mario_world_x]
add bx, 8

mov dx, [mario_y]
dec dx

cmp bx, 0
jl near head_hit_done
cmp dx, 0
jl near head_hit_done

mov cl, 4
shr bx, cl
shr dx, cl

cmp bx, map_width
jae near head_hit_done
cmp dx, map_height
jae near head_hit_done

mov si, dx
mov cl, 6
shl si, cl
mov ax, dx
shl ax, 1
shl ax, 1
sub si, ax
add si, bx

mov al, [level_working+si]

cmp al, 2
jne check_qblock_coin

mov word [mario_vy], 2

cmp byte [mario_state], 1
jne near head_hit_done

mov byte [level_working+si], 0
push word 50
call AddScore
jmp near head_hit_done

check_qblock_coin:
cmp al, 3
jne check_qblock_mush

mov byte [level_working+si], 5
mov word [mario_vy], 2
call CollectCoin
jmp near head_hit_done

check_qblock_mush:
cmp al, 4
jne near head_hit_done

mov byte [level_working+si], 5
mov word [mario_vy], 2

mov byte [mush_active], 1
mov cl, 4
shl bx, cl
mov [mush_x], bx

dec dx
shl dx, cl
mov [mush_y], dx
mov word [mush_vx], 1
mov word [mush_vy], 0

head_hit_done:
pop si
pop dx
pop cx
pop bx
pop ax
ret


UpdateMushroom:

push ax
push bx
push cx
push dx
push si

cmp byte [mush_active], 0
je near mush_update_done

mov ax, [mush_vx]
add [mush_x], ax

cmp word [mush_vx], 0
jl mush_check_left_wall

mov ax, [mush_y]
add ax, 8
push ax
mov ax, [mush_x]
add ax, 15
push ax
call GetTile
push ax
call IsSolidTile
cmp ax, 1
jne mush_check_gravity

neg word [mush_vx]
mov ax, [mush_vx]
add [mush_x], ax
jmp mush_check_gravity

mush_check_left_wall:
cmp word [mush_x], 0
jge mush_left_tile_check
mov word [mush_x], 0
neg word [mush_vx]
jmp mush_check_gravity

mush_left_tile_check:
mov ax, [mush_y]
add ax, 8
push ax
push word [mush_x]
call GetTile
push ax
call IsSolidTile
cmp ax, 1
jne mush_check_gravity

neg word [mush_vx]
mov ax, [mush_vx]
add [mush_x], ax

mush_check_gravity:
mov ax, [mush_y]
add ax, 16
push ax
mov ax, [mush_x]
add ax, 8
push ax
call GetTile
push ax
call IsSolidTile
cmp ax, 1
je mush_on_ground

inc word [mush_vy]
mov ax, [mush_vy]
add [mush_y], ax

cmp word [mush_y], 200
jle mush_check_collect
mov byte [mush_active], 0
jmp near mush_update_done

mush_on_ground:
mov word [mush_vy], 0
mov ax, [mush_y]
and ax, 0xFFF0
mov [mush_y], ax

mush_check_collect:
mov si, [mario_world_x]

mov dx, 16
cmp byte [mario_state], 1
jne mush_mario_h_ok
mov dx, 32

mush_mario_h_ok:
mov ax, [mush_x]
add ax, 16
cmp si, ax
jge near mush_update_done

mov ax, si
add ax, 16
cmp ax, [mush_x]
jle near mush_update_done

mov ax, [mush_y]
add ax, 16
cmp [mario_y], ax
jge near mush_update_done

mov ax, [mario_y]
add ax, dx
cmp ax, [mush_y]
jle near mush_update_done

mov byte [mush_active], 0
push word 1000
call AddScore

cmp byte [mario_state], 0
jne near mush_update_done

mov byte [mario_state], 1
mov byte [health], 2
sub word [mario_y], 16

mush_update_done:
pop si
pop dx
pop cx
pop bx
pop ax
ret


DrawMushroom:

push ax
push bx

cmp byte [mush_active], 0
je draw_mush_done

mov bx, [mush_x]
sub bx, [camera_x]

cmp bx, -16
jl draw_mush_done
cmp bx, screen_width
jge draw_mush_done

push word 0
push word 0
push word sprite_mushroom
push word 16
push word 16
push word [mush_y]
push bx
call DrawSprite

draw_mush_done:
pop bx
pop ax
ret


CheckCoinOverlap:

push ax
push bx
push dx

mov bx, [mario_world_x]

mov dx, [mario_y]
add dx, 4
push dx
mov ax, bx
add ax, 4
push ax
call CheckAndCollectTileCoin

mov dx, [mario_y]
add dx, 4
push dx
mov ax, bx
add ax, 11
push ax
call CheckAndCollectTileCoin

mov dx, [mario_y]
add dx, 12
cmp byte [mario_state], 1
jne coin_bottom_y_ready
add dx, 16

coin_bottom_y_ready:
push dx
mov ax, bx
add ax, 4
push ax
call CheckAndCollectTileCoin

push dx
mov ax, bx
add ax, 11
push ax
call CheckAndCollectTileCoin

pop dx
pop bx
pop ax
ret


CheckAndCollectTileCoin:

push bp
mov bp, sp
push ax
push bx
push cx
push si

mov bx, [bp+4]
mov ax, [bp+6]

cmp bx, 0
jl check_tile_coin_done
cmp ax, 0
jl check_tile_coin_done

mov cl, 4
shr bx, cl
shr ax, cl

cmp bx, map_width
jae check_tile_coin_done
cmp ax, map_height
jae check_tile_coin_done

mov si, ax
mov cl, 6
shl si, cl
mov cx, ax
shl cx, 1
shl cx, 1
sub si, cx
add si, bx

cmp byte [level_working+si], 11
jne check_tile_coin_done

mov byte [level_working+si], 0
call CollectCoin

check_tile_coin_done:
pop si
pop cx
pop bx
pop ax
pop bp
ret 4


; ==========================================
; MODULE 13 - SCORE, HEALTH, LIVES AND HUD
; ==========================================

AddScore:

push bp
mov bp, sp
push ax

mov ax, [bp+4]
add word [score], ax
adc word [score+2], 0

cmp word [score+2], 0x000F
jb add_score_done
ja clamp_score_max
cmp word [score], 0x423F
jbe add_score_done

clamp_score_max:
mov word [score+2], 0x000F
mov word [score], 0x423F

add_score_done:
pop ax
pop bp
ret 2


UpdateTimer:

push ax

cmp word [time_left], 0
je update_timer_done

inc byte [time_tick_cnt]
cmp byte [time_tick_cnt], 18
jb update_timer_done

mov byte [time_tick_cnt], 0
dec word [time_left]

update_timer_done:
pop ax
ret


; CharToGlyphIndex Procedure
; Purpose: Converts ASCII character (32..90) into font_5x7 glyph index (0..58)
; Input: AL = ASCII character
; Output: AX = glyph index, CF=1 if unsupported
; Registers changed: AX

CharToGlyphIndex:

cmp al, 32
jb char_unsupported
cmp al, 90
ja char_unsupported

sub al, 32
xor ah, ah
clc
ret

char_unsupported:
stc
ret


DrawChar5x7:

push bp
mov bp, sp
push ax
push bx
push cx
push dx
push si

mov ax, [bp+8]
call CharToGlyphIndex
jc draw_char_done

mov bx, ax
shl ax, 1
shl ax, 1
add ax, bx
mov si, font_5x7
add si, ax

xor cx, cx

char_col_loop:
mov dl, [si]
xor bx, bx

char_row_loop:
test dl, 1
jz char_next_row

push word color_white
mov ax, [bp+6]
add ax, bx
push ax
mov ax, [bp+4]
add ax, cx
push ax
call PutPixel

char_next_row:
shr dl, 1
inc bx
cmp bx, 7
jb char_row_loop

inc si
inc cx
cmp cx, 5
jb char_col_loop

draw_char_done:
pop si
pop dx
pop cx
pop bx
pop ax
pop bp
ret 6


DrawString5x7:

push bp
mov bp, sp
push ax
push bx
push si

mov bx, [bp+4]
mov si, [bp+8]

draw_str_loop:
xor ax, ax
mov al, [si]
cmp al, 0
je draw_str_done

push ax
push word [bp+6]
push bx
call DrawChar5x7

add bx, 6
inc si
jmp draw_str_loop

draw_str_done:
pop si
pop bx
pop ax
pop bp
ret 6


DrawNumberDec:

push bp
mov bp, sp
push ax
push bx
push cx
push dx
push si
push di

mov ax, [bp+8]
mov dx, [bp+10]
mov di, [bp+12]
xor cx, cx

div10_loop:
mov bx, 10
mov si, ax
mov ax, dx
xor dx, dx
div bx
push ax
mov ax, si
div bx
pop bx
push dx
inc cx
mov dx, bx

mov si, ax
or si, dx
jnz div10_loop

cmp cx, di
jb div10_loop

mov bx, [bp+4]

pop_digits_loop:
pop ax
add al, '0'
push ax
push word [bp+6]
push bx
call DrawChar5x7

add bx, 6
dec cx
jnz pop_digits_loop

pop di
pop si
pop dx
pop cx
pop bx
pop ax
pop bp
ret 10


DrawHeartHUD:

push bp
mov bp, sp
push ax
push bx
push cx
push si

mov si, heart_bitmap
xor cx, cx

heart_row_loop:
xor bx, bx

heart_col_loop:
cmp byte [si], 1
jne heart_next_pixel

push word [bp+8]
mov ax, [bp+6]
add ax, cx
push ax
mov ax, [bp+4]
add ax, bx
push ax
call PutPixel

heart_next_pixel:
inc si
inc bx
cmp bx, 8
jb heart_col_loop

inc cx
cmp cx, 8
jb heart_row_loop

pop si
pop cx
pop bx
pop ax
pop bp
ret 6


DrawHUD:

push ax
push bx

cmp byte [coins], 99
jbe hud_coins_ok
mov byte [coins], 99
hud_coins_ok:

cmp word [lives], max_lives
jbe hud_lives_ok
mov word [lives], max_lives
hud_lives_ok:

cmp byte [health], 2
jbe hud_health_ok
mov byte [health], 2
hud_health_ok:

; 1. MARIO + 6-digit Score (X = 16)
push word hud_str_mario
push word 4
push word 16
call DrawString5x7

push word 6
push word [score+2]
push word [score]
push word 13
push word 16
call DrawNumberDec

; 2. Mini Coin Icon + X + 2-digit Coins (X = 76)
push word color_yellow
push word 6
push word 4
push word 13
push word 76
call FillRect

push word hud_str_x
push word 13
push word 82
call DrawString5x7

xor ax, ax
mov al, [coins]
push word 2
push word 0
push ax
push word 13
push word 89
call DrawNumberDec

; 3. WORLD + 1-1 (X = 116)
push word hud_str_world
push word 4
push word 116
call DrawString5x7

push word hud_str_wval
push word 13
push word 122
call DrawString5x7

; 4. TIME + 3-digit Time Left (X = 162)
push word hud_str_time
push word 4
push word 162
call DrawString5x7

push word 3
push word 0
push word [time_left]
push word 13
push word 165
call DrawNumberDec

; 5. MARIO LIVES: M X 2-digit Lives (X = 204)
push word hud_str_mario
push word 4
push word 204
call DrawString5x7

push word hud_str_x
push word 13
push word 206
call DrawString5x7

push word 2
push word 0
push word [lives]
push word 13
push word 213
call DrawNumberDec

; 6. HP Label + Two Hearts for Health (X = 254)
push word hud_str_hp
push word 4
push word 256
call DrawString5x7

mov bx, color_dark_gray
cmp byte [health], 1
jb draw_heart_1
mov bx, color_red
draw_heart_1:
push bx
push word 12
push word 252
call DrawHeartHUD

mov bx, color_dark_gray
cmp byte [health], 2
jb draw_heart_2
mov bx, color_red
draw_heart_2:
push bx
push word 12
push word 264
call DrawHeartHUD

pop bx
pop ax
ret


; ==========================================
; SPRITE DATA (ALL 12 REQUIRED SPRITES)
; ==========================================

; 1. Small Mario Stand - 16x16
sprite_mario:
db 0,0,0,4,4,4,4,4,0,0,0,0,0,0,0,0
db 0,0,4,4,4,4,4,4,4,4,4,0,0,0,0,0
db 0,0,6,6,6,14,14,6,14,0,0,0,0,0,0,0
db 0,6,14,6,14,14,14,6,14,14,14,0,0,0,0,0
db 0,6,14,6,6,14,14,14,6,14,14,14,0,0,0,0
db 0,6,6,14,14,14,14,6,6,6,6,0,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,0,0,0,0,0,0
db 0,0,4,4,1,4,4,4,1,4,4,0,0,0,0,0
db 0,4,4,4,1,4,4,4,1,4,4,4,0,0,0,0
db 4,4,4,4,1,1,1,1,1,4,4,4,4,0,0,0
db 14,14,4,1,14,1,1,14,1,4,14,14,0,0,0,0
db 14,14,14,1,1,1,1,1,1,14,14,14,0,0,0,0
db 14,14,1,1,1,1,1,1,1,1,14,14,0,0,0,0
db 0,0,1,1,1,0,0,1,1,1,0,0,0,0,0,0
db 0,6,6,6,0,0,0,0,6,6,6,0,0,0,0,0
db 6,6,6,6,0,0,0,0,6,6,6,6,0,0,0,0

; 2. Small Mario Run - 16x16
sprite_mario_run:
db 0,0,0,4,4,4,4,4,0,0,0,0,0,0,0,0
db 0,0,4,4,4,4,4,4,4,4,4,0,0,0,0,0
db 0,0,6,6,6,14,14,6,14,0,0,0,0,0,0,0
db 0,6,14,6,14,14,14,6,14,14,14,0,0,0,0,0
db 0,6,14,6,6,14,14,14,6,14,14,14,0,0,0,0
db 0,6,6,14,14,14,14,6,6,6,6,0,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,0,0,0,0,0,0
db 0,0,0,4,4,1,4,4,1,0,0,0,0,0,0,0
db 0,0,4,4,4,1,4,4,1,14,14,0,0,0,0,0
db 0,14,14,4,1,1,1,1,1,14,14,0,0,0,0,0
db 0,14,14,1,1,14,1,1,1,0,0,0,0,0,0,0
db 0,0,1,1,1,1,1,1,1,1,0,0,0,0,0,0
db 0,6,6,1,1,0,0,1,1,6,6,0,0,0,0,0
db 6,6,6,0,0,0,0,0,0,6,6,6,0,0,0,0
db 6,6,0,0,0,0,0,0,0,0,6,6,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; 3. Small Mario Jump - 16x16
sprite_mario_jump:
db 0,0,0,0,0,0,0,0,0,0,0,14,14,14,0,0
db 0,0,0,4,4,4,4,4,0,0,0,14,14,14,0,0
db 0,0,4,4,4,4,4,4,4,4,4,4,4,0,0,0
db 0,0,6,6,6,14,14,6,14,0,4,4,0,0,0,0
db 0,6,14,6,14,14,14,6,14,14,14,0,0,0,0,0
db 0,6,14,6,6,14,14,14,6,14,14,14,0,0,0,0
db 0,6,6,14,14,14,14,6,6,6,6,0,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,0,0,0,0,0,0
db 0,4,4,4,1,4,4,4,1,4,4,0,0,0,0,0
db 14,14,4,1,1,1,1,1,1,1,0,0,0,0,0,0
db 14,14,1,1,14,1,1,14,1,1,0,0,0,0,0,0
db 0,0,1,1,1,1,1,1,1,1,6,6,0,0,0,0
db 0,6,6,1,1,1,0,0,1,1,6,6,0,0,0,0
db 6,6,6,0,0,0,0,0,0,0,6,6,0,0,0,0
db 6,6,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; 4. Super Mario Stand - 16x32
sprite_super_mario:
db 0,0,0,0,4,4,4,4,4,4,0,0,0,0,0,0
db 0,0,0,4,4,4,4,4,4,4,4,4,0,0,0,0
db 0,0,4,4,4,4,4,4,4,4,4,4,4,0,0,0
db 0,0,6,6,6,6,14,14,6,14,0,0,0,0,0,0
db 0,6,6,14,6,14,14,14,6,14,14,14,0,0,0,0
db 0,6,6,14,6,6,14,14,14,6,14,14,14,0,0,0
db 0,6,6,6,14,14,14,14,6,6,6,6,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,14,0,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,0,0,0,0,0,0
db 0,0,4,4,4,1,4,4,4,1,4,4,0,0,0,0
db 0,4,4,4,4,1,4,4,4,1,4,4,4,0,0,0
db 4,4,4,4,4,1,1,1,1,1,4,4,4,4,0,0
db 4,4,4,4,1,1,1,1,1,1,1,4,4,4,0,0
db 14,14,4,4,1,14,1,1,14,1,4,4,14,14,0,0
db 14,14,14,1,1,1,1,1,1,1,1,14,14,14,0,0
db 14,14,14,1,1,1,1,1,1,1,1,14,14,14,0,0
db 14,14,1,1,1,1,1,1,1,1,1,1,14,14,0,0
db 0,0,1,1,1,1,1,1,1,1,1,1,0,0,0,0
db 0,0,1,1,1,1,1,1,1,1,1,1,0,0,0,0
db 0,0,1,1,1,1,0,0,1,1,1,1,0,0,0,0
db 0,0,1,1,1,1,0,0,1,1,1,1,0,0,0,0
db 0,0,1,1,1,0,0,0,0,1,1,1,0,0,0,0
db 0,0,1,1,1,0,0,0,0,1,1,1,0,0,0,0
db 0,0,1,1,1,0,0,0,0,1,1,1,0,0,0,0
db 0,0,1,1,1,0,0,0,0,1,1,1,0,0,0,0
db 0,6,6,6,6,0,0,0,0,6,6,6,6,0,0,0
db 0,6,6,6,6,0,0,0,0,6,6,6,6,0,0,0
db 6,6,6,6,6,0,0,0,0,6,6,6,6,6,0,0
db 6,6,6,6,6,0,0,0,0,6,6,6,6,6,0,0
db 6,6,6,6,6,0,0,0,0,6,6,6,6,6,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; 5. Super Mario Run - 16x32
sprite_super_mario_run:
db 0,0,0,0,4,4,4,4,4,4,0,0,0,0,0,0
db 0,0,0,4,4,4,4,4,4,4,4,4,0,0,0,0
db 0,0,4,4,4,4,4,4,4,4,4,4,4,0,0,0
db 0,0,6,6,6,6,14,14,6,14,0,0,0,0,0,0
db 0,6,6,14,6,14,14,14,6,14,14,14,0,0,0,0
db 0,6,6,14,6,6,14,14,14,6,14,14,14,0,0,0
db 0,6,6,6,14,14,14,14,6,6,6,6,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,14,0,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,0,0,0,0,0,0
db 0,0,0,4,4,4,1,4,4,1,4,0,0,0,0,0
db 0,0,4,4,4,4,1,4,4,1,14,14,0,0,0,0
db 0,4,4,4,4,1,1,1,1,1,14,14,14,0,0,0
db 14,14,4,4,1,1,14,1,1,14,14,14,0,0,0,0
db 14,14,14,1,1,1,1,1,1,1,0,0,0,0,0,0
db 14,14,1,1,1,1,1,1,1,1,0,0,0,0,0,0
db 0,0,1,1,1,1,1,1,1,1,1,0,0,0,0,0
db 0,0,1,1,1,1,1,1,1,1,1,0,0,0,0,0
db 0,0,1,1,1,1,0,0,1,1,1,1,0,0,0,0
db 0,1,1,1,1,0,0,0,0,1,1,1,1,0,0,0
db 0,1,1,1,0,0,0,0,0,0,1,1,1,0,0,0
db 1,1,1,0,0,0,0,0,0,0,0,1,1,1,0,0
db 1,1,0,0,0,0,0,0,0,0,0,0,1,1,0,0
db 6,6,6,0,0,0,0,0,0,0,0,6,6,6,0,0
db 6,6,6,6,0,0,0,0,0,0,0,6,6,6,6,0
db 6,6,6,6,0,0,0,0,0,0,0,6,6,6,6,0
db 6,6,6,0,0,0,0,0,0,0,0,0,6,6,6,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; 6. Super Mario Jump - 16x32
sprite_super_mario_jump:
db 0,0,0,0,0,0,0,0,0,0,0,0,14,14,14,0
db 0,0,0,0,4,4,4,4,4,4,0,0,14,14,14,0
db 0,0,0,4,4,4,4,4,4,4,4,4,4,4,0,0
db 0,0,4,4,4,4,4,4,4,4,4,4,4,0,0,0
db 0,0,6,6,6,6,14,14,6,14,0,0,0,0,0,0
db 0,6,6,14,6,14,14,14,6,14,14,14,0,0,0,0
db 0,6,6,14,6,6,14,14,14,6,14,14,14,0,0,0
db 0,6,6,6,14,14,14,14,6,6,6,6,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,14,0,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,0,0,0,0,0,0
db 0,4,4,4,4,1,4,4,4,1,4,4,0,0,0,0
db 4,4,4,4,1,1,1,1,1,1,1,0,0,0,0,0
db 14,14,4,1,1,14,1,1,14,1,1,0,0,0,0,0
db 14,14,14,1,1,1,1,1,1,1,1,0,0,0,0,0
db 14,14,1,1,1,1,1,1,1,1,1,0,0,0,0,0
db 0,0,1,1,1,1,1,1,1,1,1,6,6,0,0,0
db 0,0,1,1,1,1,1,1,1,1,1,6,6,6,0,0
db 0,0,1,1,1,1,0,0,1,1,1,6,6,6,0,0
db 0,6,6,1,1,1,0,0,0,1,1,6,6,6,0,0
db 6,6,6,6,0,0,0,0,0,0,0,6,6,0,0,0
db 6,6,6,6,0,0,0,0,0,0,0,0,0,0,0,0
db 6,6,6,0,0,0,0,0,0,0,0,0,0,0,0,0
times 160 db 0

; 7. Goomba Walk - 16x16
sprite_goomba:
db 0,0,0,0,0,0,6,6,6,6,0,0,0,0,0,0
db 0,0,0,0,0,6,6,6,6,6,6,0,0,0,0,0
db 0,0,0,0,6,6,6,6,6,6,6,6,0,0,0,0
db 0,0,0,6,6,6,6,6,6,6,6,6,6,0,0,0
db 0,0,6,6,0,0,6,6,6,6,0,0,6,6,0,0
db 0,6,6,6,15,0,6,6,6,6,0,15,6,6,6,0
db 0,6,6,6,15,0,6,6,6,6,0,15,6,6,6,0
db 6,6,6,6,15,15,6,6,6,6,15,15,6,6,6,6
db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
db 0,0,0,0,6,6,6,0,0,6,6,6,0,0,0,0
db 0,0,0,6,6,6,6,0,0,6,6,6,6,0,0,0
db 0,0,6,6,6,6,6,0,0,6,6,6,6,6,0,0

; 8. Goomba Flat (Squished) - 16x16
sprite_goomba_flat:
times 160 db 0
db 0,0,6,6,6,6,6,6,6,6,6,6,6,6,0,0
db 0,6,6,15,6,6,6,6,6,6,6,6,15,6,6,0
db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
db 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
db 0,0,14,14,14,14,14,14,14,14,14,14,14,14,0,0
db 0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0

; 9. Koopa - 16x16
sprite_koopa:
db 0,0,0,0,0,0,0,0,0,10,10,10,0,0,0,0
db 0,0,0,0,0,0,0,0,10,10,15,10,10,0,0,0
db 0,0,0,0,0,0,0,0,10,10,0,10,10,10,0,0
db 0,0,0,0,0,0,0,0,14,14,14,14,14,0,0,0
db 0,0,0,10,10,10,10,0,14,14,14,0,0,0,0,0
db 0,0,10,10,15,10,10,10,14,14,0,0,0,0,0,0
db 0,10,10,15,10,10,15,10,10,14,0,0,0,0,0,0
db 0,10,15,10,10,15,10,10,10,14,0,0,0,0,0,0
db 0,10,10,10,10,10,10,10,10,14,0,0,0,0,0,0
db 0,0,15,15,15,15,15,15,14,14,0,0,0,0,0,0
db 0,0,0,14,14,14,14,14,14,0,0,0,0,0,0,0
db 0,0,0,14,14,0,0,14,14,0,0,0,0,0,0,0
db 0,0,14,14,14,0,0,14,14,14,0,0,0,0,0,0
db 0,0,14,14,0,0,0,0,14,14,0,0,0,0,0,0
db 0,6,6,6,0,0,0,0,6,6,6,0,0,0,0,0
db 6,6,6,6,0,0,0,0,6,6,6,6,0,0,0,0

; 10. Koopa Shell - 16x16
sprite_koopa_shell:
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,10,10,10,10,10,10,0,0,0,0,0
db 0,0,0,10,10,15,10,10,15,10,10,10,0,0,0,0
db 0,0,10,10,15,10,10,15,10,10,15,10,10,0,0,0
db 0,10,10,15,10,10,15,10,10,15,10,10,10,10,0,0
db 0,10,10,10,10,10,10,10,10,10,10,10,10,10,0,0
db 10,10,15,10,10,15,10,10,15,10,10,15,10,10,10,0
db 10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,0
db 0,15,15,15,15,15,15,15,15,15,15,15,15,15,0,0
db 0,0,15,15,15,15,15,15,15,15,15,15,15,0,0,0
db 0,0,0,14,14,14,14,14,14,14,14,14,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; 11. Mushroom - 16x16
sprite_mushroom:
db 0,0,0,0,0,4,4,4,4,4,4,0,0,0,0,0
db 0,0,0,4,4,4,4,15,15,4,4,4,4,0,0,0
db 0,0,4,4,15,4,4,15,15,4,4,15,4,4,0,0
db 0,4,4,15,15,15,4,4,4,4,15,15,15,4,4,0
db 0,4,4,15,15,15,4,4,4,4,15,15,15,4,4,0
db 4,4,4,4,15,4,4,4,4,4,4,15,4,4,4,4
db 4,4,4,4,4,4,4,15,15,4,4,4,4,4,4,4
db 4,4,15,15,4,4,15,15,15,15,4,4,15,15,4,4
db 4,4,15,15,4,4,4,15,15,4,4,4,15,15,4,4
db 0,4,4,4,4,4,4,4,4,4,4,4,4,4,4,0
db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
db 0,0,0,14,14,0,14,14,14,14,0,14,14,0,0,0
db 0,0,0,14,14,0,14,14,14,14,0,14,14,0,0,0
db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; 12. Coin - 16x16
sprite_coin:
db 0,0,0,0,0,0,14,14,14,14,0,0,0,0,0,0
db 0,0,0,0,0,14,14,15,15,14,14,0,0,0,0,0
db 0,0,0,0,14,14,15,14,14,6,14,14,0,0,0,0
db 0,0,0,0,14,15,14,14,14,14,6,14,0,0,0,0
db 0,0,0,0,14,15,14,6,6,14,6,14,0,0,0,0
db 0,0,0,0,14,15,14,6,6,14,6,14,0,0,0,0
db 0,0,0,0,14,15,14,6,6,14,6,14,0,0,0,0
db 0,0,0,0,14,15,14,6,6,14,6,14,0,0,0,0
db 0,0,0,0,14,15,14,6,6,14,6,14,0,0,0,0
db 0,0,0,0,14,15,14,6,6,14,6,14,0,0,0,0
db 0,0,0,0,14,15,14,14,14,14,6,14,0,0,0,0
db 0,0,0,0,14,14,15,14,14,6,14,14,0,0,0,0
db 0,0,0,0,0,14,14,6,6,14,14,0,0,0,0,0
db 0,0,0,0,0,0,14,14,14,14,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; Stack and End Marker
stack_bottom:
times 512 db 0
stack_top:
program_end: