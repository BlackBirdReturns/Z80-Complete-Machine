	ORG 0000h

    DI              
    LD SP, 0F000h   

    JP MAIN

	;BLOCK 0066h - $, 0
; --- NMI (V-Blank) ---
    ORG 0066h
    PUSH AF
    IN A, (99h)     ; Status Ack
    LD A, 1
    LD (VBLANK_READY), A 
    POP AF
    RETN 

; --- Vari疱eis na RAM (RC2014 costuma ter RAM em 8000h+) ---
RAM_START      EQU 08000h
VBLANK_READY   EQU RAM_START + 0

MAIN:
    XOR A
    LD (VBLANK_READY), A 

    CALL INIT_VDP
    
WAIT_VBLANK:
    LD A, (VBLANK_READY)
    OR A
    JR Z, WAIT_VBLANK
    
	CALL LOAD_TILE_LN
    CALL PRINT_LN1
	
	;CALL LOAD_TILE_LN
	CALL PRINT_LN3
	
	;CALL LOAD_TILE_LN
	CALL PRINT_LN4
	
	;CALL LOAD_TILE_LN
	CALL PRINT_LN5
	
	;CALL LOAD_TILE_LN
	CALL PRINT_LN6
	
	CALL PRINT_LN7
	
	CALL PRINT_LN8
	
	CALL PRINT_LN9
	
	CALL PRINT_LN10
	
	CALL PRINT_LN11
	
	CALL PRINT_LN12
	
	CALL PRINT_LN13
	
	
	
	

DONE:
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
    LD B, 8        ; 14 (letras / blocos) * 8 bytes
LOAD_TILES:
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
    LD A, 0F4h      ; Branco no Azul para todos os blocos
    OUT (98h), A
	;Implementar aqui um CALL VDP_DELAY
    DJNZ COLOR_LOOP
    RET

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;WRITE line;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
WRITE_ONE_LINE:

    ; 1. Envia o Tile atual
    LD A, 0
    OUT ($98), A
    CALL VDP_DELAY

    RET

	
;;; PRINT LINE POSITION		

; --- Rotina para escrever na tela ---
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
PRINT_LN1:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 00h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN1_X1:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 01h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN1_X2:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 02h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN1_X3:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 03h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN1_X4:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 04h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X5:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 05h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X6:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 06h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X7:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 07h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X8:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 08h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X9:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 09h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X10:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 0Ah
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X11:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 0Bh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X12:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 0Ch
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X13:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 0Dh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X14:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 0Eh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X15:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 0Fh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X16:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 10h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X17:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 11h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X18:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 12h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X19:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 13h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X20:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 14h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X21:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 15h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X22:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 16h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X23:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 17h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET
PRINT_LN1_X24:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 18h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
PRINT_LN1_X25:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 19h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
PRINT_LN1_X26:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 1Ah
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
PRINT_LN1_X27:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 1Bh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
PRINT_LN1_X28:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 1Ch
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
PRINT_LN1_X29:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 1Dh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
PRINT_LN1_X30:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 1Eh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
PRINT_LN1_X31:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas
	;CALL LOAD_TILE_LN	
	
    LD A, 1Fh
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A
	
	CALL WRITE_ONE_LINE
	RET	
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	
PRINT_LN2:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 20h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN3:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 40h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET

PRINT_LN4:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 60h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN5:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 80h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN6:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0A0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN7:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0C0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN8:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0E0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 78h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN9:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 00h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 79h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
	
PRINT_LN10:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 20h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 79h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET
	
PRINT_LN11:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 40h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 79h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET

PRINT_LN12:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 60h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 79h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET

PRINT_LN13:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 80h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 79h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET	

PRINT_LN14:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0A0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 79h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET

PRINT_LN15:
    ; Name Table est・em 3800h. Vamos escrever no in兤io dela.
	; Comecamos em X = 0 e Y = 0 e printaremos sequencialmente todas 24 linhas 
    LD A, 0C0h
    OUT (99h), A    ; Byte baixo de 3800h
    LD A, 79h       ; Byte alto (38h) + Bit de escrita (40h) = 78h
    OUT (99h), A

	CALL WRITE_ONE_LINE
	RET	

CLEAR_NAME:	
    ; --- Limpeza da VRAM (16KB) ---
	PUSH AF
	PUSH HL
	PUSH BC
    LD A, 00h
    OUT (99h), A
    LD A, 78h       ; Endere輟 0000h + Escrita
    OUT (99h), A
    LD BC, 800h    ; 2KB
    LD A, 20h       ; Preencher com Espa輟 (ASCII 32)
CLEAR_NAME_LOOP:
    OUT (98h), A
    DEC BC
    LD L, A
    LD A, B
    OR C
    LD A, L
    JR NZ, CLEAR_NAME_LOOP
	POP AF
	POP HL
	PUSH BC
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
        defb %00111000
        defb %01111100
        defb %01111110
        defb %11111111
        defb %11111111
        defb %01111110
        defb %00111100
        defb %00111000   

	
	
;	ORG 8000h
	
;RENDER_BUFFER: DS 64    ; Reserva 64 bytes (8 tiles * 8 bytes cada)
	
	
	
	
	
	
	