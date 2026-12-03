bits 64
section .data
  map_easy db "##########################@......................########################.##.......................##.......................##.......................##.......................##.......................##.......................##.......................##.......................##.......................##......................S##########################"
  LENGHT equ $ - map_easy
  LEN equ 25 ; longueur d'une ligne
  LINES equ (LENGHT / LEN) - 1 ; nombre de lignes
  map_medium db "##########################@......................########################.##.......................##.......................##.......................##.......................##.......................##.......................##.......................##.......................##.......................##......................S##########################"
  map_hard db "##########################@......................########################.##.......................##.......................##.......................##.......................##.......................##.......................##.......................##.......................##.......................##......................S##########################"
  cr db 10 ; caractère de retour à la ligne
  prompt_menu db "Which difficulty ?", 10, "1) Easy", 10, "2) Medium", 10, "3) Hard", 10
  LEN_PROMPT_MENU equ $ - prompt_menu
  win_message db "You won !", 10
  LEN_WIN_MESSAGE equ $ - win_message
  bye_message db "Bye !", 10
  LEN_BYE_MESSAGE equ $ - bye_message
section .bss
  action resb 1 ; buffer pour les actions
  menu_choice resb 1 ; buffer pour le choix de la map
section .text
  global _start
_start:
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
  xor r8, r8 ; initialise le compteur
  cmp [menu_choice], 49 ; 49 = 1 ASCII
  je .load_easy
  cmp [menu_choice], 50
  je .load_medium
  cmp [menu_choice], 51
  je .load_hard
  jmp .init
.load_easy:
  mov r9, map_easy ; ajout de la map dans r9
  mov r12, map_easy ; sauvegarde du pointeur du début de la map
  lea r10, [map_easy + LEN + 1] ; charge la position du joueur par défaut dans r10
  jmp .print_map
.load_medium:
  mov r9, map_medium ; ajout de la map dans r9
  mov r12, map_medium ; sauvegarde du pointeur du début de la map
  lea r10, [map_medium + LEN + 1] ; charge la position du joueur par défaut dans r10
  jmp .print_map
.load_hard:
  mov r9, map_hard ; ajout de la map dans r9
  mov r12, map_hard ; sauvegarde du pointeur du début de la map
  lea r10, [map_hard + LEN + 1] ; charge la position du joueur par défaut dans r10
  jmp .print_map
.print_map:
  mov rax, 1 
  mov rdi, 1
  mov rsi, r9
  mov rdx, LEN ; valeur de la taille d'une ligne
  syscall ; affichage de la première ligne
  mov rax, 1
  mov rdi, 1
  mov rsi, cr
  mov rdx, 1
  syscall ; affichage du retour à la ligne
  inc r8 ; incrémentation de r8 
  add r9, LEN ; ajout de la longueur d'une ligne à r9, ce qui va décaler le pointeur par rapport à map à chaque tour pour afficher la ligne suivant en dessous de la précédente
  cmp r8, LINES ; comparaison pour l'affichage complet de la map en fonctione du nombre de lignes
  jle .print_map ; si le nombre de lignes est atteint, on continue le programme, sinon c'est qu'il y a encore des lignes à afficher
.game:
  xor r8, r8 ; remise à zéro du compteur
  mov r9, r12 ; remise du pointeur de la map au début
  mov rax, 0
  mov rdi, 0
  lea rsi, [action]
  mov rdx, 1
  syscall ; on lit la lettre action
  cmp [action], 122
  je .top ; si la lettre est z on monte
  cmp [action], 113
  je .left ; si la lettre est q on part à gauche
  cmp [action], 115
  je .down ; si la lettre est s on descend
  cmp [action], 100
  je .right ; si la lettre est d on part à droite
  cmp [action], 97
  je .quit ; si la lettre est a on quitte
  jmp .game ; si la lettre n'est pas reconnu on retourne à .game
.top:; comparer au caractère à l'adresse actuelle - 16 ; # : 35 ; . : 46 ; S : 83 ; @ : 64
  cmp byte [r10 - LEN], 35 ; compare le caractère au dessus (soit la longueur d'une ligne dans l'emplacement mémoire avant) avec 35, caractère du #
  je .print_map
  cmp byte [r10 - LEN], 83
  je .win
  mov byte [r10 - LEN], 64 ; si ce n'est pas un #, on met un arobase à la nouvelle position du joueur
  mov byte [r10], 46 ; et on met un point à la position du joueur
  lea r10, [r10 - LEN] ; on met à jour la position du joueur dans le registre
  jmp .print_map
.left:
  cmp byte [r10 - 1], 35 ; compare le caractère a gauche avec 35, caractère du #
  je .print_map
  cmp byte [r10 - 1], 83
  je .win
  mov byte [r10 - 1], 64 ; si ce n'est pas un #, on met un arobase à la nouvelle position du joueur
  mov byte [r10], 46 ; et on met un point à la position du joueur
  lea r10, [r10 - 1] ; on met à jour la position du joueur dans le registre
  jmp .print_map
.down:
  cmp byte [r10 + LEN], 35 ; compare le caractère au dessus (soit la longueur d'une ligne dans emplacements mémoire avant) avec 35, caractère du #
  je .print_map
  cmp byte [r10 + LEN], 83
  je .win
  mov byte [r10 + LEN], 64 ; si ce n'est pas un #, on met un arobase à la nouvelle position du joueur
  mov byte [r10], 46 ; et on met un point à la position du joueur
  lea r10, [r10 + LEN] ; on met à jour la position du joueur dans le registre
  jmp .print_map
.right:
  cmp byte [r10 + 1], 35 ; compare le caractère à gauche avec 35, caractère du #
  je .print_map
  cmp byte [r10 + 1], 83
  je .win
  mov byte [r10 + 1], 64 ; si ce n'est pas un #, on met un arobase à la nouvelle position du joueur
  mov byte [r10], 46 ; et on met un point à la position du joueur
  lea r10, [r10 + 1] ; on met à jour la position du joueur dans le registre
  jmp .print_map
.win:
  mov rax, 1
  mov rdi, 1
  mov rsi, win_message
  mov rdx, LEN_WIN_MESSAGE
  syscall
  jmp .end
.quit:
  mov rax, 1
  mov rdi, 1
  mov rsi, bye_message
  mov rdx, LEN_BYE_MESSAGE
  syscall
  jmp .end
.end:
  mov rax, 60
  xor rdi, rdi
  syscall
