;==================================================================================
; Interpretador BASIC - Adaptado para Z80 SIO (Polling Mode)
; Baseado no código original de Grant Searle
; Configurações: ROM 0000-7FFF, RAM 8000-FFFF
; Portas: SIO_A_DATA = 04h, SIO_A_CTRL = 06h
;==================================================================================

SIO_A_CTRL      EQU     06h
SIO_A_DATA      EQU     04h

; Definições de RAM (Início em 8000h)
basicStarted    EQU     8000h
TEMPSTACK       EQU     0FFFEh   ; Topo do buffer de entrada do BASIC (RAM livre no reset)

CR              EQU     0Dh
LF              EQU     0Ah
CS              EQU     0Ch     ; Clear screen

; --- Portas de I/O (Altere conforme seu hardware) ---
APU_DATA    EQU 0x08
APU_CTRL    EQU 0x09

; --- Comandos de Ponto Flutuante (32-bit) ---
FADD    EQU $10     ; Adição
FSUB    EQU $11     ; Subtração
FMUL    EQU $12     ; Multiplicação
FDIV    EQU $13     ; Divisão
SQRT    EQU $01     ; Raiz Quadrada
SIN     EQU $02     ; Seno
COS     EQU $03     ; Cosseno
TAN     EQU $04     ; Tangente
ASIN    EQU $05     ; Arco Seno
ACOS    EQU $06     ; Arco Cosseno
ATAN    EQU $07     ; Arco Tangente
LOG     EQU $08     ; Logaritmo Natural (ln)
LN      EQU $08     ; Mesmo que LOG
LOG10   EQU $09     ; Logaritmo Base 10
EXP     EQU $0A     ; Exponencial (e^x)
PWR     EQU $0B     ; Potência (x^y)

; --- Comandos de Inteiros (16-bit / 32-bit) ---
SADD    EQU $6C     ; Adição Inteiro 16-bit
SSUB    EQU $6D     ; Subtração Inteiro 16-bit
SMUL    EQU $6E     ; Multiplicação Inteiro 16-bit
SDIV    EQU $6F     ; Divisão Inteiro 16-bit
DADD    EQU $2C     ; Adição Inteiro 32-bit (Double)
DSUB    EQU $2D     ; Subtração Inteiro 32-bit
DMUL    EQU $2E     ; Multiplicação Inteiro 32-bit
DDIV    EQU $2F     ; Divisão Inteiro 32-bit

; --- Comandos de Manipulação de Pilha e Conversão ---
FLTD    EQU $1C     ; Converte Inteiro 32-bit -> Float
FLTS    EQU $5C     ; Converte Inteiro 16-bit -> Float
FIXD    EQU $1E     ; Converte Float -> Inteiro 32-bit
FIXS    EQU $5E     ; Converte Float -> Inteiro 16-bit
CHNG    EQU $17     ; Troca o sinal (Negativo/Positivo)
PTOS    EQU $1F     ; Push topo da pilha (Duplicate)
POPS    EQU $16     ; Pop (Remove topo da pilha)
XCHG    EQU $19     ; Troca os dois primeiros da pilha (X <-> Y)



                ORG     0000h

;------------------------------------------------------------------------------
; Reset
RST00:          DI                      ; Desabilita interrupções (usaremos polling)
                JP      INIT            ; Inicializa hardware e pula para o BASIC


;------------------------------------------------------------------------------
; Rotinas de I/O para o Z80 SIO
;------------------------------------------------------------------------------

TXA:            PUSH    AF
TX_WAIT:        IN      A,(SIO_A_CTRL)  ; Lê RR0 (Register 0)
                BIT     2,A             ; Bit 2: Transmit Buffer Empty?
                JR      Z,TX_WAIT       ; Se 0, está ocupado, espera.
                POP     AF
                OUT     (SIO_A_DATA),A  ; Envia o caractere
                RET

RXA:            IN      A,(SIO_A_CTRL)  ; Lê RR0
                BIT     0,A             ; Bit 0: Receive Character Available?
                JR      Z,RXA           ; Se 0, nada recebido, espera.
                IN      A,(SIO_A_DATA)  ; Lê o caractere recebido
                RET

CKINCHAR:       IN      A,(SIO_A_CTRL)  ; Verifica se há algo no buffer
                BIT     0,A
                RET                     ; Retorna com flag Z setado se vazio

PRINT:          LD      A,(HL)          ; Pega caractere
                OR      A               ; É zero (terminador)?
                RET     Z
                CALL    TXA             ; Imprime
                INC     HL
                JR      PRINT

