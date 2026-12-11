	ORG 0000h

    DI              ; Desabilita interrupções
    LD SP, 0F000h   ; Inicializa a pilha

RAM_START      EQU 0x8000
FRAME_COUNTER  EQU RAM_START      ; Reserva 1 byte para o contador
VBLANK_READY   EQU RAM_START + 1  ; Reserva 1 byte para o flag
TEMP_STORAGE   EQU RAM_START + 2  ; Outras variáveis...
	
	JP MAIN

; NMI esta OK!
	ORG 0066h
	PUSH AF
	PUSH BC
	PUSH DE
	PUSH HL
	
	IN A, (0x99)  ; Status Ack (clean INT FLAG)
	
	LD A, 1
    LD (VBLANK_READY), A ; Seta o flag
    LD A, (FRAME_COUNTER)
    INC A
    LD (FRAME_COUNTER), A
	
	
	POP AF
	POP BC
	POP DE
	POP HL
	
	RETN ; Return from NMI

	
MAIN:

; Inicializa variáveis na RAM
    XOR A
    LD (VBLANK_READY), A  ; Seta em 0
    LD (FRAME_COUNTER), A ; Seta em 0

    ; 1. Configurar TMS9918 (Modo Texto, etc.)
    CALL INIT_VDP_MODE

    ; 2. Esperar o primeiro V-Blank via NMI
WAIT_VDP:
    LD A, (VBLANK_READY)
    OR A
    JR Z, WAIT_VDP      ; Loop até a NMI rodar
    
    XOR A
    LD (VBLANK_READY), A ; Consome o flag
	
	CALL PRINT_STRING
	
	


INIT_VDP_MODE:
    ; --- Reset de estado do VDP ---
    IN A, (99h)     ; Garante que o flip-flop de escrita está zerado
 ;   NOP
 ;   IN A, (99h)

; --- 1. Inicialização de Registradores ---
    ; Reg 0: Modo Graphics 1
    LD A, 00h    ;manda dados primeiro
    OUT (99h), A
    LD A, 80h    ;seleciona registrador depois, nesse padrao
    OUT (99h), A

    ; Reg 1: Tela OFF e Modo 16KB m1=1
    LD A, 0E0h
    OUT (99h), A
    LD A, 81h
    OUT (99h), A
	

    ; --- 3. Configuração de Tabelas (Pós-Limpeza) ---
    ; Reg 2: Name Table em 0800h
    LD A, 02h
    OUT (99h), A
    LD A, 82h
    OUT (99h), A

    ; Reg 3: Color Table em 2000h
   ; LD A, 80h
 ;   OUT (99h), A
   ; LD A, 83h
   ; OUT (99h), A

    ; Reg 4: Address of Pattern Table (Desenhos) em 0000h
    LD A, 00h
    OUT (99h), A
    LD A, 84h
    OUT (99h), A
	
	    ; Reg 5: dont care for text mode, 0x20 in datasheet for this config
 ;   LD A, 20h
 ;   OUT (99h), A
 ;   LD A, 85h
  ;  OUT (99h), A
	
	    ; Reg 6: dont care for text mode, 0x00 in datasheet for this con
  ;  LD A, 00h
  ;  OUT (99h), A
  ;  LD A, 86h
 ;   OUT (99h), A

    ; Reg 7: Cor de Fundo (Ex: F5h - White Text on Light Blue Background)
    LD A, 0F5h
    OUT (99h), A
    LD A, 87h
    OUT (99h), A

    ; --- 4. Definir Cores na Color Table (2000h) ---
   ; LD A, 00h
   ; OUT (99h), A
    ;LD A, 60h       ; 2000h + 40h (Escrita)
   ; OUT (99h), A

   ; LD B, 32        ; 32 grupos de 8 tiles
   ; LD A, 0F1h      ; Branco (F) sobre Preto (1)
;FillColors:
 ;   OUT (98h), A
  ;  DJNZ FillColors
  
  
; --- 2. Limpeza Total da VRAM (16KB) ---
; 
    LD A, 00h
    OUT (99h), A
    LD A, 40h       ; Endereço 0000h + Bit de escrita
    OUT (99h), A

    LD BC, 4000h    ; 16.384 bytes
    LD A, 00h       ; Valor para limpar (20h = espaco em ascii)
