; Caelis Chaos ZX v0.1.3

BARRACKS_LEVELS EQU 3
BARRACKS_ONE EQU 0x1D
ENEMY_BARRACKS_ONE EQU 0x9D
BARRACKS_TWO EQU 0x1E
ENEMY_BARRACKS_TWO EQU 0x9E
BARRACKS_THREE EQU 0x1F
ENEMY_BARRACKS_THREE EQU 0x9F
FORTRESS EQU 0x2B
ENEMY_FORTRESS EQU 0xAB
GRUNT EQU 0x2C
ENEMY_GRUNT EQU 0xAC
KNIGHT EQU 0x30
ENEMY_KNIGHT EQU 0xB0
LANE_WON EQU 0x3C
LANE_WON_ENEMY EQU 0xBC

ORG 16393

			; addr	name
DB 0		; 16393	VERSN
DW 0		; 16394	E_PPC
DW dfile	; 16396	D_FILE
DW dfile+1	; 16398	DF_CC
DW vars		; 16400	VARS
DW 0		; 16402 DEST
DW eline	; 16404 E_LINE
DW 0		; 16406	CH_ADD
DW 0		; 16408	X_PTR
DW eline+1	; 16410 STKBOT
DW eline+1	; 16412	STKEND
DB 0		; 16414 BERG
DW 16477	; 16415 MEM
DB 0		; 16417 N/A
DB 2		; 16418 DF_SZ
DW 0		; 16419	S_TOP	
DW 0xFFFF 	; 16421 LAST_K
DB 0xFF		; 16423
DB 55	 	; 16424 MARGIN
DW basic	; 16425 NXTLIN
DW 0		; 16427 OLDPPC
DB 0		; 16429 FLAGX
DW 0		; 16430 STRLEN
DW 0		; 16432 T_ADDR
DW 0		; 16434 SEED
DW 0xFFFF	; 16436 FRAMES
DB 0		; 16438 COORDS
DB 0		; 16439 
DB 0xBC		; 16440 PR_CC
DB 33		; 16441 S_POSN
DB 24		; 16442
DB 0x40		; 16443 CDFLAG
DEFS 32, 0		
DB 0x76		; 16444 PRBUFF
DEFS 30, 0	; 16477 MEMBOT
DW 0

basic: 
	DB 0, 1
	DW l1end - l1start
	
l1start:
	
	DB 0xEA ; Start of the code
	