;------------------------------------------------------------------------------
; Inicialização do Sistema
;------------------------------------------------------------------------------

INIT:           LD      HL,TEMPSTACK
                LD      SP,HL           ; Stack temporária

                ; --- Inicialização do SIO Canal A (Sem Interrupções) ---
                
                ; 1. Reset do Canal A
                LD      A,00011000b     ; Channel Reset
                OUT     (SIO_A_CTRL),A

                ; 2. Write Register 4 (Clock, Stop bits, Parity)
                LD      A,04h           ; Aponta para WR4
                OUT     (SIO_A_CTRL),A
                LD      A,11000100b     ; Clock x64, 1 Stop Bit, No Parity (C4h)
                OUT     (SIO_A_CTRL),A

                ; 3. Write Register 3 (Rx Setup)
                LD      A,03h           ; Aponta para WR3
                OUT     (SIO_A_CTRL),A
                LD      A,11000001b     ; Rx 8 bits, Rx Enable (C1h)
                OUT     (SIO_A_CTRL),A

                ; 4. Write Register 5 (Tx Setup)
                LD      A,05h           ; Aponta para WR5
                OUT     (SIO_A_CTRL),A
                LD      A,01101000b     ; Tx 8 bits, Tx Enable (68h)
                OUT     (SIO_A_CTRL),A

                ; --- Mensagem de Boas-vindas ---
                LD      HL,SIGNON1
                CALL    PRINT
				
				CALL DOUBLE_ADD
				
				halt
				

;++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

DOUBLE_ADD:    ; Used for 32bit add operations.
				ld hl, valorx
				call PUSH_FLOAT
				
				;operation start
				ld a, DADD
				call EXEC_APU_CMD
				
				;error checking
				
				call STATUS_APU
				
				;get result
				ld hl, RESULTADO
				call POP_FLOAT
				
				;conversao de formato AMD para caracter legivel
				call CONVERTE_SIMPLES
				
				;print result
				ld hl, RESULCALCX
				CALL PRINT
				
				CALL PRINT_HEX_RESULT
				
				RET




;++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;++++++++++++++++++++++++++++++++++++++General routines for APU CALC+++++++++++++++++++++++++++++++++++++
;++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
				
CALCULATE_SQRT:      ld hl, valorx
				call PUSH_FLOAT
				
				;operation start
				ld a, SQRT
				call EXEC_APU_CMD
				
				;error checking
				
				call STATUS_APU
				
				;get result
				ld hl, RESULTADO
				call POP_FLOAT
				
				;conversao de formato AMD para caracter legivel
				call CONVERTE_SIMPLES
				
				;print result
				ld hl, RESULCALCX
				CALL PRINT
				
				CALL PRINT_HEX_RESULT
				
				RET




			
STATUS_APU:  
			in a, (APU_CTRL)
			CALL CONV_TO_ASCII
			CALL TXA
			ret
				
; ---------------------------------------------------------
; EXEC_APU_CMD: Executa um comando e espera terminar
; Entrada: Registrador A = Código do Comando (Ex: SIN)
; Saída: Registrador A = Status Byte da APU
; ---------------------------------------------------------
EXEC_APU_CMD:
    out (APU_CTRL), a       ; Envia o comando para a APU

WAIT_APU_BUSY:
    in a, (APU_CTRL)        ; Lê o Status Register
    rla                    ; O bit 7 (Busy) vai para o Carry
    jr c, WAIT_APU_BUSY     ; Se Carry=1 (Busy), continua esperando

    ; Ao sair, o registrador A contém o Status Byte:
    ; Bit 7: Busy (0)
    ; Bit 6: Sign (1 se resultado for negativo)
    ; Bit 5: Zero (1 se resultado for zero)
    ; Bit 4-1: Error Code (0000 = No Error)
    ; Bit 0: Carry
    ret

; ---------------------------------------------------------
; PUSH_FLOAT: Envia um Float (32-bit) para a APU
; Entrada: HL aponta para os 4 bytes na memória (LSB Primeiro)
; ---------------------------------------------------------
PUSH_FLOAT:
    LD HL, RESULTADO + 3 ; Vamos preencher a RAM de trás para frente
    LD B, 4
    LD C, 08h            ; Porta de dados

READ_LOOP:
    IN A, (C)            ; Lê o byte (O 1º que sai é o Expoente)
    

    
NOT_EXP:
    LD (HL), A           ; Salva na RAM
    DEC HL               ; Move o ponteiro para trás
    DJNZ READ_LOOP
    RET

