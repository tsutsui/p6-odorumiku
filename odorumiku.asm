;
; おどるミク 演奏モニタ用 feat. PC-6001 プログラム
;

	ORG	08A00H

; BASIC ROM内ルーチン
OPENTAPE	EQU	1A61H
READTAPE	EQU	1A70H
CLOSETAPE	EQU	1AAAH

; テープにセーブするバイナリデータのヘッダマーク (値に特に意味はない)
TAPEMARK	EQU	0C9H

; VRAM 先頭アドレス
PAGE2VRAM	EQU	0E200H

; テープからバイナリをロードするルーチン EXEC文エントリ
LOADBIN:
	CALL	OPENTAPE
	LD	HL,DATATOP
	LD	BC,DATAEND-DATATOP

LOADBIN1:
	; マークデータが出てくるまで読み飛ばし
	CALL	READTAPE
	CP	TAPEMARK
	JR	NZ,LOADBIN1
LOADBIN2:
	; マークデータが以外が出てくるまで読み飛ばし
	CALL	READTAPE
	CP	TAPEMARK
	JR	Z,LOADBIN
LOADBIN3:
	; 指定したアドレス (HL) に指定した長さ (BC) 読み出し
	CALL	READTAPE
	LD	(HL),A
	INC	HL
	DEC	BC
	LD	A,B
	OR	C
	JR	NZ,LOADBIN3
	CALL	CLOSETAPE

	; PSG音源データを展開
	LD	DE,OBJSAD
	LD	HL,ZX0PSGDATA
	CALL	DecompressZX0

	; これで準備完了
	RET

; テープロード用データに切り出せるようにマークを書いておく
; 5バイトくらいでいいはずだが、見やすいように 16バイトにしておく。

	ORG 08AF0H

	DB TAPEMARK 		; 0
	DB TAPEMARK 		; 1
	DB TAPEMARK 		; 2
	DB TAPEMARK 		; 3
	DB TAPEMARK 		; 4
	DB TAPEMARK 		; 5
	DB TAPEMARK 		; 6
	DB TAPEMARK 		; 7
	DB TAPEMARK 		; 8
	DB TAPEMARK 		; 9
	DB TAPEMARK 		; A
	DB TAPEMARK 		; B
	DB TAPEMARK 		; C
	DB TAPEMARK 		; D
	DB TAPEMARK 		; E
	DB 0	 		; F

;
; 8B00 - 8Bxx 画像書き換えルーチン
;

	ORG 08B00H

DATATOP:
; ここからテープから読み出すバイナリデータ

MIKUWIDTH	EQU	160
MIKUHEIGHT	EQU	90
SCRSTRIDE	EQU	256/8
MIKUSIZE 	EQU	(MIKUWIDTH/8)*MIKUHEIGHT
MIKUVRAM 	EQU	0E200H+(((256-MIKUWIDTH)/8)/2)+(((192-MIKUHEIGHT)/2-2)*SCRSTRIDE)
MIKUSTRIDE 	EQU	SCRSTRIDE-(MIKUWIDTH/8)

PUTIMG:
	PUSH	AF
	PUSH	BC
	PUSH	DE
	PUSH	HL
PUTIMGNO:
	LD	A,0	; specified by BASIC caller via "POKE &H8F05,NI"
	AND	A,0FH
PUTIMG0:
	; ミクさん画像データアドレスをインデックスから算出
	ADD	A,A
	LD	HL,MIKUIMGAD
	ADD	A,L
	LD	L,A
	JR	NC,PUTIMG1
	INC	H
PUTIMG1:
	LD	A,(HL)
	LD	B,A
	INC	HL
	LD	A,(HL)
	LD	L,B
	LD	H,A

	; ZX0圧縮された画像データをバッファに展開
	LD	DE,IMGBUF
	CALL	DecompressZX0

	; 160x90 の展開VRAMデータをバッファから VRAM表示領域に1ラインずつ転送
	LD	HL,IMGBUF
	LD	BC,MIKUSIZE
	LD	DE,MIKUVRAM-MIKUSTRIDE
PUTIMG3:
	LD	A,E
	ADD	A,MIKUSTRIDE
	LD	E,A
	JR	NC,PUTIMG4
	INC	D
PUTIMG4:
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LDI
	LD	A,B
	OR	C
	JR	NZ,PUTIMG3

PUTIMGOUT:
	POP	HL
	POP	DE
	POP	BC
	POP	AF
	RET

; BASICからの画像番号書き込みアドレス確認用
IMGNOAD		EQU	PUTIMGNO+1

;
; dzx0 ルーチン
;  input:       HL=ZX0圧縮されたデータの先頭アドレス
;               DE=展開先の先頭アドレス

	include "dzx0_fast.asm"

;
; PSG音源ドライバ
;  START: EXEC &H8E00
;  STOP:  EXEC &H8E03

	ORG 08D00H

	include "psgdrv.asm"

;
; 表示画像データ (ZX0圧縮)
;
MIKUIMG01:
	include "odorumiku01_160x90.asm"
MIKUIMG02:
	include "odorumiku02_160x90.asm"
MIKUIMG03:
	include "odorumiku03_160x90.asm"
MIKUIMG04:
	include "odorumiku04_160x90.asm"
MIKUIMG05:
	include "odorumiku05_160x90.asm"
MIKUIMG06:
	include "odorumiku06_160x90.asm"
MIKUIMG07:
	include "odorumiku07_160x90.asm"
MIKUIMG08:
	include "odorumiku08_160x90.asm"
MIKUIMG09:
	include "odorumiku09_160x90.asm"
MIKUIMG10:
	include "odorumiku10_160x90.asm"
MIKUIMG11:
	include "odorumiku11_160x90.asm"
MIKUIMG12:
	include "odorumiku12_160x90.asm"
MIKUIMG13:
	include "odorumiku13_160x90.asm"
MIKUIMG14:
	include "odorumiku14_160x90.asm"
MIKUIMG15:
	include "odorumiku15_160x90.asm"
MIKUIMG16:
	include "odorumiku16_160x90.asm"
MIKUIMGAD:
	DW	MIKUIMG01
	DW	MIKUIMG02
	DW	MIKUIMG03
	DW	MIKUIMG04
	DW	MIKUIMG05
	DW	MIKUIMG06
	DW	MIKUIMG07
	DW	MIKUIMG08
	DW	MIKUIMG09
	DW	MIKUIMG10
	DW	MIKUIMG11
	DW	MIKUIMG12
	DW	MIKUIMG13
	DW	MIKUIMG14
	DW	MIKUIMG15
	DW	MIKUIMG16

;
; ZX0 圧縮 PSG音源データ
;  PSG音源データ展開後は画像データの ZX0 展開バッファとして使用する
;

IMGBUF:
ZX0PSGDATA:
	include "psgdata.asm"

DATAEND:
	ORG	IMGBUF+MIKUSIZE

; PSG演奏データ展開領域
OBJSAD:

	END
