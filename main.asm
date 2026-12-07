bits 64
section .data
  map_easy db "#########################",10,"#@......................#",10,"#.#####.......#####.....#",10,"#.......................#",10,"#...###.........###.....#",10,"#.......................#",10,"#.......#.......#.......#",10,"#.......................#",10,"#..###.........###......#",10,"#.......................#",10,"#.......#########.......#",10,"#.......................#",10,"#.####.............####.#",10,"#......................S#",10,"#########################",10 
  LENGHT_MAP equ $ - map_easy
  LEN_LINE equ 26 ; lenght of a line WITH the line break
  map_medium db "#########################",10,"#@#...#.......#.........#",10,"#.###.#.#.###.#.#######.#",10,"#...#...#...........#...#",10,"###.#.#.###.#######.#.#.#",10,"#.#.#.#...#.......#.#.#.#",10,"#.#.###.#.#.#####.#.#.#.#",10,"#.#.....#...#.....#.#.#.#",10,"#.#######.###.#######.#.#",10,"#.....#.....#...#.....#.#",10,"#.###.#.###.###.#.#####.#",10,"#.#...#...#...#...#.....#",10,"#.#######.###.#####.#####",10,"#...........#..........S#",10,"#########################",10
  map_hard db "#########################",10,"#@#...#.......#.........#",10,"#.###.#.#.#####.#######.#",10,"#...#...#...........#...#",10,"###.#.#############.#.#.#",10,"#.#.#.#...#.......#.#.#.#",10,"#.#.###.#.#.#####.#.#.#.#",10,"#.#.....#...#.....#.#.#.#",10,"#.###########.#######.#.#",10,"#.....#.....#...#.....#.#",10,"#.###.#.###.###.#.#####.#",10,"#.#...#...#...#...#.....#",10,"#.#######.###.#####.#####",10,"#...........#..........S#",10,"#########################",10
  prompt_menu db "Which difficulty ?", 10, "1) Easy", 10, "2) Medium", 10, "3) Hard", 10
  LEN_PROMPT_MENU equ $ - prompt_menu
  win_message db "You win !", 10
  LEN_WIN_MESSAGE equ $ - win_message
  bye_message db "Bye !", 10
  LEN_BYE_MESSAGE equ $ - bye_message
section .bss
  termios resb 36 ; struct termios
  action resb 1 ; buffer for actions
  menu_choice resb 1 ; buffer the map choice
section .text
  global _start
_start:
  ; get current setting
  mov rax, 16            ; sys_ioctl
  mov rdi, 0             ; stdin
  mov rsi, 0x5401        ; TCGETS
  lea rdx, [termios]
  syscall
  ; disable ICANON (bit 1) and ECHO (bit 3) in c_lflag (offset 12)
  and dword [termios+12], ~(2 | 8)
  ; apply
  mov rax, 16
  mov rdi, 0
  mov rsi, 0x5402        ; TCSETS
  lea rdx, [termios]
  syscall
.init:
  mov rax, 1
  mov rdi, 1
  mov rsi, prompt_menu
  mov rdx, LEN_PROMPT_MENU
  syscall
  mov rax, 0
  mov rdi, 0
  lea rsi, [menu_choice] 
  mov rdx, 1
  syscall
  cmp [menu_choice], 49 ; 49 = 1 ASCII
  je .load_easy
  cmp [menu_choice], 50
  je .load_medium
  cmp [menu_choice], 51
  je .load_hard
  jmp .init
.load_easy:
  mov r8, LEN_LINE ; loads the lenght of a line in r8
  mov r9, map_easy ; loads the map in r9
  lea r10, [map_easy + LEN_LINE + 1] ; loads default player location in r10
  jmp .print_map
.load_medium:
  mov r8, LEN_LINE
  mov r9, map_medium
  lea r10, [map_medium + LEN_LINE + 1]
  jmp .print_map
.load_hard:
  mov r8, LEN_LINE
  mov r9, map_hard
  lea r10, [map_hard + LEN_LINE + 1]
  jmp .print_map
.print_map:
  mov rax, 1 
  mov rdi, 1
  mov rsi, r9
  mov rdx, LENGHT_MAP
  syscall
.game:
  mov rax, 0
  mov rdi, 0
  lea rsi, [action]
  mov rdx, 1
  syscall ; read the letter for the action
  cmp [action], 122
  je .top ; if letter z : go up
  cmp [action], 113
  je .left ; if letter q : go on the left
  cmp [action], 115
  je .down ; if letter s : go down
  cmp [action], 100
  je .right ; if letter d : go on the right
  cmp [action], 97
  je .quit ; if letter a : quit
  jmp .game ; if the letter is not recognize : return to .game
.top: ; goal here is to compare the player destination character with the list of character on the map : # : 35 ; . : 46 ; S : 83 ; @ : 64
  cmp byte [r10 - LEN_LINE], 35 ; compare the top character with 35, charactere of #
  je .print_map
  cmp byte [r10 - LEN_LINE], 83
  je .win
  mov byte [r10 - LEN_LINE], 64 ; if it is not a #, put an @ to the new player position
  mov byte [r10], 46 ; put a . to the old player position
  lea r10, [r10 - LEN_LINE] ; update player position in r10
  jmp .print_map
.left: ; goal here is to compare the player destination character with the list of character on the map : # : 35 ; . : 46 ; S : 83 ; @ : 64
  cmp byte [r10 - 1], 35 ; compare the left charactere with 35, charactere of #
  je .print_map
  cmp byte [r10 - 1], 83
  je .win
  mov byte [r10 - 1], 64 ; if it is not a #, put an @ to the new player position
  mov byte [r10], 46 ; put a . to the old player position
  lea r10, [r10 - 1] ; update player position in r10
  jmp .print_map
.down: ; goal here is to compare the player destination character with the list of character on the map : # : 35 ; . : 46 ; S : 83 ; @ : 64
  cmp byte [r10 + LEN_LINE], 35 ; compare the below caractère with 35, charactere of #
  je .print_map
  cmp byte [r10 + LEN_LINE], 83
  je .win
  mov byte [r10 + LEN_LINE], 64 ; if it is not a #, put an @ to the new player position
  mov byte [r10], 46 ; put a . to the old player position
  lea r10, [r10 + LEN_LINE] ; update player position in r10
  jmp .print_map
.right: ; goal here is to compare the player destination character with the list of character on the map : # : 35 ; . : 46 ; S : 83 ; @ : 64
  cmp byte [r10 + 1], 35 ; compare the right charactere with 35, charactere of #
  je .print_map
  cmp byte [r10 + 1], 83
  je .win
  mov byte [r10 + 1], 64 ; if it is not a #, put an @ to the new player position
  mov byte [r10], 46 ; put a . to the old player position
  lea r10, [r10 + 1] ; update player position in r10
  jmp .print_map
.win: ; print win message
  mov rax, 1
  mov rdi, 1
  mov rsi, win_message
  mov rdx, LEN_WIN_MESSAGE
  syscall
  jmp .end
.quit: ; print quit message
  mov rax, 1
  mov rdi, 1
  mov rsi, bye_message
  mov rdx, LEN_BYE_MESSAGE
  syscall
  jmp .end
.end: ; terminate code
  ; recover ICANON/ECHO
  or dword [termios+12], (2 | 8)
  mov rax, 16
  mov rdi, 0
  mov rsi, 0x5402
  lea rdx, [termios]
  syscall
  mov rax, 60
  xor rdi, rdi
  syscall