game_loop:

	input_detection:
		LD A, 0xF7
		IN A, (0xFE)
		BIT 0, A
		LD HL, upper_lane+1
		JP Z, upgrade_barracks
		BIT 1, A
		LD HL, fortress_lane+1
		JP Z, upgrade_barracks
		BIT 2, A
		LD HL, lower_lane+1
		JP Z, upgrade_barracks

	spawn_timer_tick:
		LD A, (prog_vars+3)
		DEC A
		LD (prog_vars+3), A
		CP 0
		JP NZ, print_gold
		spawn_units:
			LD A, 5
			LD (prog_vars+3), A
			upper_lane_player:
				LD HL, upper_lane+1
				LD A, (HL)
				SUB BARRACKS_ONE
				CP 0
				CALL Z, spawn_grunt
				CP 1
				CALL Z, spawn_knight
				CP 2
				CALL Z, spawn_knight
				
			upper_lane_enemy:
				LD HL, upper_lane+28
				LD A, (HL)
				SUB ENEMY_BARRACKS_ONE
				CP 0
				CALL Z, spawn_enemy_grunt
				CP 1
				CALL Z, spawn_enemy_knight
				CP 2
				CALL Z, spawn_enemy_knight
				
			fortress_lane_player:
				LD HL, fortress_lane+1
				LD A, (HL)
				SUB BARRACKS_ONE
				CP 0
				CALL Z, spawn_grunt
				CP 1
				CALL Z, spawn_knight
				CP 2
				CALL Z, spawn_knight
				
			fortress_lane_enemy:
				LD HL, fortress_lane+28
				LD A, (HL)
				SUB ENEMY_BARRACKS_ONE
				CP BARRACKS_LEVELS
				CP 0
				CALL Z, spawn_enemy_grunt
				CP 1
				CALL Z, spawn_enemy_knight
				CP 2
				CALL Z, spawn_enemy_knight
				
			lower_lane_player:
				LD HL, lower_lane+1
				LD A, (HL)
				SUB BARRACKS_ONE
				CP 0
				CALL Z, spawn_grunt
				CP 1
				CALL Z, spawn_knight
				CP 2
				CALL Z, spawn_knight
				
			lower_lane_enemy:	
				LD HL, lower_lane+28
				LD A, (HL)
				SUB ENEMY_BARRACKS_ONE
				CP BARRACKS_LEVELS
				CP 0
				CALL Z, spawn_enemy_grunt
				CP 1
				CALL Z, spawn_enemy_knight
				CP 2
				CALL Z, spawn_enemy_knight

	print_gold:
		LD B, 0x1C
		LD A, (prog_vars+2)
		above_100:
			LD HL, dfile+1		
			CP 100 
			JR C, above_10
			SUB 100
			INC B
			CP 100
			JR NC, above_100
			
			
		above_10:
			LD (HL), B
			LD B, 0x1C
			INC HL
			above_10_loop:
				CP 10
				JR C, below_10
				SUB 10
				INC B
				CP 10
				JR NC, above_10_loop
			
		below_10:
			LD (HL), B
			INC HL
			ADD A, 0x1C
			LD (HL), A
		
		
		
	load_screen:
		LD HL, dfile
	
	update_loop:
		
		INC HL
		LD A, (vars)
		CP (HL)
		JP Z, wait_start
		
		LD A, (HL)
		grunt:
			CP GRUNT
			JR NZ, enemy_grunt
			INC HL
			LD A, (HL)
			DEC HL
			CP ENEMY_GRUNT
			JP Z, grunt_grunt_fight
			CP ENEMY_KNIGHT
			JP Z, grunt_knight_fight
			CP ENEMY_BARRACKS_ONE
			JP Z, destroy_enemy_building
			CP ENEMY_BARRACKS_TWO
			JP Z, destroy_enemy_building
			CP ENEMY_BARRACKS_THREE
			JP Z, destroy_enemy_building
			CP 0				; OR A uses 1 less byte
			JR NZ, update_loop
			LD (HL), 0
			INC HL
			LD (HL), GRUNT
			JR update_loop
		enemy_grunt:
			CP ENEMY_GRUNT
			JR NZ, knight
			DEC HL
			LD A, (HL)
			INC HL
			CP BARRACKS_ONE
			JP Z, destroy_player_building
			CP BARRACKS_TWO
			JP Z, destroy_player_building
			CP BARRACKS_THREE
			JP Z, destroy_player_building
			CP 0
			JR NZ, update_loop
			LD (HL), 0
			DEC HL
			LD (HL), ENEMY_GRUNT
			JR update_loop
		knight:
			CP KNIGHT
			JR NZ, enemy_knight
			INC HL
			LD A, (HL)
			DEC HL
			CP ENEMY_GRUNT
			JP Z, knight_grunt_fight
			CP ENEMY_KNIGHT
			JP Z, knight_knight_fight
			CP ENEMY_BARRACKS_ONE
			JP Z, destroy_enemy_building
			CP ENEMY_BARRACKS_TWO
			JP Z, destroy_enemy_building
			CP ENEMY_BARRACKS_THREE
			JP Z, destroy_enemy_building
			CP 0				; OR A uses 1 less byte
			JR NZ, update_loop
			LD (HL), 0
			INC HL
			LD (HL), KNIGHT
			JR update_loop
		enemy_knight:
			CP ENEMY_KNIGHT
			JR NZ, barracks
			DEC HL
			LD A, (HL)
			INC HL
			CP BARRACKS_ONE
			JR Z, destroy_player_building
			CP BARRACKS_TWO
			JR Z, destroy_player_building
			CP BARRACKS_THREE
			JR Z, destroy_player_building
			CP 0
			JP NZ, update_loop
			LD (HL), 0
			DEC HL
			LD (HL), ENEMY_KNIGHT
			JP update_loop
		barracks:
			CP BARRACKS_ONE
			JR NZ, enemy_barracks
			;LD (HL), ENEMY_BARRACKS_ONE
			JP update_loop
		enemy_barracks:
			CP ENEMY_BARRACKS_ONE
			JR NZ, fortress
			;LD (HL), BARRACKS_ONE
			JP update_loop
		fortress:
			CP FORTRESS
			JR NZ, enemy_fortress
			;LD (HL), ENEMY_FORTRESS
			JP update_loop
		enemy_fortress:
			CP ENEMY_FORTRESS
			JR NZ, no_building
			;LD (HL), FORTRESS
		no_building:
			JP update_loop
	
	spawn_grunt:
		INC HL
		LD (HL), GRUNT
		RET
		
	spawn_enemy_grunt:
		DEC HL
		LD (HL), ENEMY_GRUNT
		RET
		
	spawn_knight:
		INC HL
		LD (HL), KNIGHT
		RET
		
	spawn_enemy_knight:
		DEC HL
		LD (HL), ENEMY_KNIGHT
		RET	
		
	upgrade_barracks:
		LD A, (HL)
		CP BARRACKS_ONE
		JR Z, upgrade_barracks_one
		CP BARRACKS_TWO
		JR Z, upgrade_barracks_two
		JP spawn_timer_tick
		
	upgrade_barracks_one:
		LD A, (prog_vars+2)
		CP 15
		JP C, update_loop
		INC (HL)
		SUB 15
		LD (prog_vars+2), A
		JP spawn_timer_tick
		
	upgrade_barracks_two:
		LD A, (prog_vars+2)
		CP 40
		JP C, update_loop
		INC (HL)
		SUB 40
		LD (prog_vars+2), A
		JP spawn_timer_tick
			
	destroy_enemy_building:
		LD (HL), 0
		INC HL
		LD (HL), LANE_WON
		JP update_loop
		
	destroy_player_building:
		LD (HL), 0
		DEC HL
		LD (HL), LANE_WON_ENEMY
		JP update_loop
			
	grunt_grunt_fight:
		call random
		CP 128
		JR decide_winner
		
	grunt_knight_fight:
		call random
		CP 64
		JR decide_winner
		
	knight_grunt_fight:
		call random
		CP 192
		JR decide_winner
		
	knight_knight_fight:
		call random
		CP 128
		JR decide_winner
		
	decide_winner:
		JR Z, tie
		JR C, player_unit_wins
		JR NC, enemy_unit_wins
	
	tie:
		LD (HL), 0
		INC HL
		LD (HL), 0
		CALL increase_gold
		JP update_loop
	
	player_unit_wins:
		INC HL
		LD (HL), 0
		CALL increase_gold
		JP update_loop
		
	enemy_unit_wins:
		LD (HL), 0
		JP update_loop
	

