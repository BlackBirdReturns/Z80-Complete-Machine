	ORG 0000h

    DI              ; Desabilita interrupções
    LD SP, 0F000h   ; Inicializa a pilha

    ; --- Reset de estado do VDP ---
    IN A, (99h)     ; Garante que o flip-flop de escrita está zerado
    NOP
    IN A, (99h)

    ; --- 1. Inicialização de Registradores ---
    ; Reg 0: Modo Graphics 1
    LD A, 00h    ;manda dados primeiro
    OUT (99h), A
    LD A, 80h    ;seleciona registrador depois, nesse padrao
    OUT (99h), A

    ; Reg 1: Tela OFF e Modo 16KB
    LD A, 0C0h
    OUT (99h), A
    LD A, 81h
    OUT (99h), A
	
	
	
	;; aqui estava a rotina de limpeza de vram
	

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
    LD A, 20h
    OUT (99h), A
    LD A, 85h
    OUT (99h), A
	
	    ; Reg 6: dont care for text mode, 0x00 in datasheet for this con
    LD A, 00h
    OUT (99h), A
    LD A, 86h
    OUT (99h), A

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

    LD BC, 3FFFh    ; 16.384 bytes
    LD A, 20h       ; Valor para limpar (20h = espaco em ascii)
ClearVRAM:
    OUT (98h), A
    DEC BC
   LD L, A         ; Preserva A
    LD A, B
    OR C            ; Checa se BC é zero
    LD A, L         ; Restaura A
    JR NZ, ClearVRAM
	
	
	
	

    ; --- 5. Carregar Desenhos dos Tiles (0000h) ---
    LD A, 00h
    OUT (99h), A
	NOP
	NOP
    LD A, 40h       ; 0000h + 40h (Escrita)
    OUT (99h), A
		NOP
	NOP

    LD HL, TileData
    LD B, 64        ; 11 tiles * 8 bytes
LoadTiles:
    LD A, (HL)
    OUT (98h), A

	
    INC HL
    DJNZ LoadTiles
	
	
	

    ; --- 6. Escrever na Name Table 0x0800 (Tela) ---  (TMS Possui auto-incremento de names Table)
	
	
; --- Escrever "HELLO" começando em 0800h ---
    LD A, 00h
    OUT (99h), A    ; Byte baixo do endereço
    ; Um pequeno NOP aqui ajuda se o seu Z80 for muito rápido
    LD A, 48h
    OUT (99h), A    ; Byte alto + bit de escrita
    
    ; AGORA O SEGREDO: Não mande mais nada para a 99h!
    ; O VDP vai pular de 0800 para 0801, 0802... sozinho.
    
    LD A, 00h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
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
	
    LD A, 01h 
	OUT (98h), A ; Escreve 'E' em 0801h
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
	
    LD A, 02h 
	OUT (98h), A ; Escreve 'L' em 0802h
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
	
    LD A, 02h 
	OUT (98h), A ; Escreve 'L' em 0803h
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
	
    LD A, 03h 
	OUT (98h), A ; Escreve 'O' em 0804h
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
	
	LD A, 04h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
	
	    LD A, 05h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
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
	
	    LD A, 06h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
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
	
	    LD A, 07h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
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
	
	    LD A, 08h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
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
	
	LD A, 09h 
	OUT (98h), A ; Escreve 'H' em 0800h
    NOP                      ; O VDP precisa de aprox. 8 microssegundos 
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
	
	
	
	

    ; --- 7. Ligar a Tela ---
    LD A, 0F0h      ; Tela ON em modo texto, 16KB
    OUT (99h), A
    LD A, 81h
    OUT (99h), A

    ; Parada
    JR $

; --- Dados dos tiles ---
TileData:
 
; ============================================================
;  Tiles 8×8 para "HELLO WORLD" na ordem das palavras
;  H, E, L, L, O, SPACE, W, O, R, L, D
; ============================================================



; --- H ---
    db %10001000
    db %10001000
    db %10001000
    db %11111000
    db %10001000
    db %10001000
    db %10001000
    db %00000000

; --- E ---
    db %11111000
    db %10000000
    db %10000000
    db %11110000
    db %10000000
    db %10000000
    db %11111000
    db %00000000

; --- L ---
    db %10000000
    db %10000000
    db %10000000
    db %10000000
    db %10000000
    db %10000000
    db %11111000
    db %00000000


; --- O ---
    db %01110000
    db %10001000
    db %10001000
    db %10001000
    db %10001000
    db %10001000
    db %01110000
    db %00000000

; --- SPACE ---
    db %00000000
    db %00000000
    db %00000000
    db %00000000
    db %00000000
    db %00000000
    db %00000000
    db %00000000

; --- W ---
    db %10001000
    db %10001000
    db %10001000
    db %10101000
    db %10101000
    db %10101000
    db %01010000
    db %00000000

; --- O ---
    db %01110000
    db %10001000
    db %10001000
    db %10001000
    db %10001000
    db %10001000
    db %01110000
    db %00000000

; --- R ---
    db %11110000
    db %10001000
    db %10001000
    db %11110000
    db %10100000
    db %10010000
    db %10001000
    db %00000000

; --- L ---
    db %10000000
    db %10000000
    db %10000000
    db %10000000
    db %10000000
    db %10000000
    db %11111000
    db %00000000

; --- D ---
    db %11100000
    db %10010000
    db %10001000
    db %10001000
    db %10001000
    db %10010000
    db %11100000
    db %00000000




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
	

		
		