ClearVRAM:
    OUT (98h), A
	NOP
	
    DEC BC
   LD L, A         ; Preserva A
    LD A, B
    OR C            ; Checa se BC é zero
    LD A, L         ; Restaura A
    JR NZ, ClearVRAM
	
	

    ; --- 5.letra 0 Carregar Desenhos dos Tiles (0000h) ---
    LD A, 08h
    OUT (99h), A
    LD A, 40h       ; 0000h + 40h (Escrita)
    OUT (99h), A

    LD HL, TileData
    LD B, 72        ; 5 tiles * 8 bytes
LoadTiles:
    LD A, (HL)
    OUT (98h), A
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
		NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
		NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
		NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
		NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
    INC HL
    DJNZ LoadTiles
	
	
	RET  ;Return from INIT

    ; --- 7. Ligar a Tela ---
  ;  LD A, 0D0h      ; Tela ON em modo texto, 16KB
  ;  OUT (99h), A
   ; LD A, 81h
  ;  OUT (99h), A

	
	
; Print String Rountine
; ---  Escrever na Name Table 0x0800 (Tela) ---  (TMS Possui auto-incremento de names Table)
	
PRINT_STRING:	

; --- Escrever "HELLO" começando em 0800h ---
    LD A, 01h
    OUT (99h), A    ; Byte baixo do endereço
    ; Um pequeno NOP aqui ajuda se o seu Z80 for muito rápido
	NOP
	NOP
	NOP
	NOP
	
    LD A, 48h    ;write to vram
    OUT (99h), A    ; Byte alto + bit de escrita
    
    ; AGORA O SEGREDO: Não mande mais nada para a 99h!
    ; O VDP vai pular de 0800 para 0801, 0802... sozinho.

;	OUT (98h), A ; Escreve 'H' em 0800h
	
	;LD A, 01h
  ;  OUT (99h), A    ; Byte baixo do endereço
    ; Um pequeno NOP aqui ajuda se o seu Z80 for muito rápido
	
   ; LD A, 48h    ;write to vram
   ; OUT (99h), A    ; Byte alto + bit de escrita
	;devo comecar a ler a patter so a partir de 07h devido ao auto iccremento ocrrendo antes do OUT
    LD A, 01h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP

	
	LD A, 02h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	
	
	LD A, 03h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP  
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	
	LD A, 04h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP   
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP	
	
	LD A, 05h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP    
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
DONE:
    HALT                ; Para o processador
    JR DONE
	
	
	
	

; --- Dados dos tiles ---
TileData:

; --- Letra 'H' (Índice 0) ---
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %11111000  ; #####---
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %00000000  ; --------


        ; code=, hex=0x01, ascii="^A"
; --- Letra 'E' (Índice 1) ---
    defb %11111000  ; #####---
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %11110000  ; ####----
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %11111000  ; #####---
    defb %00000000  ; --------




		        ; code=2, hex=0x02, ascii="^A"
	defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %11111000  ; #####---
    defb %00000000  ; --------

        ; code=1, hex=0x00, ascii="^A"


	

		

		
		        ; code=8, hex=0x03, ascii="^H"
	defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %10000000  ; #-------
    defb %11111000  ; #####---
    defb %00000000  ; --------
		
		        ; code=5, hex=0x04, ascii="^E"
	defb %01110000  ; -###----
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %10001000  ; #---#---
    defb %01110000  ; -###----
    defb %00000000  ; --------
	
	; --- Letra 'E' (Índice 1) ---
  ;  defb %11111000  ; #####---
  ;  defb %10000000  ; #-------
 ;   defb %10000000  ; #-------
 ;   defb %11110000  ; ####----
 ;   defb %10000000  ; #-------
 ;   defb %10000000  ; #-------
 ;   defb %11111000  ; #####---
 ;   defb %00000000  ; --------
	
	; --- Letra 'E' (Índice 1) ---
 ;   defb %11111000  ; #####---
 ;   defb %11111000  ; #-------
 ;   defb %10001000  ; #-------
 ;   defb %11111000  ; ####----
 ;   defb %10001000  ; #-------
 ;   defb %10001000  ; #-------
 ;   defb %11111000  ; #####---
 ;   defb %00000000  ; --------