; WAIT for 15 frames
wait_start:
	LD HL, prog_vars	
	LD B, 15

wait_loop:
	inner_wait_loop:	
		LD A, (16436)
		CP (HL)
		LD (prog_vars), A
		JR Z, inner_wait_loop
	DJNZ wait_loop
	JP game_loop
	
random:
	LD A, (prog_vars+1)
	SRL A
	JR NC, skip_xor
	XOR 0xB8
	
skip_xor:
	LD (prog_vars+1), A	
	ret
	
increase_gold:
	LD A, (prog_vars+2)
	INC A
	LD (prog_vars+2), A
	RET


prog_vars:	
	DB 0x0	; Frames copy	
	DB 0x15 ; Random byte
	DB 9 	; Gold
	DB 5 	; Spawn timer
	DB 0x76 ; End of the code
	

	
	
l1end:
	DB 0, 2
	DW dfile - l2start
	
l2start:
	DB 0xF9
	DB 0xD4
	DB 0xC5		; VAL
	DB 0x0B		; "
	DB 0x1D		; 1
	DB 0x22		; 6
	DB 0x21		; 5
	DB 0x1D		; 1
	DB 0x20		; 4
	DB 0x0B		; "
	DB 0x76		; Line terminator
	
	
dfile:
	DB 0x76			; DFILE start marker, don't overwrite
	DB 0x1C, 0x1C, 0x1C, 0x76	; Gold
	
	
	; Upper lane
	upper_lane:
		DB 0, BARRACKS_ONE
		DEFS 26, 0
		DB ENEMY_BARRACKS_ONE, 0x76
	
	; Fortress lane
	fortress_lane:
		DB FORTRESS, BARRACKS_ONE
		DEFS 26, 0
		DB ENEMY_BARRACKS_ONE, ENEMY_FORTRESS, 0x76
	
	; Lower lane
	lower_lane:
		DB 0, BARRACKS_ONE
		DEFS 26, 0
		DB ENEMY_BARRACKS_ONE, 0x76
	
	DEFS 20, 0x76

vars:
	DB 0x80
	
eline:



