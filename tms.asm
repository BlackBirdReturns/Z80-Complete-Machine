	ORG 0000h

    DI              
    LD SP, 0F000h   

    JP MAIN
	
;	BLOCK 0066h - $, 0

; --- NMI (V-Blank) ---
   ;ORG 0066h
    PUSH AF
    IN A, (99h)     ; Status Ack
    LD A, 1
    LD (VBLANK_READY), A 
	
	
    POP AF
    RETN 

	JP WRITE_ROWS

; --- Vari疱eis na RAM (RC2014 costuma ter RAM em 8000h+) ---
RAM_START      EQU 08000h
VBLANK_READY   EQU RAM_START + 0
FRAME_COUNTER  EQU RAM_START + 1  ; Comeca Frame Counter em 0

MAIN:
    XOR A
    LD (VBLANK_READY), A
	LD (FRAME_COUNTER), A  ; Garante que contador comece em 0

    CALL INIT_VDP
	CALL CLEAR_LOOP 
	

	
	JP WRITE_ROWS
	
WAIT_VBLANK:
    LD A, (VBLANK_READY)
    OR A
    JR Z, WAIT_VBLANK
 ;   IN A, (99h)     ; Status Ack
	
	XOR A
    LD (VBLANK_READY), A
	RET
	
WRITE_ROWS:

	; VDP INIT ALREADY EXECUTED HERE
	CALL LOAD_TILE_LN	
    CALL PRINT_LN1
	
    CALL PRINT_LN2
	
DONE:
	;talvez chamar a init aqui
    HALT
    JR DONE

; --- Inicializa鈬o do VDP (Padr縊 Langston/RC2014) ---
INIT_VDP:
    ; Reg 0: Graphics Mode 1 (Modo texto usa M1=1 no Reg 1)
    LD A, 00h
    OUT (99h), A
    LD A, 80h
    OUT (99h), A

    ; Reg 1: 16KB, Tela ON, M1=1 (Modo Texto 40 colunas)
    ; Nota: 0D0h = Tela ON, 090h = Tela OFF
    LD A, 0E0h 
    OUT (99h), A
    LD A, 81h
    OUT (99h), A

    ; Reg 2: Name Table em 3800h (Crucial para seu hardware!)
    LD A, 0Eh
    OUT (99h), A
    LD A, 82h
    OUT (99h), A

    ; Reg 3: Color Table em 2000h (Evita cores aleatias)
    LD A, 80h
    OUT (99h), A
    LD A, 83h
    OUT (99h), A

    ; Reg 4: Pattern Table em 0800h
    LD A, 02h
    OUT (99h), A
    LD A, 84h
    OUT (99h), A

    ; Reg 7: Texto Branco (F), Fundo Azul Escuro (4)
    LD A, 0F4h
    OUT (99h), A
    LD A, 87h
    OUT (99h), A
	

    ; --- Limpeza da VRAM (16KB) ---
    LD A, 00h
    OUT (99h), A
    LD A, 40h       ; Endere輟 0000h + Escrita
    OUT (99h), A
    LD BC, 4000h    ; 16KB
    LD A, 20h       ; Preencher com Espa輟 (ASCII 32)
	RET
	
CLEAR_LOOP:
    OUT (98h), A
    DEC BC
    LD L, A
    LD A, B
    OR C
    LD A, L
    JR NZ, CLEAR_LOOP
	RET


LOAD_TILE_LN:
    ; --- Carregar Tiles (Letras) em 1000h ---
    LD A, 00h
    OUT (99h), A
    LD A, 50h
    OUT (99h), A
    LD HL, TileData
    LD B, 64        ; 14 (letras / blocos) * 8 bytes
LOAD_TILES:
	CALL WAIT_VBLANK
    LD A, (HL)
    OUT (98h), A
    CALL VDP_DELAY  ; Delay para estabilidade
						
    INC HL

    DJNZ LOAD_TILES
    
	
SET_COLORS:
    ; 1. Aponta para 2000h na VRAM (Escrita)
    LD A, 00h
    OUT (99h), A
    LD A, 60h       ; 20h + 40h (Bit de escrita)
    OUT (99h), A

    ; 2. Envia 8 bytes de cor
    ; Cada byte define a cor para 8 tiles seguidos.
    ; Byte 1: Tiles 0-7, Byte 2: Tiles 8-15, etc.
    LD B, 8
COLOR_LOOP:
    LD A, 051h      ; Branco no Azul para todos os blocos
    OUT (98h), A
	;Implementar aqui um CALL VDP_DELAY
    DJNZ COLOR_LOOP
    RET


	
;;; PRINT LINE POSITION		

; --- Rotina para escrever HELLO na tela ---
PRINT_LN1:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 00h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	LD A, 0
	OUT ($98), A
    CALL VDP_DELAY
	RET
	
PRINT_LN2:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 20h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	LD A, 1
	OUT ($98), A
    CALL VDP_DELAY
	RET
	
PRINT_LN3:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 40h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	LD A, 2
	OUT ($98), A
    CALL VDP_DELAY
	RET

PRINT_LN4:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 60h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	LD A, 3
	OUT ($98), A
    CALL VDP_DELAY
	RET
	
PRINT_LN5:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 80h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	LD A, 4
	OUT ($98), A
    CALL VDP_DELAY
	RET
	
PRINT_LN6:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0A0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	LD A, 5
	OUT ($98), A
    CALL VDP_DELAY
	RET
	
PRINT_LN7:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0C0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	LD A, 6
	OUT ($98), A
    CALL VDP_DELAY
	RET
	
PRINT_LN8:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0E0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	LD A, 7
	OUT ($98), A
    CALL VDP_DELAY
	RET
		
	
	

; Delay simples para o VDP n縊 se perder
VDP_DELAY:
    PUSH BC
    LD B, 8
VDELAY_LOOP:
    DJNZ VDELAY_LOOP
    POP BC
    RET
	
	
; --- Dados do Tile (Padr縊 8x8) ---
TileData:

; Tile
	DB $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc ; 0
	DB $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc ; 0

	DB $ac,$b1,$75,$fc,$2c,$fc,$0c,$f1 ; 0
	DB $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc ; 0

	DB $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc ; 0
	DB $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc ; 0

	DB $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc ; 0
	DB $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc ; 0
	

		
;RENDER_BUFFER: EQU 08000h
	
	
	
	
	
	
	