; ---------------------------------------------------------
; POP_FLOAT: Lê um Float (32-bit) da APU
; Entrada: HL aponta para onde salvar na memória
; ---------------------------------------------------------
POP_FLOAT:
	in a, (APU_CTRL)
	xor a
	
	inc hl
	inc hl
	inc hl
	LD BC, 4*256 + 08h
	INDR
	
    ret

; -------------------------------------------------------------------
; CONVERTE_SIMPLES: Alinha o formato AMD para leitura humana básica
; Entrada: Memória em RESULTADO (4 bytes)
; Saída: RESULTADO alterado para exibir expoente e mantissa alinhados
; -------------------------------------------------------------------
CONVERTE_SIMPLES:
    ; Vamos focar no Byte 4 (Expoente), que está em RESULTADO + 3
    LD HL, RESULTADO + 3
    LD A, (HL)          ; Pega o byte de expoente "bruto" 
	RES 5, a                ; 2026-3-1 GAMBIARRA POIS BIT 5 DA MANTISSA SE MOSTRA TRUNCADO, RESOLVER DEPOIS
    
    ; O segredo da AM9511: O bit 7 é o sinal, bits 6-0 são o expoente.
    ; Para o Z80 ler fácil, vamos rotacionar.
    RLA                 ; Rotate Left Accumulator
                        ; O Bit 7 (Sinal) vai para o CARRY
                        ; O Bit 6 (MSB do exp) vai para a posição 7
    
    ; Agora A tem o valor do expoente deslocado. 
    ; Se quiser o valor real, a gente divide por 2 para alinhar:
    SRL A               ; Shift Right Logical
                        ; Agora o bit 7 vira 0 e o valor volta ao normal.

    LD (HL), A          ; Guarda de volta no lugar do expoente

    ; Opcional: Se quiser sinalizar se o número era negativo:
    ; Se o Carry estiver 1, o número original era negativo.
    RET

                
; ---------------------------------------------------------
; PRINT_HEX_RESULT: Lê 4 bytes da RAM e exibe no SIO
; ---------------------------------------------------------
PRINT_HEX_RESULT:
    LD HL, RESULTADO    ; Aponta para os 4 bytes na RAM (8000h)
    LD B, 4             ; Contador para 4 bytes
    
HEX_BYTE_LOOP:
    PUSH BC             ; Salva o contador do loop
    LD A, (HL)          ; Carrega o byte atual (ex: 80h)
    
    ; --- Converte Nibble Superior (ex: '8') ---
    PUSH AF             ; Salva o byte para o segundo nibble
    SRL A 
    SRL A
    SRL A
    SRL A                ; Move os 4 bits altos para baixo
    CALL CONV_TO_ASCII  ; Transforma em '0'-'9' ou 'A'-'F'
    CALL TXA            ; Envia para o SIO
    
    ; --- Converte Nibble Inferior (ex: '0') ---
    POP AF              ; Recupera o byte
    CALL CONV_TO_ASCII  ; Transforma em ASCII
    CALL TXA            ; Envia para o SIO
    
    ; --- Espaço entre bytes para legibilidade ---
    LD A, ' '
    CALL TXA
    
    INC HL              ; Aponta para o próximo byte do Float
    POP BC              ; Recupera o contador do loop
    DJNZ HEX_BYTE_LOOP  ; Repete até completar os 4 bytes
    RET

; ---------------------------------------------------------
; CONV_TO_ASCII: Transforma o valor de 4 bits em A em caractere
; ---------------------------------------------------------
CONV_TO_ASCII:
    AND 0Fh             ; Limpa os 4 bits superiores
    CP 10               ; É 10 ou maior? (A-F)
    JR C, IS_0_9
    ADD A, 07h          ; Ajuste para a tabela ASCII (A-F)
IS_0_9:
    ADD A, 30h          ; Ajuste para a tabela ASCII ('0' = 30h)
    RET

;------------------------------------------------------------------------------
; Strings
;------------------------------------------------------------------------------ 

valorx: db $00, $00, $80, $41   ; VALUE = (signal) * 2^(exponent)

SIGNON1:        DB      CS, "Z80 SBC com SIO - Adaptado", CR, LF, 0

RESULCALCX:     DB      CR, LF, "Result: ", 0
CALC_ERROR:     DB      CR, LF, "Calculation Error ", 0
MSG_CRLF:       DB      CR, LF, 0

	org 8100h

RESULTADO:      DS      4

               