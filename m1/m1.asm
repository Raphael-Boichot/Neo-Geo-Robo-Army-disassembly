; Robo Army, sound program (032-m1.m1), Z80. Written by tools/gen_m1.py: do not edit, change m1/names.csv.
; "not referenced": code that nothing in the program reaches.
	org 0
; Reset [C] start of the program
Reset:
	di	; 0000
	jp Driver_Init	; 0001
	defb 000h,000h,000h,000h	; 0004
; Rst08_Wait [C] short wait after a chip address write
Rst08_Wait:
	jp loc_168F	; 0008
	defb 000h,000h,000h,000h,000h	; 000B
; Rst10_Wait [C] wait after a chip data write
Rst10_Wait:
	jp loc_1690	; 0010
	defb 000h,084h,07ch,000h,000h	; 0013
	jp Ym_WriteA	; 0018
	defb 0c9h,000h,000h,000h,000h	; 001B
	jp Ym_WriteB	; 0020
	defb 000h,000h,000h,000h,000h	; 0023
	jp SystemCommand	; 0028
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 002B
; Irq_Entry [C] YM2610 timer interrupt: runs the music
Irq_Entry:
	di	; 0038
	jp loc_1F1E	; 0039
	defb 000h,000h	; 003C
; DriverVersion [C] text: Ver 2.0a by MAKOTO.03/04/05 to SK
DriverVersion:
	defb 056h,065h,072h,020h,032h,02eh,030h,061h,020h,062h,079h,020h,04dh,041h,04bh,04fh	; 003E
	defb 054h,04fh,02eh,030h,033h,02fh,030h,034h,02fh,030h,035h,020h,074h,06fh,020h,053h	; 004E
	defb 04bh,000h,000h,000h,000h,000h,000h,000h	; 005E
; Nmi_Command [C] a byte from the 68000: $01, $03 and $10 act at once, $00 is ignored, the others go to the queue at $FE4C
Nmi_Command:
	push af	; 0066
	push bc	; 0067
	push de	; 0068
	push hl	; 0069
	in a,(000h)	; 006A
	ld b,a	; 006C
	cp 001h	; 006D
	jp z,loc_0BA2	; 006F
	cp 003h	; 0072
	jp z,loc_0BB1	; 0074
	cp 010h	; 0077
	jp z,loc_0BC0	; 0079
	or a	; 007C
	jp z,loc_009A	; 007D
	ld a,(0fef0h)	; 0080
	and 03fh	; 0083
	ld e,a	; 0085
	ld d,000h	; 0086
	ld hl,0fe48h	; 0088
	add hl,de	; 008B
	ld (hl),b	; 008C
	ld hl,0fef0h	; 008D
	inc (hl)	; 0090
	ld a,(0fed9h)	; 0091
	or 080h	; 0094
	out (00ch),a	; 0096
	out (000h),a	; 0098
loc_009A:
	pop hl	; 009A
	pop de	; 009B
	pop bc	; 009C
	pop af	; 009D
	retn	; 009E
	defb 000h,018h,0fdh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 00A0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 00B0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 00C0
; Driver_Init [C] clears the RAM, silences the chip, sets the timers
Driver_Init:
	ld sp,0fffch	; 00D0
	im 1	; 00D3
	xor a	; 00D5
	ld (0fed6h),a	; 00D6
	ld (0f800h),a	; 00D9
	ld hl,0f800h	; 00DC
	ld de,0f801h	; 00DF
	ld bc,007ffh	; 00E2
	ldir	; 00E5
	call Queue_Clear	; 00E7
	ld a,0ffh	; 00EA
	ld (0fe2ch),a	; 00EC
	ld (0fe30h),a	; 00EF
	ld (0fe31h),a	; 00F2
	ld a,003h	; 00F5
	ld (0fe25h),a	; 00F7
	call Fm_AllOff	; 00FA
	call loc_0A11	; 00FD
	call Ssg_AllOff	; 0100
	ld a,001h	; 0103
	out (0c0h),a	; 0105
	ld de,loc_2730	; 0107
	call Ym_WriteA	; 010A
	ld de,01001h	; 010D
	call Ym_WriteA	; 0110
	ld de,01c00h	; 0113
	call Ym_WriteA	; 0116
	xor a	; 0119
	ld (0fed5h),a	; 011A
	ld (0fc33h),a	; 011D
	ld (0fe2fh),a	; 0120
	ld (0fe29h),a	; 0123
	ld (0fe28h),a	; 0126
	ld a,003h	; 0129
	call loc_297D	; 012B
	ld a,00ah	; 012E
	ld (0fe1eh),a	; 0130
	call Bank_SetDefault	; 0133
	call loc_1665	; 0136
	out (008h),a	; 0139
; Main_Loop [C] takes the next byte of the queue
Main_Loop:
	ei	; 013B
	ld a,(0fef0h)	; 013C
	ld b,a	; 013F
	ld a,(0feefh)	; 0140
	cp b	; 0143
	jr z,Main_Loop	; 0144
	ld hl,0feefh	; 0146
	inc (hl)	; 0149
	and 03fh	; 014A
	ld e,a	; 014C
	ld d,000h	; 014D
	ld hl,0fe48h	; 014F
	add hl,de	; 0152
	ld a,(hl)	; 0153
	ld (hl),000h	; 0154
	or a	; 0156
	call nz,loc_016D	; 0157
	ei	; 015A
	ld a,(0fed5h)	; 015B
	or a	; 015E
	jr z,Main_Loop	; 015F
	ld a,r	; 0161
	ld (0fed9h),a	; 0163
	or 080h	; 0166
	out (00ch),a	; 0168
	jp Main_Loop	; 016A
loc_016D:
	ld (0fe39h),a	; 016D
	jr Command_Dispatch	; 0170
	ei	; 0172 not referenced
	ret	; 0173 not referenced
; Bank_SetDefault [C] the four ROM windows in their first position
Bank_SetDefault:
	ld a,01eh	; 0174
	in a,(008h)	; 0176
	ld a,00eh	; 0178
	in a,(009h)	; 017A
	ld a,006h	; 017C
	in a,(00ah)	; 017E
	ld a,002h	; 0180
	in a,(00bh)	; 0182
	ret	; 0184
; Command_Dispatch [C] reads the kind of the code in CommandKinds
Command_Dispatch:
	ld e,a	; 0185
	ld d,000h	; 0186
	ld hl,CommandKinds	; 0188
	add hl,de	; 018B
	ld a,(hl)	; 018C
	ld (0fe3bh),a	; 018D
	ld a,(0fe3bh)	; 0190
	or a	; 0193
	ret z	; 0194
	cp 001h	; 0195
	jp z,SystemCommand	; 0197
	cp 002h	; 019A
	jp z,loc_01B6	; 019C
	cp 003h	; 019F
	jp z,PlayEffectSingle	; 01A1
	cp 004h	; 01A4
	jp z,PlayVoiceB	; 01A6
	cp 005h	; 01A9
	jp z,PlaySsgEffect	; 01AB
	xor a	; 01AE
	ld (0fe3bh),a	; 01AF
	ld (0fe39h),a	; 01B2
	ret	; 01B5
loc_01B6:
	xor a	; 01B6
	ld (0fe23h),a	; 01B7
	jp PlayMusic	; 01BA
; Queue_Clear [C] empties the command queue
Queue_Clear:
	push hl	; 01BD
	ld hl,0fef0h	; 01BE
	ld (hl),000h	; 01C1
	ld hl,0feefh	; 01C3
	ld (hl),000h	; 01C6
	ld hl,0fe48h	; 01C8
	ld b,080h	; 01CB
loc_01CD:
	ld (hl),000h	; 01CD
	inc hl	; 01CF
	djnz loc_01CD	; 01D0
	ld hl,0fe46h	; 01D2
	ld (hl),000h	; 01D5
	ld hl,0fe47h	; 01D7
	ld (hl),000h	; 01DA
	pop hl	; 01DC
	ret	; 01DD
; Queue_WaitByte [C] waits for the second byte of a two-byte code
Queue_WaitByte:
	ld a,(0fef0h)	; 01DE
	ld b,a	; 01E1
	ld a,(0feefh)	; 01E2
	cp b	; 01E5
	jr z,Queue_WaitByte	; 01E6
	ld hl,0feefh	; 01E8
	inc (hl)	; 01EB
	and 03fh	; 01EC
	ld d,000h	; 01EE
	ld e,a	; 01F0
	ld hl,0fe48h	; 01F1
	add hl,de	; 01F4
	ld a,(hl)	; 01F5
	ld (hl),000h	; 01F6
	ld (0fe39h),a	; 01F8
	ret	; 01FB
; PlayEffectSingle [C] ADPCM-A effect
PlayEffectSingle:
	di	; 01FC
	ld a,(0fe39h)	; 01FD
	ld (0fe3ah),a	; 0200
	call loc_035D	; 0203
; PlayEffectBank18 [C] A = number in EffectBank18
PlayEffectBank18:
	ld e,a	; 0206
	ex af,af'	; 0207
	ld a,e	; 0208
	ex af,af'	; 0209
	push bc	; 020A
	ld a,(OverrideCode)	; 020B
	ld b,a	; 020E
	ld a,(0fe3ah)	; 020F
	cp b	; 0212
	pop bc	; 0213
	jr z,loc_021B	; 0214
	ld a,(0fe31h)	; 0216
	or a	; 0219
	ret nz	; 021A
loc_021B:
	ld a,e	; 021B
	cp 0f0h	; 021C
	jp nc,loc_03E2	; 021E
	call EffectBank18_Get	; 0221
	call EffectChannel_Find	; 0224
	ret c	; 0227
	sub 008h	; 0228
	ld c,a	; 022A
	ld b,008h	; 022B
	add a,b	; 022D
	ld d,a	; 022E
	ld e,(ix+10)	; 022F
	call Ym_WriteB	; 0232
	ld a,c	; 0235
loc_0236:
	ld hl,ChannelBits	; 0236
	ld e,a	; 0239
	ld d,000h	; 023A
	add hl,de	; 023C
	ld e,(hl)	; 023D
	ld b,e	; 023E
	ex af,af'	; 023F
	ld a,080h	; 0240
	or e	; 0242
	ld d,000h	; 0243
	ld e,a	; 0245
	call Ym_WriteB	; 0246
	ex af,af'	; 0249
	ld d,01ch	; 024A
	ld e,b	; 024C
	call Ym_WriteA	; 024D
	ld de,01c00h	; 0250
	call Ym_WriteA	; 0253
	ld c,a	; 0256
	call loc_034D	; 0257
	ld a,(ix+5)	; 025A
	ld (hl),a	; 025D
	or a	; 025E
	jr z,loc_0289	; 025F
	ld a,c	; 0261
	push bc	; 0262
	inc hl	; 0263
	ld e,(ix+6)	; 0264
	ld (hl),e	; 0267
	inc hl	; 0268
	ld e,(ix+7)	; 0269
	ld (hl),e	; 026C
	inc hl	; 026D
	ld c,(ix+8)	; 026E
	ld (hl),c	; 0271
	inc hl	; 0272
	ld b,(ix+9)	; 0273
	ld (hl),b	; 0276
	inc hl	; 0277
	ld e,(ix+3)	; 0278
	ld (hl),e	; 027B
	inc hl	; 027C
	ld e,(ix+4)	; 027D
	ld (hl),e	; 0280
	ld l,(ix+1)	; 0281
	ld h,(ix+2)	; 0284
	jr loc_0297	; 0287
loc_0289:
	ld a,c	; 0289
	push bc	; 028A
	ld l,(ix+1)	; 028B
	ld h,(ix+2)	; 028E
	ld c,(ix+3)	; 0291
	ld b,(ix+4)	; 0294
loc_0297:
	call AdpcmA_SetAddresses	; 0297
	ld a,(0fe28h)	; 029A
	or a	; 029D
	jr nz,loc_02A6	; 029E
	ld de,0013fh	; 02A0
	call Ym_WriteB	; 02A3
loc_02A6:
	pop bc	; 02A6
	ld d,000h	; 02A7
	ld e,b	; 02A9
	call Ym_WriteB	; 02AA
	ret	; 02AD
; AdpcmA_SetAddresses [C] start and end registers of one channel
AdpcmA_SetAddresses:
	ld e,010h	; 02AE
	add a,e	; 02B0
	ld d,a	; 02B1
	ld e,l	; 02B2
	call Ym_WriteB	; 02B3
	add a,008h	; 02B6
	ld d,a	; 02B8
	ld e,h	; 02B9
	call Ym_WriteB	; 02BA
	add a,008h	; 02BD
	ld d,a	; 02BF
	ld e,c	; 02C0
	call Ym_WriteB	; 02C1
	add a,008h	; 02C4
	ld d,a	; 02C6
	ld e,b	; 02C7
	call Ym_WriteB	; 02C8
	ret	; 02CB
	defb 0f3h,0d6h,008h,047h	; 02CC
loc_02D0:
	di	; 02D0
	ld a,b	; 02D1
	ld hl,ChannelBits	; 02D2
	ld e,b	; 02D5
	ld d,000h	; 02D6
	add hl,de	; 02D8
	ld c,(hl)	; 02D9
	ld d,01ch	; 02DA
	ld e,c	; 02DC
	call Ym_WriteA	; 02DD
	ld de,01c00h	; 02E0
	call Ym_WriteA	; 02E3
	push bc	; 02E6
	call loc_034D	; 02E7
	xor a	; 02EA
	or (hl)	; 02EB
	jr z,loc_0321	; 02EC
	ld a,0ffh	; 02EE
	cp (hl)	; 02F0
	jr z,loc_02F6	; 02F1
	dec (hl)	; 02F3
	jr z,loc_030B	; 02F4
loc_02F6:
	ld a,b	; 02F6
	inc hl	; 02F7
	ld e,(hl)	; 02F8
	inc hl	; 02F9
	ld d,(hl)	; 02FA
	inc hl	; 02FB
	ld c,(hl)	; 02FC
	inc hl	; 02FD
	ld b,(hl)	; 02FE
loc_02FF:
	ex de,hl	; 02FF
	call AdpcmA_SetAddresses	; 0300
	pop bc	; 0303
	ld d,000h	; 0304
	ld e,c	; 0306
	call Ym_WriteB	; 0307
	ret	; 030A
loc_030B:
	ld a,b	; 030B
	inc hl	; 030C
	inc hl	; 030D
	inc hl	; 030E
	ld e,(hl)	; 030F
	inc hl	; 0310
	ld d,(hl)	; 0311
	inc hl	; 0312
	ld c,(hl)	; 0313
	inc hl	; 0314
	ld b,(hl)	; 0315
	inc de	; 0316
	ld l,e	; 0317
	ld h,d	; 0318
	or a	; 0319
	sbc hl,bc	; 031A
	jr z,loc_02FF	; 031C
	jp m,loc_02FF	; 031E
loc_0321:
	pop bc	; 0321
	call loc_0326	; 0322
	ret	; 0325
loc_0326:
	ld a,b	; 0326
	call EffectSlot_Get	; 0327
	ret c	; 032A
	ld (ix+0),000h	; 032B
	ld (ix+2),000h	; 032F
	ret	; 0333
; EffectSlot_Get [C] IX = state of effect channel A
EffectSlot_Get:
	push de	; 0334
	sub 003h	; 0335
	jr c,loc_034B	; 0337
	ld l,a	; 0339
	ld h,000h	; 033A
	ld e,a	; 033C
	ld d,000h	; 033D
	add hl,hl	; 033F
	add hl,hl	; 0340
	add hl,hl	; 0341
	add hl,de	; 0342
	ld de,0fbech	; 0343
	add hl,de	; 0346
	push hl	; 0347
	pop ix	; 0348
	or a	; 034A
loc_034B:
	pop de	; 034B
	ret	; 034C
loc_034D:
	push bc	; 034D
	ld b,a	; 034E
	add a,a	; 034F
	add a,a	; 0350
	add a,b	; 0351
	add a,b	; 0352
	add a,b	; 0353
	ld e,a	; 0354
	ld d,000h	; 0355
	ld hl,0fc07h	; 0357
	add hl,de	; 035A
	pop bc	; 035B
	ret	; 035C
loc_035D:
	sub 0c0h	; 035D
	ld e,a	; 035F
	ld d,000h	; 0360
	ld hl,EffectNumbers	; 0362
	add hl,de	; 0365
	ld a,(hl)	; 0366
	ret	; 0367
; EffectBank18_Get [C] E = number: IX = record of EffectBank18
EffectBank18_Get:
	push de	; 0368
	ld l,e	; 0369
	ld h,000h	; 036A
	ld d,000h	; 036C
	add hl,hl	; 036E
	add hl,hl	; 036F
	add hl,hl	; 0370
	add hl,de	; 0371
	add hl,de	; 0372
	add hl,de	; 0373
	ld de,EffectBank18	; 0374
	add hl,de	; 0377
	push hl	; 0378
	pop ix	; 0379
	pop de	; 037B
	ret	; 037C
; EffectChannel_Find [C] free channel among 4 to 6, else one with a lower priority; carry = none
EffectChannel_Find:
	push iy	; 037D
	ld iy,0fbech	; 037F
	ld de,00009h	; 0383
	ld bc,0030bh	; 0386
loc_0389:
	ld a,(iy+0)	; 0389
	or a	; 038C
	jr nz,loc_0395	; 038D
	ld a,(iy+7)	; 038F
	or a	; 0392
	jr z,loc_03C6	; 0393
loc_0395:
	add iy,de	; 0395
	inc c	; 0397
	djnz loc_0389	; 0398
	ld iy,0fbech	; 039A
	ld bc,0030bh	; 039E
loc_03A1:
	ld a,(iy+0)	; 03A1
	or a	; 03A4
	jr z,loc_03AF	; 03A5
	ld a,(iy+2)	; 03A7
	cp (ix+0)	; 03AA
	jr c,loc_03BD	; 03AD
loc_03AF:
	ld a,(iy+7)	; 03AF
	or a	; 03B2
	jr z,loc_03C6	; 03B3
	ld a,(iy+8)	; 03B5
	cp (ix+0)	; 03B8
	jr nc,loc_03C6	; 03BB
loc_03BD:
	add iy,de	; 03BD
	inc c	; 03BF
	djnz loc_03A1	; 03C0
	pop iy	; 03C2
	scf	; 03C4
	ret	; 03C5
loc_03C6:
	ld (iy+7),000h	; 03C6
	ld (iy+8),000h	; 03CA
	ld (iy+0),0ffh	; 03CE
	ld a,(ix+0)	; 03D2
	ld (iy+2),a	; 03D5
	ex af,af'	; 03D8
	ld (iy+1),a	; 03D9
	ex af,af'	; 03DC
	ld a,c	; 03DD
	pop iy	; 03DE
	or a	; 03E0
	ret	; 03E1
loc_03E2:
	sub 0f0h	; 03E2
	ld e,a	; 03E4
	ld d,000h	; 03E5
	ld hl,EffectSequenceTable	; 03E7
	add hl,de	; 03EA
	add hl,de	; 03EB
	ld e,(hl)	; 03EC
	inc hl	; 03ED
	ld h,(hl)	; 03EE
	ld l,e	; 03EF
	push hl	; 03F0
	pop ix	; 03F1
	ld a,(0fe31h)	; 03F3
	or a	; 03F6
	ret nz	; 03F7
	call loc_0462	; 03F8
	ret c	; 03FB
	cp 00bh	; 03FC
	jr z,loc_0408	; 03FE
	cp 00ch	; 0400
	jr z,loc_041A	; 0402
	cp 00dh	; 0404
	jr z,loc_042C	; 0406
loc_0408:
	ld iy,0fde8h	; 0408
	ld hl,0f947h	; 040C
	ld (hl),000h	; 040F
	ld hl,0fa77h	; 0411
	ld (hl),000h	; 0414
	ld a,00bh	; 0416
	jr loc_043C	; 0418
loc_041A:
	ld iy,0fdf8h	; 041A
	ld hl,0f937h	; 041E
	ld (hl),000h	; 0421
	ld hl,0fa67h	; 0423
	ld (hl),000h	; 0426
	ld a,00ch	; 0428
	jr loc_043C	; 042A
loc_042C:
	ld iy,0fe08h	; 042C
	ld hl,0f917h	; 0430
	ld (hl),000h	; 0433
	ld hl,0fa47h	; 0435
	ld (hl),000h	; 0438
	ld a,00dh	; 043A
loc_043C:
	ld b,007h	; 043C
	call loc_2959	; 043E
	ld (iy+0),000h	; 0441
	ld a,(ix+3)	; 0445
	or 0c0h	; 0448
	ld (iy+1),a	; 044A
	ld l,(ix+1)	; 044D
	ld h,(ix+2)	; 0450
	ld (iy+9),l	; 0453
	ld (iy+10),h	; 0456
	ld (iy+11),l	; 0459
	ld (iy+12),h	; 045C
	ret	; 045F
	pop af	; 0460 not referenced
	ret	; 0461 not referenced
loc_0462:
	push iy	; 0462
	ld iy,0fbech	; 0464
	ld de,00009h	; 0468
	ld bc,0030bh	; 046B
loc_046E:
	ld a,(iy+0)	; 046E
	or a	; 0471
	jr nz,loc_047A	; 0472
	ld a,(iy+7)	; 0474
	or a	; 0477
	jr z,loc_04AB	; 0478
loc_047A:
	add iy,de	; 047A
	inc c	; 047C
	djnz loc_046E	; 047D
	ld iy,0fbech	; 047F
	ld bc,0030bh	; 0483
loc_0486:
	ld a,(iy+0)	; 0486
	or a	; 0489
	jr z,loc_0494	; 048A
	ld a,(iy+2)	; 048C
	cp (ix+0)	; 048F
	jr c,loc_04A2	; 0492
loc_0494:
	ld a,(iy+7)	; 0494
	or a	; 0497
	jr z,loc_04AB	; 0498
	ld a,(iy+8)	; 049A
	cp (ix+0)	; 049D
	jr nc,loc_04AB	; 04A0
loc_04A2:
	add iy,de	; 04A2
	inc c	; 04A4
	djnz loc_0486	; 04A5
	pop iy	; 04A7
	scf	; 04A9
	ret	; 04AA
loc_04AB:
	ld (iy+7),0ffh	; 04AB
	ld a,(ix+0)	; 04AF
	ld (iy+8),a	; 04B2
	ld (iy+0),000h	; 04B5
	push af	; 04B9
	ld a,(0fe39h)	; 04BA
	ld (iy+1),a	; 04BD
	pop af	; 04C0
	ld (iy+2),000h	; 04C1
	ld a,c	; 04C5
	pop iy	; 04C6
	or a	; 04C8
	ret	; 04C9
; PlayVoiceB [C] ADPCM-B sample
PlayVoiceB:
	di	; 04CA
	ld a,(0fe39h)	; 04CB
	ld (0fe3ah),a	; 04CE
	call loc_07AF	; 04D1
loc_04D4:
	cp 0f0h	; 04D4
	jp nc,loc_0824	; 04D6
	call VoiceBank19_Get	; 04D9
	ld iy,0fcd0h	; 04DC
	ld e,a	; 04E0
	push bc	; 04E1
	xor a	; 04E2
	ld (0fe40h),a	; 04E3
	ld a,(OverrideCode)	; 04E6
	ld b,a	; 04E9
	ld a,(0fe3ah)	; 04EA
	cp b	; 04ED
	pop bc	; 04EE
	jr z,loc_04F8	; 04EF
	ld a,(0fe31h)	; 04F1
	or a	; 04F4
	ret nz	; 04F5
	jr loc_04FD	; 04F6
loc_04F8:
	ld a,003h	; 04F8
	ld (0fe40h),a	; 04FA
loc_04FD:
	ld a,(iy+0)	; 04FD
	or a	; 0500
	jr z,loc_050A	; 0501
	ld a,(iy+2)	; 0503
	cp (ix+0)	; 0506
	ret c	; 0509
loc_050A:
	ld a,(0fc35h)	; 050A
	or a	; 050D
	jr z,loc_0517	; 050E
	ld a,(0fc36h)	; 0510
	cp (ix+0)	; 0513
	ret c	; 0516
loc_0517:
	xor a	; 0517
	ld (0fc35h),a	; 0518
	ld a,e	; 051B
	ld (iy+1),a	; 051C
	ld a,0ffh	; 051F
	ld (0fe2fh),a	; 0521
	xor a	; 0524
	ld (0fc3eh),a	; 0525
	ld (iy+0),0ffh	; 0528
	ld a,(ix+0)	; 052C
	ld (iy+2),a	; 052F
	ld iy,0fc80h	; 0532
	ld d,011h	; 0536
	ld a,(ix+14)	; 0538
	and 030h	; 053B
	rlca	; 053D
	rlca	; 053E
	ld e,a	; 053F
	ld (iy+1),e	; 0540
	call Ym_WriteA	; 0543
	ld d,01bh	; 0546
	ld e,(ix+12)	; 0548
	ld (iy+11),e	; 054B
	call Ym_WriteA	; 054E
	ld b,e	; 0551
	call loc_07C5	; 0552
	call loc_1CE3	; 0555
	call loc_1E76	; 0558
	ld l,(ix+10)	; 055B
	ld h,(ix+11)	; 055E
	push af	; 0561
	xor a	; 0562
	out (0c0h),a	; 0563
	ld de,01001h	; 0565
	call Ym_WriteA	; 0568
	ld a,001h	; 056B
	out (0c0h),a	; 056D
	pop af	; 056F
	ld de,01c80h	; 0570
	call Ym_WriteA	; 0573
	ld de,01c00h	; 0576
	ld (iy+12),e	; 0579
	call Ym_WriteA	; 057C
	ld de,01000h	; 057F
	ld (iy+0),e	; 0582
	call Ym_WriteA	; 0585
	ld d,019h	; 0588
	ld e,l	; 058A
	ld (iy+9),e	; 058B
	call Ym_WriteA	; 058E
	ld d,01ah	; 0591
	ld e,h	; 0593
	ld (iy+10),e	; 0594
	call Ym_WriteA	; 0597
	ld (0fa8ah),hl	; 059A
	ld d,012h	; 059D
	ld l,(ix+1)	; 059F
	ld (iy+2),l	; 05A2
	ld e,l	; 05A5
	call Ym_WriteA	; 05A6
	ld d,013h	; 05A9
	ld h,(ix+2)	; 05AB
	ld (iy+3),h	; 05AE
	ld e,h	; 05B1
	call Ym_WriteA	; 05B2
	ld d,014h	; 05B5
	ld c,(ix+3)	; 05B7
	ld (iy+4),c	; 05BA
	ld e,c	; 05BD
	call Ym_WriteA	; 05BE
	ld d,015h	; 05C1
	ld b,(ix+4)	; 05C3
	ld (iy+5),b	; 05C6
	ld e,b	; 05C9
	call Ym_WriteA	; 05CA
	ld (0fc43h),bc	; 05CD
	ld a,(ix+5)	; 05D1
	or a	; 05D4
	jr z,loc_05F1	; 05D5
	ld (0fc3eh),a	; 05D7
	ld e,(ix+6)	; 05DA
	ld d,(ix+7)	; 05DD
	ld (0fc3fh),de	; 05E0
	ld c,(ix+8)	; 05E4
	ld b,(ix+9)	; 05E7
	ld (0fc41h),bc	; 05EA
	call loc_076F	; 05EE
loc_05F1:
	ld de,01080h	; 05F1
	ld (iy+0),e	; 05F4
	call Ym_WriteA	; 05F7
	ret	; 05FA
loc_05FB:
	ld de,01100h	; 05FB
	call Ym_WriteA	; 05FE
	ld de,01400h	; 0601
	call Ym_WriteA	; 0604
	ld de,01500h	; 0607
	call Ym_WriteA	; 060A
	push af	; 060D
	xor a	; 060E
	out (0c0h),a	; 060F
	ld de,01001h	; 0611
	call Ym_WriteA	; 0614
	ld a,001h	; 0617
	out (0c0h),a	; 0619
	pop af	; 061B
	ld de,01c80h	; 061C
	call Ym_WriteA	; 061F
	ld de,01c00h	; 0622
	ld (iy+12),e	; 0625
	call Ym_WriteA	; 0628
	ld de,01000h	; 062B
	ld (iy+0),e	; 062E
	call Ym_WriteA	; 0631
	ld d,019h	; 0634
	ld e,l	; 0636
	ld (iy+9),e	; 0637
	call Ym_WriteA	; 063A
	ld d,01ah	; 063D
	ld e,h	; 063F
	ld (iy+10),e	; 0640
	call Ym_WriteA	; 0643
	ld (0fa8ah),hl	; 0646
	ld d,012h	; 0649
	ld l,(ix+1)	; 064B
	ld (iy+2),l	; 064E
	ld e,l	; 0651
	call Ym_WriteA	; 0652
	ld d,013h	; 0655
	ld h,(ix+2)	; 0657
	ld (iy+3),h	; 065A
	ld e,h	; 065D
	call Ym_WriteA	; 065E
	ld d,014h	; 0661
	ld c,(ix+3)	; 0663
	ld (iy+4),c	; 0666
	ld e,c	; 0669
	call Ym_WriteA	; 066A
	ld d,015h	; 066D
	ld b,(ix+4)	; 066F
	ld (iy+5),b	; 0672
	ld e,b	; 0675
	call Ym_WriteA	; 0676
	ld (0fc43h),bc	; 0679
	ld a,(ix+5)	; 067D
	or a	; 0680
	jr z,loc_069D	; 0681
	ld (0fc3eh),a	; 0683
	ld e,(ix+6)	; 0686
	ld d,(ix+7)	; 0689
	ld (0fc3fh),de	; 068C
	ld c,(ix+8)	; 0690
	ld b,(ix+9)	; 0693
	ld (0fc41h),bc	; 0696
	call loc_076F	; 069A
loc_069D:
	ld a,(0fc38h)	; 069D
	or a	; 06A0
	jr z,loc_06AB	; 06A1
	ld a,(0fa89h)	; 06A3
	or a	; 06A6
	jr nz,loc_06B9	; 06A7
	jr loc_06B1	; 06A9
loc_06AB:
	ld a,(0fa88h)	; 06AB
	or a	; 06AE
	jr nz,loc_06B9	; 06AF
loc_06B1:
	ld d,01bh	; 06B1
	ld e,(iy+11)	; 06B3
	call Ym_WriteA	; 06B6
loc_06B9:
	ld de,01080h	; 06B9
	ld (iy+0),e	; 06BC
	call Ym_WriteA	; 06BF
	ret	; 06C2
loc_06C3:
	ld (0fa8ah),hl	; 06C3
	ld a,(0fc38h)	; 06C6
	or a	; 06C9
	jr z,loc_06D4	; 06CA
	ld a,(0fa89h)	; 06CC
	or a	; 06CF
	jr nz,loc_06E2	; 06D0
	jr loc_06DA	; 06D2
loc_06D4:
	ld a,(0fa88h)	; 06D4
	or a	; 06D7
	jr nz,loc_06E2	; 06D8
loc_06DA:
	ld d,01bh	; 06DA
	ld e,(iy+11)	; 06DC
	call Ym_WriteA	; 06DF
loc_06E2:
	ld d,019h	; 06E2
	ld e,l	; 06E4
	ld (iy+9),e	; 06E5
	call Ym_WriteA	; 06E8
	ld d,01ah	; 06EB
	ld e,h	; 06ED
	ld (iy+10),e	; 06EE
	call Ym_WriteA	; 06F1
	ret	; 06F4
; AdpcmB_End [C] end of an ADPCM-B sample: repeat or stop
AdpcmB_End:
	di	; 06F5
	push iy	; 06F6
	ld a,(0fc3eh)	; 06F8
	or a	; 06FB
	jr z,loc_072E	; 06FC
	cp 0ffh	; 06FE
	jr z,loc_0709	; 0700
	dec a	; 0702
	ld (0fc3eh),a	; 0703
	or a	; 0706
	jr z,loc_075C	; 0707
loc_0709:
	ld hl,(0fc3fh)	; 0709
	ld bc,(0fc41h)	; 070C
loc_0710:
	ld de,01000h	; 0710
	call Ym_WriteA	; 0713
	ld de,01c80h	; 0716
	call Ym_WriteA	; 0719
	ld de,01c00h	; 071C
	call Ym_WriteA	; 071F
	call loc_076F	; 0722
	ld de,01080h	; 0725
	call Ym_WriteA	; 0728
	pop iy	; 072B
	ret	; 072D
loc_072E:
	ld de,01000h	; 072E
	call Ym_WriteA	; 0731
	ld iy,0fcd0h	; 0734
	ld (iy+0),000h	; 0738
	ld a,(0fc35h)	; 073C
	or a	; 073F
	jr nz,loc_074D	; 0740
	ld a,(0fe2fh)	; 0742
	or a	; 0745
	call nz,loc_0750	; 0746
	xor a	; 0749
	ld (0fe2fh),a	; 074A
loc_074D:
	pop iy	; 074D
	ret	; 074F
loc_0750:
	ld hl,0faa4h	; 0750
	ld de,0fa8ah	; 0753
	ld bc,0001ah	; 0756
	ldir	; 0759
	ret	; 075B
loc_075C:
	ld hl,(0fc41h)	; 075C
	inc hl	; 075F
	ld d,h	; 0760
	ld e,l	; 0761
	ld bc,(0fc43h)	; 0762
	or a	; 0766
	sbc hl,bc	; 0767
	jr z,loc_072E	; 0769
	ld h,d	; 076B
	ld l,e	; 076C
	jr loc_0710	; 076D
loc_076F:
	ld iy,0fc80h	; 076F
	ld d,012h	; 0773
	ld e,l	; 0775
	ld (iy+2),e	; 0776
	call Ym_WriteA	; 0779
	ld d,013h	; 077C
	ld e,h	; 077E
	ld (iy+3),e	; 077F
	call Ym_WriteA	; 0782
	ld d,014h	; 0785
	ld e,c	; 0787
	ld (iy+4),e	; 0788
	call Ym_WriteA	; 078B
	ld d,015h	; 078E
	ld e,b	; 0790
	ld (iy+5),e	; 0791
	call Ym_WriteA	; 0794
	ret	; 0797
; VoiceBank19_Get [C] A = number: IX = record of VoiceBank19
VoiceBank19_Get:
	ld l,a	; 0798
	ld h,000h	; 0799
	ld c,l	; 079B
	ld b,000h	; 079C
	add hl,hl	; 079E
	add hl,hl	; 079F
	add hl,hl	; 07A0
	push hl	; 07A1
	add hl,hl	; 07A2
	pop de	; 07A3
	add hl,de	; 07A4
	add hl,bc	; 07A5
	add hl,bc	; 07A6
	ld de,VoiceBank19	; 07A7
	add hl,de	; 07AA
	push hl	; 07AB
	pop ix	; 07AC
	ret	; 07AE
loc_07AF:
	sub 080h	; 07AF
	ld e,a	; 07B1
	ld d,000h	; 07B2
	ld hl,VoiceNumbers	; 07B4
	add hl,de	; 07B7
	ld a,(hl)	; 07B8
	ret	; 07B9
	sub 040h	; 07BA not referenced
	ld e,a	; 07BC not referenced
	ld d,000h	; 07BD not referenced
	ld hl,VoiceNumbersOld	; 07BF not referenced
	add hl,de	; 07C2 not referenced
	ld a,(hl)	; 07C3 not referenced
	ret	; 07C4 not referenced
loc_07C5:
	push bc	; 07C5
	ld hl,0fa8ah	; 07C6
	ld de,0faa4h	; 07C9
	ld bc,0001ah	; 07CC
	ldir	; 07CF
	pop bc	; 07D1
loc_07D2:
	ld a,(ix+13)	; 07D2
	ld (0fa90h),a	; 07D5
	ld a,(ix+14)	; 07D8
	and 00fh	; 07DB
	ld (0fa8fh),a	; 07DD
	ld e,(ix+15)	; 07E0
	ld d,(ix+16)	; 07E3
	ld (0fa92h),de	; 07E6
	ld e,(ix+17)	; 07EA
	ld d,(ix+18)	; 07ED
	ld (0fa94h),de	; 07F0
	ld e,(ix+19)	; 07F4
	ld d,(ix+20)	; 07F7
	ld (0fa96h),de	; 07FA
	ld de,00000h	; 07FE
	ld (0fa8ch),de	; 0801
	ld a,(ix+21)	; 0805
	ld (0fa9ch),a	; 0808
	ld a,(ix+22)	; 080B
	ld (0faa1h),a	; 080E
	ld a,(ix+23)	; 0811
	ld (0fa9dh),a	; 0814
	ld a,(ix+24)	; 0817
	ld (0fa9eh),a	; 081A
	ld a,(ix+25)	; 081D
	ld (0fa9fh),a	; 0820
	ret	; 0823
loc_0824:
	sub 0f0h	; 0824
	ld e,a	; 0826
	ld d,000h	; 0827
	ld hl,VoiceSequenceTable	; 0829
	add hl,de	; 082C
	add hl,de	; 082D
	ld e,(hl)	; 082E
	inc hl	; 082F
	ld h,(hl)	; 0830
	ld l,e	; 0831
	push hl	; 0832
	pop ix	; 0833
	push bc	; 0835
	ld a,(OverrideCode)	; 0836
	ld b,a	; 0839
	ld a,(0fe3ah)	; 083A
	cp b	; 083D
	pop bc	; 083E
	jr z,loc_0846	; 083F
	ld a,(0fe31h)	; 0841
	or a	; 0844
	ret nz	; 0845
loc_0846:
	ld iy,0fcd0h	; 0846
	ld a,(iy+0)	; 084A
	ld b,(ix+0)	; 084D
	or a	; 0850
	jr z,loc_0858	; 0851
	ld a,(iy+2)	; 0853
	cp b	; 0856
	ret c	; 0857
loc_0858:
	ld a,(0fc35h)	; 0858
	or a	; 085B
	jr z,loc_0863	; 085C
	ld a,(0fc36h)	; 085E
	cp b	; 0861
	ret c	; 0862
loc_0863:
	ld (iy+0),000h	; 0863
	ld a,b	; 0867
	ld (0fc36h),a	; 0868
	ld a,0ffh	; 086B
	ld (0fc35h),a	; 086D
	ld (0fe2fh),a	; 0870
	ld hl,0f927h	; 0873
	ld (hl),000h	; 0876
	ld hl,0fa57h	; 0878
	ld (hl),000h	; 087B
	ld iy,0fdd8h	; 087D
	ld a,00eh	; 0881
	ld b,007h	; 0883
	call loc_2959	; 0885
	ld (iy+0),000h	; 0888
	ld a,(ix+4)	; 088C
	or 0c0h	; 088F
	ld (iy+1),a	; 0891
	ld l,(ix+1)	; 0894
	ld h,(ix+2)	; 0897
	ld (iy+9),l	; 089A
	ld (iy+10),h	; 089D
	ld (iy+11),l	; 08A0
	ld (iy+12),h	; 08A3
	ld iy,0fac6h	; 08A6
	ld b,(ix+3)	; 08AA
	ld (iy+7),b	; 08AD
	ret	; 08B0
	ld a,(0fc36h)	; 08B1 not referenced
	cp b	; 08B4 not referenced
	ret	; 08B5 not referenced
; PlaySsgEffect [C] codes of kind 5
PlaySsgEffect:
	di	; 08B6
	ld a,(0fe39h)	; 08B7
	ld (0fe3ah),a	; 08BA
loc_08BD:
	call loc_09CB	; 08BD
	sub 060h	; 08C0
	ld e,a	; 08C2
	ld d,000h	; 08C3
	ld hl,SsgEffectTable	; 08C5
	add hl,de	; 08C8
	add hl,de	; 08C9
	ld e,(hl)	; 08CA
	inc hl	; 08CB
	ld h,(hl)	; 08CC
	ld l,e	; 08CD
	push hl	; 08CE
	pop ix	; 08CF
	ld iy,0fd98h	; 08D1
	push bc	; 08D5
	ld a,(OverrideCode)	; 08D6
	ld b,a	; 08D9
	ld a,(0fe3ah)	; 08DA
	cp b	; 08DD
	pop bc	; 08DE
	jr z,loc_08E8	; 08DF
	ld a,(0fe31h)	; 08E1
	or a	; 08E4
	ret nz	; 08E5
	jr loc_08ED	; 08E6
loc_08E8:
	ld a,004h	; 08E8
	ld (0fe40h),a	; 08EA
loc_08ED:
	ld b,(ix+0)	; 08ED
	ld a,(0fe18h)	; 08F0
	or a	; 08F3
	jr z,loc_08FB	; 08F4
	ld a,(0fe19h)	; 08F6
	cp b	; 08F9
	ret c	; 08FA
loc_08FB:
	ld a,b	; 08FB
	ld (0fe19h),a	; 08FC
	ld a,0ffh	; 08FF
	ld (0fe18h),a	; 0901
	call Ssg_AllOff	; 0904
	ld de,00010h	; 0907
	ld hl,0f827h	; 090A
	ld (hl),000h	; 090D
	ld hl,0f877h	; 090F
	ld (hl),000h	; 0912
	add hl,de	; 0914
	ld (hl),000h	; 0915
	add hl,de	; 0917
	ld (hl),000h	; 0918
	ld hl,0f957h	; 091A
	ld (hl),000h	; 091D
	ld hl,0f9a7h	; 091F
	ld (hl),000h	; 0922
	add hl,de	; 0924
	ld (hl),000h	; 0925
	add hl,de	; 0927
	ld (hl),000h	; 0928
	ld a,005h	; 092A
	ld b,007h	; 092C
	call loc_2959	; 092E
	ld (iy+0),000h	; 0931
	ld a,(ix+9)	; 0935
	ld (iy+1),a	; 0938
	ld l,(ix+1)	; 093B
	ld h,(ix+2)	; 093E
	ld (iy+9),l	; 0941
	ld (iy+10),h	; 0944
	ld (iy+11),l	; 0947
	ld (iy+12),h	; 094A
	ld de,00010h	; 094D
	add iy,de	; 0950
	ld a,006h	; 0952
	ld b,007h	; 0954
	call loc_2959	; 0956
	ld (iy+0),000h	; 0959
	ld a,(ix+10)	; 095D
	ld (iy+1),a	; 0960
	ld l,(ix+3)	; 0963
	ld h,(ix+4)	; 0966
	ld (iy+9),l	; 0969
	ld (iy+10),h	; 096C
	ld (iy+11),l	; 096F
	ld (iy+12),h	; 0972
	ld de,00010h	; 0975
	add iy,de	; 0978
	ld a,007h	; 097A
	ld b,007h	; 097C
	call loc_2959	; 097E
	ld (iy+0),000h	; 0981
	ld a,(ix+11)	; 0985
	ld (iy+1),a	; 0988
	ld l,(ix+5)	; 098B
	ld h,(ix+6)	; 098E
	ld (iy+9),l	; 0991
	ld (iy+10),h	; 0994
	ld (iy+11),l	; 0997
	ld (iy+12),h	; 099A
	ld iy,0fdc8h	; 099D
	ld a,000h	; 09A1
	ld b,007h	; 09A3
	call loc_2959	; 09A5
	ld (iy+0),000h	; 09A8
	ld a,(ix+12)	; 09AC
	ld (iy+1),a	; 09AF
	ld l,(ix+7)	; 09B2
	ld h,(ix+8)	; 09B5
	ld (iy+9),l	; 09B8
	ld (iy+10),h	; 09BB
	ld (iy+11),l	; 09BE
	ld (iy+12),h	; 09C1
	ld a,(ix+13)	; 09C4
	ld (0fe1ah),a	; 09C7
	ret	; 09CA
loc_09CB:
	push af	; 09CB
	push hl	; 09CC
	ld hl,0f806h	; 09CD
	ld (hl),000h	; 09D0
	ld hl,0f811h	; 09D2
	ld (hl),000h	; 09D5
	ld hl,0f81ch	; 09D7
	ld (hl),000h	; 09DA
	pop hl	; 09DC
	pop af	; 09DD
	ret	; 09DE
; Fm_AllOff [C] stops the four FM channels (key off)
Fm_AllOff:
	ld de,02801h	; 09DF
	call Ym_WriteA	; 09E2
	ld de,02802h	; 09E5
	call Ym_WriteA	; 09E8
	ld de,02805h	; 09EB
	call Ym_WriteA	; 09EE
	ld de,02806h	; 09F1
	call Ym_WriteA	; 09F4
	ret	; 09F7
; Ssg_AllOff [C] volume 0 on the three SSG channels
Ssg_AllOff:
	ld a,(0fe40h)	; 09F8
	cp 004h	; 09FB
	ret z	; 09FD
	ld de,00800h	; 09FE
	call Ym_WriteA	; 0A01
	ld de,00900h	; 0A04
	call Ym_WriteA	; 0A07
	ld de,00a00h	; 0A0A
	call Ym_WriteA	; 0A0D
	ret	; 0A10
loc_0A11:
	push ix	; 0A11
	ld d,000h	; 0A13
	exx	; 0A15
	ld d,01ch	; 0A16
	exx	; 0A18
	ld e,087h	; 0A19
	call Ym_WriteB	; 0A1B
	exx	; 0A1E
	ld e,007h	; 0A1F
	call Ym_WriteA	; 0A21
	exx	; 0A24
	ld a,(0fe42h)	; 0A25
	or a	; 0A28
	jr nz,loc_0A37	; 0A29
	ld e,088h	; 0A2B
	call Ym_WriteB	; 0A2D
	exx	; 0A30
	ld e,008h	; 0A31
	call Ym_WriteA	; 0A33
	exx	; 0A36
loc_0A37:
	ld a,(0fe43h)	; 0A37
	or a	; 0A3A
	jr nz,loc_0A49	; 0A3B
	ld e,090h	; 0A3D
	call Ym_WriteB	; 0A3F
	exx	; 0A42
	ld e,010h	; 0A43
	call Ym_WriteA	; 0A45
	exx	; 0A48
loc_0A49:
	ld a,(0fe44h)	; 0A49
	or a	; 0A4C
	jr nz,loc_0A5B	; 0A4D
	ld e,0a0h	; 0A4F
	call Ym_WriteB	; 0A51
	exx	; 0A54
	ld e,020h	; 0A55
	call Ym_WriteA	; 0A57
	exx	; 0A5A
loc_0A5B:
	ld a,(0fe40h)	; 0A5B
	cp 003h	; 0A5E
	jr z,loc_0A74	; 0A60
	ld de,01001h	; 0A62
	call Ym_WriteA	; 0A65
	ld de,01000h	; 0A68
	call Ym_WriteA	; 0A6B
	ld de,01c80h	; 0A6E
	call Ym_WriteA	; 0A71
loc_0A74:
	ld de,01c00h	; 0A74
	call Ym_WriteA	; 0A77
	ld de,0013fh	; 0A7A
	call Ym_WriteB	; 0A7D
	pop ix	; 0A80
	ret	; 0A82
loc_0A83:
	ld a,(0fe2fh)	; 0A83
	or a	; 0A86
	jr nz,loc_0A91	; 0A87
	ld a,(0fc35h)	; 0A89
	or a	; 0A8C
	jr nz,loc_0A91	; 0A8D
	jr loc_0ABE	; 0A8F
loc_0A91:
	ld a,(0fe40h)	; 0A91
	cp 003h	; 0A94
	jr z,loc_0ABE	; 0A96
	ld de,01001h	; 0A98
	call Ym_WriteA	; 0A9B
	ld de,01000h	; 0A9E
	call Ym_WriteA	; 0AA1
	ld de,01c80h	; 0AA4
	call Ym_WriteA	; 0AA7
	ld de,01c00h	; 0AAA
	call Ym_WriteA	; 0AAD
	xor a	; 0AB0
	ld (0fc35h),a	; 0AB1
	ld (0fe2fh),a	; 0AB4
	push hl	; 0AB7
	ld hl,0fcd0h	; 0AB8
	ld (hl),000h	; 0ABB
	pop hl	; 0ABD
loc_0ABE:
	push ix	; 0ABE
	ld ix,0fbech	; 0AC0
	ld a,(0fe42h)	; 0AC4
	or a	; 0AC7
	jr nz,loc_0AEC	; 0AC8
	ld a,(ix+0)	; 0ACA
	or a	; 0ACD
	jr nz,loc_0AD8	; 0ACE
	ld a,(ix+7)	; 0AD0
	or a	; 0AD3
	jr nz,loc_0AD8	; 0AD4
	jr loc_0AEC	; 0AD6
loc_0AD8:
	ld (ix+0),000h	; 0AD8
	ld (ix+7),000h	; 0ADC
	ld e,088h	; 0AE0
	call Ym_WriteB	; 0AE2
	exx	; 0AE5
	ld e,008h	; 0AE6
	call Ym_WriteA	; 0AE8
	exx	; 0AEB
loc_0AEC:
	ld ix,0fbf5h	; 0AEC
	ld a,(0fe43h)	; 0AF0
	or a	; 0AF3
	jr nz,loc_0B18	; 0AF4
	ld a,(ix+0)	; 0AF6
	or a	; 0AF9
	jr nz,loc_0B04	; 0AFA
	ld a,(ix+7)	; 0AFC
	or a	; 0AFF
	jr nz,loc_0B04	; 0B00
	jr loc_0B18	; 0B02
loc_0B04:
	ld (ix+0),000h	; 0B04
	ld (ix+7),000h	; 0B08
	ld e,090h	; 0B0C
	call Ym_WriteB	; 0B0E
	exx	; 0B11
	ld e,010h	; 0B12
	call Ym_WriteA	; 0B14
	exx	; 0B17
loc_0B18:
	ld ix,0fbfeh	; 0B18
	ld a,(0fe44h)	; 0B1C
	or a	; 0B1F
	jr nz,loc_0B44	; 0B20
	ld a,(ix+0)	; 0B22
	or a	; 0B25
	jr nz,loc_0B30	; 0B26
	ld a,(ix+7)	; 0B28
	or a	; 0B2B
	jr nz,loc_0B30	; 0B2C
	jr loc_0B44	; 0B2E
loc_0B30:
	ld (ix+0),000h	; 0B30
	ld (ix+7),000h	; 0B34
	ld e,0a0h	; 0B38
	call Ym_WriteB	; 0B3A
	exx	; 0B3D
	ld e,020h	; 0B3E
	call Ym_WriteA	; 0B40
	exx	; 0B43
loc_0B44:
	pop ix	; 0B44
	ret	; 0B46
; SystemCommand [C] codes $00 to $1B: jumps through SystemCommandTable
SystemCommand:
	ld a,(0fe39h)	; 0B47
	ld e,a	; 0B4A
	ld d,000h	; 0B4B
	ld hl,00b54h	; 0B4D
	add hl,de	; 0B50
	add hl,de	; 0B51
	add hl,de	; 0B52
	jp (hl)	; 0B53
; SystemCommandTable [C] jp instructions, one per system command
SystemCommandTable:
	jp loc_0BC9	; 0B54
	jp Cmd01_Shutdown	; 0B57
	jp Cmd02_LogoTune	; 0B5A
	jp Cmd03_Restart	; 0B5D
	jp Cmd04_AllOff	; 0B60
	jp Cmd05_StopMusic	; 0B63
	jp Cmd06_StopEffects	; 0B66
	jp Cmd07_AllowAll	; 0B69
	jp Cmd08_AllowMusic	; 0B6C
	jp Cmd09_AllowEffects	; 0B6F
	jp Cmd0A_Fade	; 0B72
	jp Cmd0B_VibratoBOn	; 0B75
	jp Cmd0C_VibratoBOff	; 0B78
	jp Cmd0D_ClearEffectState	; 0B7B
	jp Cmd0E_Tempo	; 0B7E
	jp Cmd0F_SsgOff	; 0B81
	jp Cmd10_SelfTest	; 0B84
	jp loc_0DEC	; 0B87
	jp loc_0E03	; 0B8A
	jp loc_0E0E	; 0B8D
	jp Cmd14_StopEffect18	; 0B90
	jp Cmd15_RandomOn	; 0B93
	jp Cmd16_RandomOff	; 0B96
	jp loc_0CC1	; 0B99
	jp Cmd18_Effect	; 0B9C
	jp Cmd19_VoiceB	; 0B9F
loc_0BA2:
	ld a,000h	; 0BA2
	out (00ch),a	; 0BA4
	out (000h),a	; 0BA6
	ld sp,0fffch	; 0BA8
	ld hl,00bd8h	; 0BAB
	push hl	; 0BAE
	retn	; 0BAF
loc_0BB1:
	ld a,000h	; 0BB1
	out (00ch),a	; 0BB3
	out (000h),a	; 0BB5
	ld sp,0fffch	; 0BB7
	ld hl,00d29h	; 0BBA
	push hl	; 0BBD
	retn	; 0BBE
loc_0BC0:
	ld sp,0fffch	; 0BC0
	ld hl,00e65h	; 0BC3
	push hl	; 0BC6
	retn	; 0BC7
loc_0BC9:
	ret	; 0BC9
; Cmd02_LogoTune [C] plays tune $5F, the jingle of the NEO-GEO logo: the system ROM sends $02 for its logo screen (SP-S2, $C1802E)
Cmd02_LogoTune:
	di	; 0BCA
	xor a	; 0BCB
	ld (0fed5h),a	; 0BCC
	ld (0fe23h),a	; 0BCF
	ld a,05fh	; 0BD2
	push af	; 0BD4
	jp loc_0F3A	; 0BD5
; Cmd01_Shutdown [C] silences the chip, then waits in RAM
Cmd01_Shutdown:
	di	; 0BD8
	call Bank_SetDefault	; 0BD9
	xor a	; 0BDC
	out (00ch),a	; 0BDD
	ld b,030h	; 0BDF
loc_0BE1:
	djnz loc_0BE1	; 0BE1
	xor a	; 0BE3
	out (00ch),a	; 0BE4
	ld (0fe2fh),a	; 0BE6
	ld (0fe29h),a	; 0BE9
	ld (0fe28h),a	; 0BEC
	di	; 0BEF
	ld de,0b500h	; 0BF0
	call Ym_WriteA	; 0BF3
	call Ym_WriteB	; 0BF6
	ld de,0b600h	; 0BF9
	call Ym_WriteA	; 0BFC
	call Ym_WriteB	; 0BFF
	ld de,000bfh	; 0C02
	call Ym_WriteB	; 0C05
	ld de,01001h	; 0C08
	call Ym_WriteA	; 0C0B
	ld de,01cbfh	; 0C0E
	call Ym_WriteA	; 0C11
	ld de,01c00h	; 0C14
	call Ym_WriteA	; 0C17
	ld b,00dh	; 0C1A
	ld de,0417fh	; 0C1C
loc_0C1F:
	call Ym_WriteA	; 0C1F
	call Ym_WriteB	; 0C22
	ex de,hl	; 0C25
	ld de,00100h	; 0C26
	add hl,de	; 0C29
	ex de,hl	; 0C2A
	djnz loc_0C1F	; 0C2B
	ld de,02801h	; 0C2D
	call Ym_WriteA	; 0C30
	ld de,02802h	; 0C33
	call Ym_WriteA	; 0C36
	ld de,02805h	; 0C39
	call Ym_WriteA	; 0C3C
	ld de,02806h	; 0C3F
	call Ym_WriteA	; 0C42
	ld de,00800h	; 0C45
	call Ym_WriteA	; 0C48
	ld de,00900h	; 0C4B
	call Ym_WriteA	; 0C4E
	ld de,00a00h	; 0C51
	call Ym_WriteA	; 0C54
	ld hl,0fffdh	; 0C57
	ld (hl),0c3h	; 0C5A
	ld (0fffeh),hl	; 0C5C
	ld a,001h	; 0C5F
	ld (0fed6h),a	; 0C61
	out (00ch),a	; 0C64
	jp 0fffdh	; 0C66
; Cmd18_Effect [C] next byte = number in EffectBank18
Cmd18_Effect:
	call Queue_WaitByte	; 0C69
	or a	; 0C6C
	jp z,Command_Dispatch	; 0C6D
	cp 010h	; 0C70
	jp c,Command_Dispatch	; 0C72
	ld hl,EffectBank18Allowed	; 0C75
	push bc	; 0C78
	call Bitmap_Test	; 0C79
	pop bc	; 0C7C
	or a	; 0C7D
	ret z	; 0C7E
	ld a,(0fe39h)	; 0C7F
	di	; 0C82
	push af	; 0C83
	ld a,018h	; 0C84
	ld (0fe3ah),a	; 0C86
	pop af	; 0C89
	jp PlayEffectBank18	; 0C8A
; Bitmap_Test [C] is number A allowed by the bitmap at HL
Bitmap_Test:
	ld c,a	; 0C8D
	and 007h	; 0C8E
	ld b,003h	; 0C90
loc_0C92:
	srl c	; 0C92
	djnz loc_0C92	; 0C94
	add hl,bc	; 0C96
	ld b,a	; 0C97
	ld c,080h	; 0C98
	or a	; 0C9A
	jr z,loc_0CA1	; 0C9B
loc_0C9D:
	srl c	; 0C9D
	djnz loc_0C9D	; 0C9F
loc_0CA1:
	ld a,c	; 0CA1
	and (hl)	; 0CA2
	ret	; 0CA3
; Cmd19_VoiceB [C] same for ADPCM-B: next byte = number in VoiceBank19
Cmd19_VoiceB:
	call Queue_WaitByte	; 0CA4
	or a	; 0CA7
	jp z,Command_Dispatch	; 0CA8
	cp 010h	; 0CAB
	jp c,Command_Dispatch	; 0CAD
	ld hl,VoiceBank19Allowed	; 0CB0
	push bc	; 0CB3
	call Bitmap_Test	; 0CB4
	pop bc	; 0CB7
	or a	; 0CB8
	ret z	; 0CB9
	ld a,(0fe39h)	; 0CBA
	di	; 0CBD
	jp loc_04D4	; 0CBE
loc_0CC1:
	ld a,(0fe3eh)	; 0CC1
	xor 0ffh	; 0CC4
	ld (0fe3eh),a	; 0CC6
	xor a	; 0CC9
	ld (0fe3fh),a	; 0CCA
	ret	; 0CCD
; Cmd15_RandomOn [C] from now on the main loop writes random numbers ($80 to $FF, register R) to the port that the 68000 reads
Cmd15_RandomOn:
	ld a,0ffh	; 0CCE
	ld (0fed5h),a	; 0CD0
	ret	; 0CD3
; Cmd16_RandomOff [C] stops what command $15 started
Cmd16_RandomOff:
	xor a	; 0CD4
	ld (0fed5h),a	; 0CD5
	ret	; 0CD8
; Cmd14_StopEffect18 [C] stops effect number (next byte) of bank $18
Cmd14_StopEffect18:
	call Queue_WaitByte	; 0CD9
	or a	; 0CDC
	jp z,Command_Dispatch	; 0CDD
	cp 010h	; 0CE0
	jp c,Command_Dispatch	; 0CE2
	ld hl,EffectBank18Allowed	; 0CE5
	push bc	; 0CE8
	call Bitmap_Test	; 0CE9
	pop bc	; 0CEC
	or a	; 0CED
	ret z	; 0CEE
	ld a,(0fe39h)	; 0CEF
	di	; 0CF2
	ld a,e	; 0CF3
	ld iy,0fbech	; 0CF4
	ld bc,0030bh	; 0CF8
loc_0CFB:
	ld a,(iy+0)	; 0CFB
	or a	; 0CFE
	call nz,loc_0D12	; 0CFF
	ld a,(iy+7)	; 0D02
	or a	; 0D05
	call nz,loc_0D12	; 0D06
	ld de,00009h	; 0D09
	add iy,de	; 0D0C
	inc c	; 0D0E
	djnz loc_0CFB	; 0D0F
	ret	; 0D11
loc_0D12:
	ld a,(0fe39h)	; 0D12
	cp (iy+1)	; 0D15
	ret nz	; 0D18
	ld (iy+0),000h	; 0D19
	ld (iy+7),000h	; 0D1D
	di	; 0D21
	ld a,c	; 0D22
	push bc	; 0D23
	call loc_15AE	; 0D24
	pop bc	; 0D27
	ret	; 0D28
; Cmd03_Restart [C] silences the chip and restarts the program
Cmd03_Restart:
	di	; 0D29
	call Bank_SetDefault	; 0D2A
	ld a,001h	; 0D2D
	ld (0fed8h),a	; 0D2F
	xor a	; 0D32
	out (00ch),a	; 0D33
	out (000h),a	; 0D35
	ld d,0b5h	; 0D37
	ld e,000h	; 0D39
	call Ym_WriteA	; 0D3B
	call Ym_WriteB	; 0D3E
	ld d,0b6h	; 0D41
	call Ym_WriteA	; 0D43
	call Ym_WriteB	; 0D46
	jp Reset	; 0D49
; Cmd04_AllOff [C] stops every voice; effects stay off until another code
Cmd04_AllOff:
	di	; 0D4C
	xor a	; 0D4D
	ld (0fed5h),a	; 0D4E
	xor a	; 0D51
	ld (0fe2fh),a	; 0D52
	ld (0fe29h),a	; 0D55
	ld (0fe28h),a	; 0D58
	ld (0fcd0h),a	; 0D5B
	ld d,0b5h	; 0D5E
	ld e,000h	; 0D60
	call Ym_WriteA	; 0D62
	call Ym_WriteB	; 0D65
	ld d,0b6h	; 0D68
	call Ym_WriteA	; 0D6A
	call Ym_WriteB	; 0D6D
	call loc_0A83	; 0D70
	call Fm_AllOff	; 0D73
	call loc_0A11	; 0D76
	call Ssg_AllOff	; 0D79
	call loc_167A	; 0D7C
	ld a,0ffh	; 0D7F
	ld (0fe31h),a	; 0D81
	ld (0fe30h),a	; 0D84
	ret	; 0D87
; Cmd05_StopMusic [C] stops the music and refuses it until $07 or $08
Cmd05_StopMusic:
	di	; 0D88
	xor a	; 0D89
	ld (0fed5h),a	; 0D8A
	call Fm_AllOff	; 0D8D
	ld a,0ffh	; 0D90
	ld (0fe30h),a	; 0D92
	call loc_167A	; 0D95
	xor a	; 0D98
	ld (0fe29h),a	; 0D99
	ret	; 0D9C
; Cmd06_StopEffects [C] stops the effects and refuses them until $07 or $09
Cmd06_StopEffects:
	di	; 0D9D
	xor a	; 0D9E
	ld (0fed5h),a	; 0D9F
	call loc_0A83	; 0DA2
	call Ssg_AllOff	; 0DA5
	ld a,0ffh	; 0DA8
	ld (0fe31h),a	; 0DAA
	ret	; 0DAD
; Cmd07_AllowAll [C] music and effects play again
Cmd07_AllowAll:
	di	; 0DAE
	call loc_1665	; 0DAF
	xor a	; 0DB2
	ld (0fe30h),a	; 0DB3
	ld (0fe31h),a	; 0DB6
	ret	; 0DB9
; Cmd08_AllowMusic [C]
Cmd08_AllowMusic:
	di	; 0DBA
	xor a	; 0DBB
	ld (0fe30h),a	; 0DBC
	call loc_1665	; 0DBF
	xor a	; 0DC2
	ret	; 0DC3
; Cmd09_AllowEffects [C]
Cmd09_AllowEffects:
	di	; 0DC4
	xor a	; 0DC5
	ld (0fe31h),a	; 0DC6
	call loc_1665	; 0DC9
	ret	; 0DCC
; Cmd0A_Fade [C] fade out, speed in the next byte
Cmd0A_Fade:
	call Queue_WaitByte	; 0DCD
	or a	; 0DD0
	jp z,Command_Dispatch	; 0DD1
	ld iy,0fabeh	; 0DD4
	ld a,(0fe39h)	; 0DD8
	ld (iy+2),a	; 0DDB
	ld a,001h	; 0DDE
	ld (0fe23h),a	; 0DE0
	ld a,002h	; 0DE3
	ld (0fe36h),a	; 0DE5
	ld (0fe37h),a	; 0DE8
	ret	; 0DEB
loc_0DEC:
	xor a	; 0DEC
	ld (0fe23h),a	; 0DED
	ld iy,0fabeh	; 0DF0
	ld a,(iy+0)	; 0DF4
	and 0c7h	; 0DF7
	ld (iy+0),a	; 0DF9
	ret	; 0DFC
; Cmd0B_VibratoBOn [I] same flag as Music4C_VibratoBOn
Cmd0B_VibratoBOn:
	ld a,001h	; 0DFD
	ld (0fc33h),a	; 0DFF
	ret	; 0E02
loc_0E03:
	ld a,001h	; 0E03
	ld (0fc34h),a	; 0E05
	ret	; 0E08
; Cmd0C_VibratoBOff [I]
Cmd0C_VibratoBOff:
	xor a	; 0E09
	ld (0fc33h),a	; 0E0A
	ret	; 0E0D
loc_0E0E:
	xor a	; 0E0E
	ld (0fc34h),a	; 0E0F
	ret	; 0E12
loc_0E13:
	ld a,0ffh	; 0E13 not referenced
	ld (0fec8h),a	; 0E15 not referenced
	ld a,(0fe2ch)	; 0E18 not referenced
	or a	; 0E1B not referenced
	jr nz,loc_0E13	; 0E1C not referenced
	ld a,0ffh	; 0E1E not referenced
	ld (0fe2ch),a	; 0E20 not referenced
	ld a,(0fe39h)	; 0E23 not referenced
	and 003h	; 0E26 not referenced
	ld (0fe25h),a	; 0E28 not referenced
	ret	; 0E2B not referenced
	defb 0f3h,03eh,003h,032h,025h,0feh,0c9h	; 0E2C
; Cmd0D_ClearEffectState [I] clears $FC07 to $FC30: the state of the effect channels
Cmd0D_ClearEffectState:
	di	; 0E33
	ld hl,0fc07h	; 0E34
	ld (hl),000h	; 0E37
	ld de,0fc08h	; 0E39
	ld bc,00029h	; 0E3C
	ldir	; 0E3F
	ret	; 0E41
	xor a	; 0E42 not referenced
	ld (0fc3eh),a	; 0E43 not referenced
	ret	; 0E46 not referenced
; Cmd0F_SsgOff [C] stops the SSG effect
Cmd0F_SsgOff:
	di	; 0E47
	ld a,(0fe40h)	; 0E48
	cp 004h	; 0E4B
	ret z	; 0E4D
	xor a	; 0E4E
	ld (0fe18h),a	; 0E4F
	call Ssg_AllOff	; 0E52
	ret	; 0E55
; Cmd0E_Tempo [C] next byte = tempo of the music
Cmd0E_Tempo:
	call Queue_WaitByte	; 0E56
	or a	; 0E59
	jp z,Command_Dispatch	; 0E5A
	di	; 0E5D
	ld a,(0fe39h)	; 0E5E
	call Tempo_Set	; 0E61
	ret	; 0E64
; Cmd10_SelfTest [C] ROM checksum, then two RAM tests
Cmd10_SelfTest:
	di	; 0E65
	call Bank_SetDefault	; 0E66
	ld a,(0fed6h)	; 0E69
	exx	; 0E6C
	ld b,a	; 0E6D
	exx	; 0E6E
	ex af,af'	; 0E6F
	ld a,080h	; 0E70
	ex af,af'	; 0E72
	ld hl,00000h	; 0E73
	xor a	; 0E76
	ld (0fed5h),a	; 0E77
loc_0E7A:
	add a,(hl)	; 0E7A
	inc hl	; 0E7B
	push af	; 0E7C
	ld a,h	; 0E7D
	cp 0f0h	; 0E7E
	jr z,loc_0E85	; 0E80
	pop af	; 0E82
	jr loc_0E7A	; 0E83
loc_0E85:
	pop af	; 0E85
	ld b,a	; 0E86
	ld a,(00014h)	; 0E87
	cp b	; 0E8A
	jr z,loc_0E93	; 0E8B
	ex af,af'	; 0E8D
	set 0,a	; 0E8E
	ex af,af'	; 0E90
	jr loc_0E97	; 0E91
loc_0E93:
	ex af,af'	; 0E93
	res 0,a	; 0E94
	ex af,af'	; 0E96
loc_0E97:
	ld ix,00e9dh	; 0E97
	jr loc_0EAC	; 0E9B
	ex af,af'	; 0E9D
	cp 080h	; 0E9E
	ld a,001h	; 0EA0
	jr z,loc_0EA6	; 0EA2
	ld a,000h	; 0EA4
loc_0EA6:
	out (00ch),a	; 0EA6
	exx	; 0EA8
	jp Reset	; 0EA9
loc_0EAC:
	ld hl,0f800h	; 0EAC
	ld de,0f801h	; 0EAF
	ld bc,007ffh	; 0EB2
	ld a,055h	; 0EB5
	ld (hl),a	; 0EB7
	ldir	; 0EB8
	ld hl,0f800h	; 0EBA
	ld bc,007ffh	; 0EBD
loc_0EC0:
	cpi	; 0EC0
	jp nz,loc_0EEA	; 0EC2
	jp pe,loc_0EC0	; 0EC5
	ld hl,0f800h	; 0EC8
	ld de,0f801h	; 0ECB
	ld bc,007ffh	; 0ECE
	ld a,0aah	; 0ED1
	ld (hl),a	; 0ED3
	ldir	; 0ED4
	ld hl,0f800h	; 0ED6
	ld bc,007ffh	; 0ED9
loc_0EDC:
	cpi	; 0EDC
	jp nz,loc_0EEA	; 0EDE
	jp pe,loc_0EDC	; 0EE1
	ex af,af'	; 0EE4
	res 1,a	; 0EE5
	ex af,af'	; 0EE7
	jr loc_0EEE	; 0EE8
loc_0EEA:
	ex af,af'	; 0EEA
	set 1,a	; 0EEB
	ex af,af'	; 0EED
loc_0EEE:
	ld hl,0f800h	; 0EEE
	ld bc,003ffh	; 0EF1
loc_0EF4:
	ld e,l	; 0EF4
	ld d,h	; 0EF5
	ld (hl),e	; 0EF6
	inc hl	; 0EF7
	ld (hl),d	; 0EF8
	inc hl	; 0EF9
	dec bc	; 0EFA
	ld a,b	; 0EFB
	or c	; 0EFC
	jr nz,loc_0EF4	; 0EFD
	ld hl,0f800h	; 0EFF
	ld bc,003ffh	; 0F02
loc_0F05:
	ld e,l	; 0F05
	ld d,h	; 0F06
	ld a,(hl)	; 0F07
	cp e	; 0F08
	jr nz,loc_0F1C	; 0F09
	inc hl	; 0F0B
	ld a,(hl)	; 0F0C
	cp d	; 0F0D
	jr nz,loc_0F1C	; 0F0E
	inc hl	; 0F10
	dec bc	; 0F11
	ld a,b	; 0F12
	or c	; 0F13
	jr nz,loc_0F05	; 0F14
	ex af,af'	; 0F16
	res 2,a	; 0F17
	ex af,af'	; 0F19
	jp (ix)	; 0F1A
loc_0F1C:
	ex af,af'	; 0F1C
	set 2,a	; 0F1D
	ex af,af'	; 0F1F
	jp (ix)	; 0F20
; PlayMusic [C] address of the tune in MusicTable, ROM window in MusicBanks (when the driver has it)
PlayMusic:
	di	; 0F22
	ld a,(0fe39h)	; 0F23
loc_0F26:
	push af	; 0F26
	ld a,(0fe30h)	; 0F27
	or a	; 0F2A
	jp nz,loc_11F3	; 0F2B
	ld a,(0fe2fh)	; 0F2E
	or a	; 0F31
	jr nz,loc_0F4A	; 0F32
	ld a,(0fc35h)	; 0F34
	or a	; 0F37
	jr nz,loc_0F4A	; 0F38
loc_0F3A:
	xor a	; 0F3A
	ld (0fc3eh),a	; 0F3B
	ld de,01001h	; 0F3E
	call Ym_WriteA	; 0F41
	ld de,01000h	; 0F44
	call Ym_WriteA	; 0F47
loc_0F4A:
	ld a,0ffh	; 0F4A
	ld (0fe29h),a	; 0F4C
	ld (0fe28h),a	; 0F4F
	pop af	; 0F52
	sub 020h	; 0F53
	push af	; 0F55
	push hl	; 0F56
	push de	; 0F57
	ld hl,MusicBanks	; 0F58
	ld e,a	; 0F5B
	ld d,000h	; 0F5C
	add hl,de	; 0F5E
	ld a,(hl)	; 0F5F
	or a	; 0F60
	jr nz,loc_0F78	; 0F61
	ld a,01eh	; 0F63
	in a,(008h)	; 0F65
	ld a,00eh	; 0F67
	in a,(009h)	; 0F69
	ld a,006h	; 0F6B
	in a,(00ah)	; 0F6D
	ld a,002h	; 0F6F
	in a,(00bh)	; 0F71
	pop de	; 0F73
	pop hl	; 0F74
	pop af	; 0F75
	jr loc_0F8B	; 0F76
loc_0F78:
	ld a,02eh	; 0F78
	in a,(008h)	; 0F7A
	ld a,016h	; 0F7C
	in a,(009h)	; 0F7E
	ld a,00ah	; 0F80
	in a,(00ah)	; 0F82
	ld a,004h	; 0F84
	in a,(00bh)	; 0F86
	pop de	; 0F88
	pop hl	; 0F89
	pop af	; 0F8A
loc_0F8B:
	ld e,a	; 0F8B
	ld d,000h	; 0F8C
	ld hl,MusicTable	; 0F8E
	add hl,de	; 0F91
	add hl,de	; 0F92
	ld e,(hl)	; 0F93
	inc hl	; 0F94
	ld h,(hl)	; 0F95
	ld l,e	; 0F96
	push hl	; 0F97
	pop ix	; 0F98
	ld iy,0fce8h	; 0F9A
	call Fm_AllOff	; 0F9E
	ld hl,0f837h	; 0FA1
	ld de,00010h	; 0FA4
	ld (hl),000h	; 0FA7
	add hl,de	; 0FA9
	ld (hl),000h	; 0FAA
	add hl,de	; 0FAC
	ld (hl),000h	; 0FAD
	add hl,de	; 0FAF
	ld (hl),000h	; 0FB0
	ld de,00040h	; 0FB2
	add hl,de	; 0FB5
	ld b,007h	; 0FB6
	ld de,00010h	; 0FB8
loc_0FBB:
	ld (hl),000h	; 0FBB
	add hl,de	; 0FBD
	djnz loc_0FBB	; 0FBE
	ld hl,0f967h	; 0FC0
	ld de,00010h	; 0FC3
	ld (hl),000h	; 0FC6
	add hl,de	; 0FC8
	ld (hl),000h	; 0FC9
	add hl,de	; 0FCB
	ld (hl),000h	; 0FCC
	add hl,de	; 0FCE
	ld (hl),000h	; 0FCF
	ld de,00040h	; 0FD1
	add hl,de	; 0FD4
	ld b,007h	; 0FD5
	ld de,00010h	; 0FD7
loc_0FDA:
	ld (hl),000h	; 0FDA
	add hl,de	; 0FDC
	djnz loc_0FDA	; 0FDD
	ld a,(ix+23)	; 0FDF
	ld (0fe2bh),a	; 0FE2
	call Tempo_Set	; 0FE5
	ld a,001h	; 0FE8
	ld b,007h	; 0FEA
	call loc_2959	; 0FEC
	ld (iy+0),000h	; 0FEF
	ld a,(ix+27)	; 0FF3
	or 0c0h	; 0FF6
	ld (iy+1),a	; 0FF8
	ld a,0c0h	; 0FFB
	ld (0fb63h),a	; 0FFD
	ld l,(ix+1)	; 1000
	ld h,(ix+2)	; 1003
	ld (iy+9),l	; 1006
	ld (iy+10),h	; 1009
	ld (iy+11),l	; 100C
	ld (iy+12),h	; 100F
	ld de,00010h	; 1012
	add iy,de	; 1015
	ld a,002h	; 1017
	ld b,007h	; 1019
	call loc_2959	; 101B
	ld (iy+0),000h	; 101E
	ld a,(ix+29)	; 1022
	or 0c0h	; 1025
	ld (iy+1),a	; 1027
	ld a,0c0h	; 102A
	ld (0fb64h),a	; 102C
	ld l,(ix+3)	; 102F
	ld h,(ix+4)	; 1032
	ld (iy+9),l	; 1035
	ld (iy+10),h	; 1038
	ld (iy+11),l	; 103B
	ld (iy+12),h	; 103E
	ld de,00010h	; 1041
	add iy,de	; 1044
	ld a,003h	; 1046
	ld b,007h	; 1048
	call loc_2959	; 104A
	ld (iy+0),000h	; 104D
	ld a,(ix+31)	; 1051
	or 0c0h	; 1054
	ld (iy+1),a	; 1056
	ld a,0c0h	; 1059
	ld (0fbeah),a	; 105B
	ld l,(ix+5)	; 105E
	ld h,(ix+6)	; 1061
	ld (iy+9),l	; 1064
	ld (iy+10),h	; 1067
	ld (iy+11),l	; 106A
	ld (iy+12),h	; 106D
	ld de,00010h	; 1070
	add iy,de	; 1073
	ld a,004h	; 1075
	ld b,007h	; 1077
	call loc_2959	; 1079
	ld (iy+0),000h	; 107C
	ld a,(ix+33)	; 1080
	or 0c0h	; 1083
	ld (iy+1),a	; 1085
	ld a,0c0h	; 1088
	ld (0fbebh),a	; 108A
	ld l,(ix+7)	; 108D
	ld h,(ix+8)	; 1090
	ld (iy+9),l	; 1093
	ld (iy+10),h	; 1096
	ld (iy+11),l	; 1099
	ld (iy+12),h	; 109C
	ld de,00010h	; 109F
	add iy,de	; 10A2
	ld a,008h	; 10A4
	ld b,007h	; 10A6
	call loc_2959	; 10A8
	ld (iy+0),000h	; 10AB
	ld a,(ix+35)	; 10AF
	or 0c0h	; 10B2
	ld (iy+1),a	; 10B4
	ld l,(ix+9)	; 10B7
	ld h,(ix+10)	; 10BA
	ld (iy+9),l	; 10BD
	ld (iy+10),h	; 10C0
	ld (iy+11),l	; 10C3
	ld (iy+12),h	; 10C6
	ld de,00010h	; 10C9
	add iy,de	; 10CC
	ld a,009h	; 10CE
	ld b,007h	; 10D0
	call loc_2959	; 10D2
	ld (iy+0),000h	; 10D5
	ld a,(ix+37)	; 10D9
	or 0c0h	; 10DC
	ld (iy+1),a	; 10DE
	ld l,(ix+11)	; 10E1
	ld h,(ix+12)	; 10E4
	ld (iy+9),l	; 10E7
	ld (iy+10),h	; 10EA
	ld (iy+11),l	; 10ED
	ld (iy+12),h	; 10F0
	ld de,00010h	; 10F3
	add iy,de	; 10F6
	ld a,00ah	; 10F8
	ld b,007h	; 10FA
	call loc_2959	; 10FC
	ld (iy+0),000h	; 10FF
	ld a,(ix+39)	; 1103
	or 0c0h	; 1106
	ld (iy+1),a	; 1108
	ld l,(ix+13)	; 110B
	ld h,(ix+14)	; 110E
	ld (iy+9),l	; 1111
	ld (iy+10),h	; 1114
	ld (iy+11),l	; 1117
	ld (iy+12),h	; 111A
	ld de,00010h	; 111D
	add iy,de	; 1120
	ld a,00bh	; 1122
	ld b,007h	; 1124
	call loc_2959	; 1126
	ld (iy+0),000h	; 1129
	ld a,(ix+41)	; 112D
	or 0c0h	; 1130
	ld (iy+1),a	; 1132
	ld l,(ix+15)	; 1135
	ld h,(ix+16)	; 1138
	ld (iy+9),l	; 113B
	ld (iy+10),h	; 113E
	ld (iy+11),l	; 1141
	ld (iy+12),h	; 1144
	ld de,00010h	; 1147
	add iy,de	; 114A
	ld a,00ch	; 114C
	ld b,007h	; 114E
	call loc_2959	; 1150
	ld (iy+0),000h	; 1153
	ld a,(ix+43)	; 1157
	or 0c0h	; 115A
	ld (iy+1),a	; 115C
	ld l,(ix+17)	; 115F
	ld h,(ix+18)	; 1162
	ld (iy+9),l	; 1165
	ld (iy+10),h	; 1168
	ld (iy+11),l	; 116B
	ld (iy+12),h	; 116E
	ld de,00010h	; 1171
	add iy,de	; 1174
	ld a,00dh	; 1176
	ld b,007h	; 1178
	call loc_2959	; 117A
	ld (iy+0),000h	; 117D
	ld a,(ix+45)	; 1181
	or 0c0h	; 1184
	ld (iy+1),a	; 1186
	ld l,(ix+19)	; 1189
	ld h,(ix+20)	; 118C
	ld (iy+9),l	; 118F
	ld (iy+10),h	; 1192
	ld (iy+11),l	; 1195
	ld (iy+12),h	; 1198
	ld de,00010h	; 119B
	add iy,de	; 119E
	ld a,00eh	; 11A0
	ld b,007h	; 11A2
	call loc_2959	; 11A4
	ld (iy+0),000h	; 11A7
	ld a,(ix+47)	; 11AB
	or 0c0h	; 11AE
	ld (iy+1),a	; 11B0
	ld l,(ix+21)	; 11B3
	ld h,(ix+22)	; 11B6
	ld (iy+9),l	; 11B9
	ld (iy+10),h	; 11BC
	ld (iy+11),l	; 11BF
	ld (iy+12),h	; 11C2
	ld de,00010h	; 11C5
	ld a,(0fe23h)	; 11C8
	or a	; 11CB
	jr nz,loc_11EF	; 11CC
	ld iy,0fabeh	; 11CE
	ld b,(ix+24)	; 11D2
	ld (iy+1),b	; 11D5
	ld b,(ix+26)	; 11D8
	ld (iy+7),b	; 11DB
	ld e,(ix+25)	; 11DE
	ld (iy+6),e	; 11E1
	ld d,001h	; 11E4
	call Ym_WriteB	; 11E6
	ld hl,00000h	; 11E9
	ld (0fe34h),hl	; 11EC
loc_11EF:
	call loc_1688	; 11EF
	ret	; 11F2
loc_11F3:
	pop af	; 11F3
	ret	; 11F4
loc_11F5:
	ld a,(0fe31h)	; 11F5
	or a	; 11F8
	jp nz,loc_121C	; 11F9
	push ix	; 11FC
	ld ix,0f806h	; 11FE
	ld bc,00300h	; 1202
loc_1205:
	push bc	; 1205
	xor a	; 1206
	cp (ix+0)	; 1207
	jr z,loc_120F	; 120A
	call loc_122A	; 120C
loc_120F:
	pop bc	; 120F
	inc c	; 1210
	inc c	; 1211
	ld de,0000bh	; 1212
	add ix,de	; 1215
	djnz loc_1205	; 1217
	pop ix	; 1219
	ret	; 121B
loc_121C:
	call Ssg_AllOff	; 121C
	ld a,(0fe40h)	; 121F
	cp 004h	; 1222
	ret z	; 1224
	xor a	; 1225
	ld (0fe18h),a	; 1226
	ret	; 1229
loc_122A:
	dec (ix+8)	; 122A
	ret nz	; 122D
	ld l,(ix+1)	; 122E
	ld h,(ix+2)	; 1231
	ld e,(ix+3)	; 1234
	ld d,(ix+4)	; 1237
	or a	; 123A
	sbc hl,de	; 123B
	call loc_128D	; 123D
	ld a,c	; 1240
	out (004h),a	; 1241
	rst 008h	; 1243
	push af	; 1244
	ld a,l	; 1245
	out (005h),a	; 1246
	rst 010h	; 1248
	pop af	; 1249
	inc a	; 124A
	out (004h),a	; 124B
	rst 008h	; 124D
	ld a,h	; 124E
	out (005h),a	; 124F
	ld a,(ix+7)	; 1251
	ld (ix+8),a	; 1254
	ld e,(ix+5)	; 1257
	ld d,000h	; 125A
	ld e,003h	; 125C
	ld d,000h	; 125E
	ld l,(ix+3)	; 1260
	ld h,(ix+4)	; 1263
	ld a,(0fe3eh)	; 1266
	or a	; 1269
	jr z,loc_1273	; 126A
	sbc hl,de	; 126C
	call c,loc_1281	; 126E
	jr loc_127A	; 1271
loc_1273:
	ld a,(0fe3fh)	; 1273
	or a	; 1276
	jr nz,loc_1280	; 1277
	add hl,de	; 1279
loc_127A:
	ld (ix+3),l	; 127A
	ld (ix+4),h	; 127D
loc_1280:
	ret	; 1280
loc_1281:
	ld (ix+0),000h	; 1281
	call Ssg_AllOff	; 1285
	xor a	; 1288
	ld (0fe18h),a	; 1289
	ret	; 128C
loc_128D:
	push hl	; 128D
	push de	; 128E
	ld de,00070h	; 128F
	or a	; 1292
	sbc hl,de	; 1293
	jr c,loc_129A	; 1295
	pop de	; 1297
	pop hl	; 1298
	ret	; 1299
loc_129A:
	pop de	; 129A
	pop hl	; 129B
	push af	; 129C
	ld a,001h	; 129D
	ld (0fe3fh),a	; 129F
	ld hl,00070h	; 12A2
	pop af	; 12A5
	ret	; 12A6
loc_12A7:
	push hl	; 12A7
	push ix	; 12A8
	exx	; 12AA
	ld d,000h	; 12AB
	cp 003h	; 12AD
	jr c,loc_12C1	; 12AF
	ld c,006h	; 12B1
	ld hl,0fb65h	; 12B3
	sub 002h	; 12B6
	ld e,a	; 12B8
	add hl,de	; 12B9
	exx	; 12BA
	ld c,007h	; 12BB
	ld h,004h	; 12BD
	jr loc_12CD	; 12BF
loc_12C1:
	ld c,004h	; 12C1
	ld hl,0fadeh	; 12C3
	ld e,a	; 12C6
	add hl,de	; 12C7
	exx	; 12C8
	ld c,005h	; 12C9
	ld h,000h	; 12CB
loc_12CD:
	ld b,a	; 12CD
	ld a,028h	; 12CE
	out (004h),a	; 12D0
	rst 008h	; 12D2
	ld a,b	; 12D3
	or h	; 12D4
	or d	; 12D5
	out (005h),a	; 12D6
	rst 010h	; 12D8
	ld ix,0faceh	; 12D9
	ld (ix+8),a	; 12DD
	and 0f0h	; 12E0
	or a	; 12E2
	jp z,loc_1339	; 12E3
	ld a,e	; 12E6
	push af	; 12E7
	and 01fh	; 12E8
	ld e,a	; 12EA
	ld d,000h	; 12EB
	ld hl,dat_5494	; 12ED
	add hl,de	; 12F0
	add hl,de	; 12F1
	ld e,(hl)	; 12F2
	inc hl	; 12F3
	ld d,(hl)	; 12F4
	pop af	; 12F5
	ex (sp),ix	; 12F6
	push af	; 12F8
	push hl	; 12F9
	ld l,(ix+15)	; 12FA
	ld h,000h	; 12FD
	bit 7,l	; 12FF
	jr z,loc_1305	; 1301
	ld h,0ffh	; 1303
loc_1305:
	add hl,de	; 1305
	ex de,hl	; 1306
	pop hl	; 1307
	pop af	; 1308
	ex (sp),ix	; 1309
	rrca	; 130B
	rrca	; 130C
	and 038h	; 130D
	or d	; 130F
	ld d,a	; 1310
	ld a,0a4h	; 1311
	add a,b	; 1313
	exx	; 1314
	out (c),a	; 1315
	rst 008h	; 1317
	exx	; 1318
	out (c),d	; 1319
	rst 010h	; 131B
	ld a,0a0h	; 131C
	add a,b	; 131E
	exx	; 131F
	out (c),a	; 1320
	rst 008h	; 1322
	exx	; 1323
	out (c),e	; 1324
	rst 010h	; 1326
	push de	; 1327
	exx	; 1328
	ld e,070h	; 1329
	ld d,000h	; 132B
	add hl,de	; 132D
	pop de	; 132E
	ld (hl),e	; 132F
	inc hl	; 1330
	inc hl	; 1331
	inc hl	; 1332
	inc hl	; 1333
	ld (hl),d	; 1334
	exx	; 1335
	call loc_1C30	; 1336
loc_1339:
	pop ix	; 1339
	pop hl	; 133B
	ret	; 133C
loc_133D:
	call loc_1400	; 133D
	ret c	; 1340
	push hl	; 1341
	sub 005h	; 1342
	ld c,e	; 1344
	ex af,af'	; 1345
	ld a,d	; 1346
	or a	; 1347
	ld e,000h	; 1348
	ld (0fe45h),a	; 134A
	jr z,loc_1359	; 134D
	ex af,af'	; 134F
	ld hl,ChannelBits	; 1350
	ld e,a	; 1353
	ld d,000h	; 1354
	add hl,de	; 1356
	ld e,(hl)	; 1357
	ex af,af'	; 1358
loc_1359:
	ld a,007h	; 1359
	out (004h),a	; 135B
	rst 008h	; 135D
	in a,(005h)	; 135E
	cpl	; 1360
	or e	; 1361
	cpl	; 1362
	ld d,007h	; 1363
	ld e,a	; 1365
	call Ym_WriteA	; 1366
	ld e,c	; 1369
	ld d,000h	; 136A
	ld a,e	; 136C
	and 01fh	; 136D
	ld e,a	; 136F
	ld hl,dat_54D4	; 1370
	add hl,de	; 1373
	add hl,de	; 1374
	ld e,(hl)	; 1375
	inc hl	; 1376
	ld d,(hl)	; 1377
	ld a,c	; 1378
	and 0e0h	; 1379
	jr z,loc_1387	; 137B
	rlca	; 137D
	rlca	; 137E
	rlca	; 137F
	ld b,a	; 1380
loc_1381:
	srl d	; 1381
	rr e	; 1383
	djnz loc_1381	; 1385
loc_1387:
	push af	; 1387
	ld a,(0fe38h)	; 1388
	or a	; 138B
	jr z,loc_13B8	; 138C
	cp 005h	; 138E
	jr z,loc_13AE	; 1390
	cp 006h	; 1392
	jr z,loc_13A2	; 1394
	ld a,(0fe45h)	; 1396
	or a	; 1399
	jr z,loc_13B8	; 139A
	ld (0f804h),de	; 139C
	jr loc_13B8	; 13A0
loc_13A2:
	ld a,(0fe45h)	; 13A2
	or a	; 13A5
	jr z,loc_13B8	; 13A6
	ld (0f802h),de	; 13A8
	jr loc_13B8	; 13AC
loc_13AE:
	ld a,(0fe45h)	; 13AE
	or a	; 13B1
	jr z,loc_13B8	; 13B2
	ld (0f800h),de	; 13B4
loc_13B8:
	pop af	; 13B8
	ex af,af'	; 13B9
	add a,a	; 13BA
	ld h,a	; 13BB
	out (004h),a	; 13BC
	rst 008h	; 13BE
	ld a,e	; 13BF
	out (005h),a	; 13C0
	rst 010h	; 13C2
	ld a,h	; 13C3
	inc a	; 13C4
	out (004h),a	; 13C5
	rst 008h	; 13C7
	ld a,d	; 13C8
	out (005h),a	; 13C9
	rst 010h	; 13CB
	pop hl	; 13CC
	ret	; 13CD
loc_13CE:
	ld a,d	; 13CE
	or a	; 13CF
	jr z,loc_13EE	; 13D0
	ld d,006h	; 13D2
	call Ym_WriteA	; 13D4
	ld a,007h	; 13D7
	out (004h),a	; 13D9
	rst 008h	; 13DB
	in a,(005h)	; 13DC
	cpl	; 13DE
	and 0c7h	; 13DF
	ld d,a	; 13E1
	ld a,(0fe1ah)	; 13E2
	or d	; 13E5
	cpl	; 13E6
	ld d,007h	; 13E7
	ld e,a	; 13E9
	call Ym_WriteA	; 13EA
	ret	; 13ED
loc_13EE:
	ld a,007h	; 13EE
	out (004h),a	; 13F0
	rst 008h	; 13F2
	in a,(005h)	; 13F3
	cpl	; 13F5
	and 0c7h	; 13F6
	cpl	; 13F8
	ld d,007h	; 13F9
	ld e,a	; 13FB
	call Ym_WriteA	; 13FC
	ret	; 13FF
loc_1400:
	push af	; 1400
	push hl	; 1401
	cp 005h	; 1402
	jr z,loc_1414	; 1404
	cp 006h	; 1406
	jr z,loc_140F	; 1408
	ld hl,0f81ch	; 140A
	jr loc_1417	; 140D
loc_140F:
	ld hl,0f811h	; 140F
	jr loc_1417	; 1412
loc_1414:
	ld hl,0f806h	; 1414
loc_1417:
	xor a	; 1417
	or (hl)	; 1418
	jr nz,loc_141F	; 1419
	pop hl	; 141B
	pop af	; 141C
	or a	; 141D
	ret	; 141E
loc_141F:
	pop hl	; 141F
	pop af	; 1420
	scf	; 1421
	ret	; 1422
loc_1423:
	push hl	; 1423
	push ix	; 1424
	sub 008h	; 1426
	ld c,a	; 1428
	call EffectSlot_Get	; 1429
	jr c,loc_1453	; 142C
	ld a,(0fc38h)	; 142E
	or a	; 1431
	jr z,loc_1446	; 1432
	ld a,(ix+7)	; 1434
	or a	; 1437
	jp z,loc_1339	; 1438
	ld a,d	; 143B
	or a	; 143C
	jp z,loc_15C5	; 143D
	ld a,c	; 1440
	call loc_2A52	; 1441
	jr loc_1462	; 1444
loc_1446:
	xor a	; 1446
	cp (ix+0)	; 1447
	jp nz,loc_1339	; 144A
	cp (ix+7)	; 144D
	jp nz,loc_1339	; 1450
loc_1453:
	ld a,d	; 1453
	or a	; 1454
	jp z,loc_15C5	; 1455
	ld a,(0fe23h)	; 1458
	or a	; 145B
	jr nz,loc_1462	; 145C
	ld a,c	; 145E
	call loc_2A52	; 145F
loc_1462:
	ld a,c	; 1462
	ex (sp),ix	; 1463
	bit 3,(ix+0)	; 1465
	ex (sp),ix	; 1469
	jp nz,loc_1339	; 146B
	call EffectBank18_Get	; 146E
	call loc_0236	; 1471
	jp loc_1339	; 1474
loc_1477:
	push hl	; 1477
	push ix	; 1478
	ld a,b	; 147A
	ld (0fc37h),a	; 147B
	ld a,(0fc38h)	; 147E
	or a	; 1481
	jr z,loc_148D	; 1482
	ld a,(0fc35h)	; 1484
	or a	; 1487
	jr nz,loc_1494	; 1488
	jp loc_1339	; 148A
loc_148D:
	ld a,(0fe2fh)	; 148D
	or a	; 1490
	jp nz,loc_1339	; 1491
loc_1494:
	ld a,(0fc35h)	; 1494
	or a	; 1497
	jr nz,loc_14A2	; 1498
	ld a,(0fa88h)	; 149A
	or a	; 149D
	jr z,loc_14A8	; 149E
	jr loc_14B3	; 14A0
loc_14A2:
	ld a,(0fa89h)	; 14A2
	or a	; 14A5
	jr nz,loc_14B3	; 14A6
loc_14A8:
	push ix	; 14A8
	ld ix,0fc80h	; 14AA
	ld (ix+11),b	; 14AE
	pop ix	; 14B1
loc_14B3:
	ld a,d	; 14B3
	or a	; 14B4
	jp z,loc_15FE	; 14B5
	push de	; 14B8
	exx	; 14B9
	pop de	; 14BA
	exx	; 14BB
	ld a,(ix+8)	; 14BC
	or a	; 14BF
	jp z,loc_150C	; 14C0
	cp 001h	; 14C3
	jp z,loc_1550	; 14C5
	call loc_164A	; 14C8
	push hl	; 14CB
	ld a,(0fe3ch)	; 14CC
	call VoiceBank19_Get	; 14CF
	pop hl	; 14D2
	push iy	; 14D3
	ld iy,0fc80h	; 14D5
	exx	; 14D9
	ld a,(0fc35h)	; 14DA
	or a	; 14DD
	jr nz,loc_14E8	; 14DE
	ld a,(0fc31h)	; 14E0
	or a	; 14E3
	jr nz,loc_14F3	; 14E4
	jr loc_14EE	; 14E6
loc_14E8:
	ld a,(0fc32h)	; 14E8
	or a	; 14EB
	jr nz,loc_14F3	; 14EC
loc_14EE:
	push de	; 14EE
	call loc_07D2	; 14EF
	pop de	; 14F2
loc_14F3:
	ld a,d	; 14F3
	cp 005h	; 14F4
	jp z,loc_1593	; 14F6
	call loc_1E76	; 14F9
	ld a,(0fc37h)	; 14FC
	ld b,a	; 14FF
	call loc_1CE3	; 1500
	exx	; 1503
	call loc_05FB	; 1504
	pop iy	; 1507
	jp loc_1339	; 1509
loc_150C:
	ld hl,(0fe3ch)	; 150C
	call loc_1624	; 150F
	push hl	; 1512
	call VoiceBank19_Get	; 1513
	pop hl	; 1516
	push iy	; 1517
	ld iy,0fc80h	; 1519
	exx	; 151D
	ld a,(0fc35h)	; 151E
	or a	; 1521
	jr nz,loc_152C	; 1522
	ld a,(0fc31h)	; 1524
	or a	; 1527
	jr nz,loc_1537	; 1528
	jr loc_1532	; 152A
loc_152C:
	ld a,(0fc32h)	; 152C
	or a	; 152F
	jr nz,loc_1537	; 1530
loc_1532:
	push de	; 1532
	call loc_07D2	; 1533
	pop de	; 1536
loc_1537:
	ld a,d	; 1537
	cp 005h	; 1538
	jp z,loc_1593	; 153A
	call loc_1E76	; 153D
	ld a,(0fc37h)	; 1540
	ld b,a	; 1543
	call loc_1CE3	; 1544
	exx	; 1547
	call loc_05FB	; 1548
	pop iy	; 154B
	jp loc_1339	; 154D
loc_1550:
	ld a,e	; 1550
	call VoiceBank19_Get	; 1551
	ld l,(ix+10)	; 1554
	ld h,(ix+11)	; 1557
	push iy	; 155A
	ld iy,0fc80h	; 155C
	exx	; 1560
	ld a,(0fc35h)	; 1561
	or a	; 1564
	jr nz,loc_156F	; 1565
	ld a,(0fc31h)	; 1567
	or a	; 156A
	jr nz,loc_157A	; 156B
	jr loc_1575	; 156D
loc_156F:
	ld a,(0fc32h)	; 156F
	or a	; 1572
	jr nz,loc_157A	; 1573
loc_1575:
	push de	; 1575
	call loc_07D2	; 1576
	pop de	; 1579
loc_157A:
	ld a,d	; 157A
	cp 005h	; 157B
	jp z,loc_1593	; 157D
	call loc_1E76	; 1580
	ld a,(0fc37h)	; 1583
	ld b,a	; 1586
	call loc_1CE3	; 1587
	exx	; 158A
	call loc_05FB	; 158B
	pop iy	; 158E
	jp loc_1339	; 1590
loc_1593:
	exx	; 1593
	call loc_06C3	; 1594
	pop iy	; 1597
	jp loc_1339	; 1599
loc_159C:
	or a	; 159C
	jp z,loc_13EE	; 159D
	cp 005h	; 15A0
	jr nc,loc_15A7	; 15A2
	jp loc_12A7	; 15A4
loc_15A7:
	cp 008h	; 15A7
	jr nc,loc_15AE	; 15A9
	jp loc_133D	; 15AB
loc_15AE:
	cp 00eh	; 15AE
	jp z,loc_15EA	; 15B0
	push hl	; 15B3
	push ix	; 15B4
	sub 008h	; 15B6
	ld c,a	; 15B8
	call EffectSlot_Get	; 15B9
	jr c,loc_15C5	; 15BC
	xor a	; 15BE
	or (ix+0)	; 15BF
	jp nz,loc_15E6	; 15C2
loc_15C5:
	ld a,c	; 15C5
	ld hl,ChannelBits	; 15C6
	ld e,a	; 15C9
	ld d,000h	; 15CA
	add hl,de	; 15CC
	ld e,(hl)	; 15CD
	ld b,e	; 15CE
	ex af,af'	; 15CF
	ld a,080h	; 15D0
	or e	; 15D2
	ld d,000h	; 15D3
	ld e,a	; 15D5
	call Ym_WriteB	; 15D6
	ex af,af'	; 15D9
	ld e,b	; 15DA
	ld d,01ch	; 15DB
	call Ym_WriteA	; 15DD
	ld de,01c00h	; 15E0
	call Ym_WriteA	; 15E3
loc_15E6:
	pop ix	; 15E6
	pop hl	; 15E8
	ret	; 15E9
loc_15EA:
	ld a,(0fc38h)	; 15EA
	or a	; 15ED
	jr nz,loc_15F7	; 15EE
	ld a,(0fe2fh)	; 15F0
	or a	; 15F3
	ret nz	; 15F4
	jr loc_15FB	; 15F5
loc_15F7:
	ld a,(0fc35h)	; 15F7
	ret z	; 15FA
loc_15FB:
	push hl	; 15FB
	push ix	; 15FC
loc_15FE:
	push iy	; 15FE
	ld de,01100h	; 1600
	call Ym_WriteA	; 1603
	pop iy	; 1606
	pop ix	; 1608
	pop hl	; 160A
	ret	; 160B
loc_160C:
	push de	; 160C
	ld l,a	; 160D
	ld h,000h	; 160E
	add hl,hl	; 1610
	add hl,hl	; 1611
	add hl,hl	; 1612
	ld de,dat_5163	; 1613
	add hl,de	; 1616
	pop de	; 1617
	ret	; 1618
loc_1619:
	push de	; 1619
	ld e,a	; 161A
	ld d,000h	; 161B
	ld hl,VoiceNumbersOld	; 161D
	add hl,de	; 1620
	ld a,(hl)	; 1621
	pop de	; 1622
	ret	; 1623
loc_1624:
	ld a,e	; 1624
	ld c,e	; 1625
	and 0e0h	; 1626
	rrca	; 1628
	ld b,a	; 1629
	rrca	; 162A
	rrca	; 162B
	rrca	; 162C
	rrca	; 162D
	ld e,a	; 162E
	ld d,000h	; 162F
	add hl,de	; 1631
	ex af,af'	; 1632
	ld a,(hl)	; 1633
	ex af,af'	; 1634
	ld hl,dat_5213	; 1635
	ld a,c	; 1638
	and 00fh	; 1639
	or b	; 163B
	ld e,a	; 163C
	ld d,000h	; 163D
	add hl,de	; 163F
	add hl,de	; 1640
	ld e,(hl)	; 1641
	inc hl	; 1642
	ld h,(hl)	; 1643
	ld l,e	; 1644
	ex af,af'	; 1645
	ld c,a	; 1646
	ex af,af'	; 1647
	ld a,c	; 1648
	ret	; 1649
loc_164A:
	ld a,e	; 164A
	ld c,e	; 164B
	and 0e0h	; 164C
	sub 040h	; 164E
	rrca	; 1650
	and 070h	; 1651
	ld e,a	; 1653
	ld a,c	; 1654
	and 00fh	; 1655
	or e	; 1657
	ld e,a	; 1658
	ld d,000h	; 1659
	ld hl,dat_50DF	; 165B
	add hl,de	; 165E
	add hl,de	; 165F
	ld e,(hl)	; 1660
	inc hl	; 1661
	ld h,(hl)	; 1662
	ld l,e	; 1663
	ret	; 1664
loc_1665:
	ld de,Music45_Clear	; 1665
	call Ym_WriteA	; 1668
	ret	; 166B
	ld de,02700h	; 166C not referenced
	call Ym_WriteA	; 166F not referenced
	ret	; 1672 not referenced
	defb 011h,03ah,027h,0cdh,0a3h,029h,0c9h	; 1673
loc_167A:
	ld de,02735h	; 167A
	call Ym_WriteA	; 167D
	ret	; 1680
loc_1681:
	ld de,0271fh	; 1681
	call Ym_WriteA	; 1684
	ret	; 1687
loc_1688:
	ld de,0272fh	; 1688
	call Ym_WriteA	; 168B
	ret	; 168E
loc_168F:
	ret	; 168F
loc_1690:
	push bc	; 1690
	push de	; 1691
	push hl	; 1692
	pop hl	; 1693
	pop de	; 1694
	pop bc	; 1695
	ret	; 1696
; Fm_LoadPatch [C] A = instrument number in FmPatches
Fm_LoadPatch:
	push af	; 1697
	push ix	; 1698
	push hl	; 169A
	ld l,a	; 169B
	ld h,000h	; 169C
	add hl,hl	; 169E
	add hl,hl	; 169F
	push hl	; 16A0
	add hl,hl	; 16A1
	add hl,hl	; 16A2
	push hl	; 16A3
	add hl,hl	; 16A4
	pop de	; 16A5
	add hl,de	; 16A6
	pop de	; 16A7
	add hl,de	; 16A8
	ld de,FmPatches	; 16A9
	add hl,de	; 16AC
	push hl	; 16AD
	pop ix	; 16AE
	ld a,c	; 16B0
	cp 005h	; 16B1
	jp nc,loc_1815	; 16B3
	or a	; 16B6
	jp z,loc_1815	; 16B7
	cp 003h	; 16BA
	ld hl,0fadeh	; 16BC
	jr c,loc_16C6	; 16BF
	ld hl,0fb65h	; 16C1
	sub 002h	; 16C4
loc_16C6:
	ld e,a	; 16C6
	ld d,000h	; 16C7
	add hl,de	; 16C9
	push hl	; 16CA
	ld bc,00004h	; 16CB
	ld a,(ix+2)	; 16CE
	cp 004h	; 16D1
	call nc,loc_181A	; 16D3
	rrca	; 16D6
	rrca	; 16D7
	rrca	; 16D8
	rrca	; 16D9
	or (ix+6)	; 16DA
	ld (hl),a	; 16DD
	add hl,bc	; 16DE
	ld a,(ix+4)	; 16DF
	cp 004h	; 16E2
	call nc,loc_181A	; 16E4
	rrca	; 16E7
	rrca	; 16E8
	rrca	; 16E9
	rrca	; 16EA
	or (ix+8)	; 16EB
	ld (hl),a	; 16EE
	add hl,bc	; 16EF
	ld a,(ix+3)	; 16F0
	cp 004h	; 16F3
	call nc,loc_181A	; 16F5
	rrca	; 16F8
	rrca	; 16F9
	rrca	; 16FA
	rrca	; 16FB
	or (ix+7)	; 16FC
	ld (hl),a	; 16FF
	add hl,bc	; 1700
	ld a,(ix+5)	; 1701
	cp 004h	; 1704
	call nc,loc_181A	; 1706
	rrca	; 1709
	rrca	; 170A
	rrca	; 170B
	rrca	; 170C
	or (ix+9)	; 170D
	ld (hl),a	; 1710
	add hl,bc	; 1711
	push de	; 1712
	push hl	; 1713
	ld d,000h	; 1714
	ld e,(ix+1)	; 1716
	ld hl,dat_2A83	; 1719
	add hl,de	; 171C
	ld e,(hl)	; 171D
	pop hl	; 171E
	bit 0,e	; 171F
	jr nz,loc_1727	; 1721
	ld a,(ix+10)	; 1723
	ld (hl),a	; 1726
loc_1727:
	add hl,bc	; 1727
	bit 2,e	; 1728
	jr nz,loc_1730	; 172A
	ld a,(ix+12)	; 172C
	ld (hl),a	; 172F
loc_1730:
	add hl,bc	; 1730
	bit 1,e	; 1731
	jr nz,loc_1739	; 1733
	ld a,(ix+11)	; 1735
	ld (hl),a	; 1738
loc_1739:
	add hl,bc	; 1739
	bit 3,e	; 173A
	jr nz,loc_1742	; 173C
	ld a,(ix+13)	; 173E
	ld (hl),a	; 1741
loc_1742:
	add hl,bc	; 1742
	pop de	; 1743
	ld a,(ix+14)	; 1744
	rrca	; 1747
	rrca	; 1748
	or (ix+18)	; 1749
	ld (hl),a	; 174C
	add hl,bc	; 174D
	ld a,(ix+16)	; 174E
	rrca	; 1751
	rrca	; 1752
	or (ix+20)	; 1753
	ld (hl),a	; 1756
	add hl,bc	; 1757
	ld a,(ix+15)	; 1758
	rrca	; 175B
	rrca	; 175C
	or (ix+19)	; 175D
	ld (hl),a	; 1760
	add hl,bc	; 1761
	ld a,(ix+17)	; 1762
	rrca	; 1765
	rrca	; 1766
	or (ix+21)	; 1767
	ld (hl),a	; 176A
	add hl,bc	; 176B
	xor a	; 176C
	bit 0,(ix+51)	; 176D
	jr z,loc_1775	; 1771
	ld a,080h	; 1773
loc_1775:
	or (ix+22)	; 1775
	ld (hl),a	; 1778
	add hl,bc	; 1779
	xor a	; 177A
	bit 2,(ix+51)	; 177B
	jr z,loc_1783	; 177F
	ld a,080h	; 1781
loc_1783:
	or (ix+24)	; 1783
	ld (hl),a	; 1786
	add hl,bc	; 1787
	xor a	; 1788
	bit 1,(ix+51)	; 1789
	jr z,loc_1791	; 178D
	ld a,080h	; 178F
loc_1791:
	or (ix+23)	; 1791
	ld (hl),a	; 1794
	add hl,bc	; 1795
	xor a	; 1796
	bit 3,(ix+51)	; 1797
	jr z,loc_179F	; 179B
	ld a,080h	; 179D
loc_179F:
	or (ix+25)	; 179F
	ld (hl),a	; 17A2
	add hl,bc	; 17A3
	ld a,(ix+26)	; 17A4
	ld (hl),a	; 17A7
	add hl,bc	; 17A8
	ld a,(ix+28)	; 17A9
	ld (hl),a	; 17AC
	add hl,bc	; 17AD
	ld a,(ix+27)	; 17AE
	ld (hl),a	; 17B1
	add hl,bc	; 17B2
	ld a,(ix+29)	; 17B3
	ld (hl),a	; 17B6
	add hl,bc	; 17B7
	ld a,(ix+30)	; 17B8
	rrca	; 17BB
	rrca	; 17BC
	rrca	; 17BD
	rrca	; 17BE
	or (ix+34)	; 17BF
	ld (hl),a	; 17C2
	add hl,bc	; 17C3
	ld a,(ix+32)	; 17C4
	rrca	; 17C7
	rrca	; 17C8
	rrca	; 17C9
	rrca	; 17CA
	or (ix+36)	; 17CB
	ld (hl),a	; 17CE
	add hl,bc	; 17CF
	ld a,(ix+31)	; 17D0
	rrca	; 17D3
	rrca	; 17D4
	rrca	; 17D5
	rrca	; 17D6
	or (ix+35)	; 17D7
	ld (hl),a	; 17DA
	add hl,bc	; 17DB
	ld a,(ix+33)	; 17DC
	rrca	; 17DF
	rrca	; 17E0
	rrca	; 17E1
	rrca	; 17E2
	or (ix+37)	; 17E3
	ld (hl),a	; 17E6
	add hl,bc	; 17E7
	ld a,(ix+38)	; 17E8
	ld (hl),a	; 17EB
	add hl,bc	; 17EC
	ld a,(ix+40)	; 17ED
	ld (hl),a	; 17F0
	add hl,bc	; 17F1
	ld a,(ix+39)	; 17F2
	ld (hl),a	; 17F5
	add hl,bc	; 17F6
	ld a,(ix+41)	; 17F7
	ld (hl),a	; 17FA
	pop hl	; 17FB
	ld de,00080h	; 17FC
	add hl,de	; 17FF
	ld a,(ix+0)	; 1800
	rlca	; 1803
	rlca	; 1804
	rlca	; 1805
	or (ix+1)	; 1806
	ld (hl),a	; 1809
	add hl,bc	; 180A
	ld a,(hl)	; 180B
	and 0c0h	; 180C
	or (ix+50)	; 180E
	ld (hl),a	; 1811
	call loc_181F	; 1812
loc_1815:
	pop hl	; 1815
	pop ix	; 1816
	pop af	; 1818
	ret	; 1819
loc_181A:
	neg	; 181A
	or 004h	; 181C
	ret	; 181E
loc_181F:
	push iy	; 181F
	ld a,(0fe38h)	; 1821
	ld b,a	; 1824
	ld iy,0fc80h	; 1825
	ld de,00010h	; 1829
loc_182C:
	add iy,de	; 182C
	djnz loc_182C	; 182E
	ld a,(ix+42)	; 1830
	ld (iy+2),a	; 1833
	ld a,(ix+43)	; 1836
	ld (iy+3),a	; 1839
	ld a,(ix+44)	; 183C
	ld (iy+0),a	; 183F
	ld a,(ix+45)	; 1842
	ld (iy+1),a	; 1845
	ld (iy+8),000h	; 1848
	ld b,(ix+46)	; 184C
	ld e,(ix+47)	; 184F
	ld d,000h	; 1852
	call loc_1866	; 1854
	ld (iy+4),e	; 1857
	ld (iy+5),d	; 185A
	ld a,(ix+48)	; 185D
	ld (iy+15),a	; 1860
	pop iy	; 1863
	ret	; 1865
loc_1866:
	ld hl,00000h	; 1866
	ld a,b	; 1869
	or a	; 186A
	jp z,loc_1878	; 186B
	ld a,e	; 186E
	or a	; 186F
	call m,loc_187C	; 1870
loc_1873:
	add hl,de	; 1873
	djnz loc_1873	; 1874
	ex de,hl	; 1876
	ret	; 1877
loc_1878:
	ld de,00000h	; 1878
	ret	; 187B
loc_187C:
	ld d,0ffh	; 187C
	ret	; 187E
loc_187F:
	cp 005h	; 187F
	ret nc	; 1881
	or a	; 1882
	ret z	; 1883
	push hl	; 1884
	cp 003h	; 1885
	jr c,loc_188D	; 1887
	sub 002h	; 1889
	jr loc_18A2	; 188B
loc_188D:
	ld hl,0fadeh	; 188D
	ld e,a	; 1890
	ld d,000h	; 1891
	add hl,de	; 1893
	push hl	; 1894
	exx	; 1895
	pop hl	; 1896
	ld c,004h	; 1897
	ld b,a	; 1899
	exx	; 189A
	ld c,030h	; 189B
	add a,c	; 189D
	ld c,005h	; 189E
	jr loc_18B5	; 18A0
loc_18A2:
	ld hl,0fb65h	; 18A2
	ld e,a	; 18A5
	ld d,000h	; 18A6
	add hl,de	; 18A8
	push hl	; 18A9
	exx	; 18AA
	pop hl	; 18AB
	ld c,006h	; 18AC
	ld b,a	; 18AE
	exx	; 18AF
	ld c,030h	; 18B0
	add a,c	; 18B2
	ld c,007h	; 18B3
loc_18B5:
	ld b,007h	; 18B5
loc_18B7:
	push bc	; 18B7
	ld b,004h	; 18B8
loc_18BA:
	exx	; 18BA
	out (c),a	; 18BB
	rst 008h	; 18BD
	exx	; 18BE
	outi	; 18BF
	rst 010h	; 18C1
	inc hl	; 18C2
	inc hl	; 18C3
	inc hl	; 18C4
	add a,004h	; 18C5
	inc b	; 18C7
	djnz loc_18BA	; 18C8
	pop bc	; 18CA
	djnz loc_18B7	; 18CB
	exx	; 18CD
	ld de,00080h	; 18CE
	add hl,de	; 18D1
	ld a,0b0h	; 18D2
	add a,b	; 18D4
	out (c),a	; 18D5
	rst 008h	; 18D7
	ld a,(hl)	; 18D8
	exx	; 18D9
	out (c),a	; 18DA
	rst 010h	; 18DC
	exx	; 18DD
	inc hl	; 18DE
	inc hl	; 18DF
	inc hl	; 18E0
	inc hl	; 18E1
	ld a,0b4h	; 18E2
	add a,b	; 18E4
	out (c),a	; 18E5
	rst 008h	; 18E7
	ld a,(hl)	; 18E8
	exx	; 18E9
	out (c),a	; 18EA
	rst 010h	; 18EC
	pop hl	; 18ED
	ret	; 18EE
loc_18EF:
	push af	; 18EF
	ld b,(iy+2)	; 18F0
	ld a,(0fe34h)	; 18F3
	add a,b	; 18F6
	ld (0fe34h),a	; 18F7
	jr nc,loc_1907	; 18FA
	ld a,(0fe35h)	; 18FC
	add a,0ffh	; 18FF
	ld (0fe35h),a	; 1901
	call c,loc_1909	; 1904
loc_1907:
	pop af	; 1907
	ret	; 1908
loc_1909:
	ld a,(iy+0)	; 1909
	and 028h	; 190C
	cp 028h	; 190E
	jp z,loc_1A72	; 1910
	ld a,001h	; 1913
	add a,(iy+1)	; 1915
	ld (iy+1),a	; 1918
	ld a,03ch	; 191B
	cp (iy+1)	; 191D
	call c,loc_19C2	; 1920
	ld a,05ah	; 1923
	cp (iy+1)	; 1925
	call c,loc_19A7	; 1928
	push ix	; 192B
	ld ix,0fd28h	; 192D
	dec (ix+2)	; 1931
	call z,loc_199E	; 1934
	call m,loc_199E	; 1937
	ld ix,0fd38h	; 193A
	dec (ix+2)	; 193E
	call z,loc_199E	; 1941
	call m,loc_199E	; 1944
	ld ix,0fd48h	; 1947
	dec (ix+2)	; 194B
	call z,loc_199E	; 194E
	call m,loc_199E	; 1951
	ld ix,0fd58h	; 1954
	dec (ix+2)	; 1958
	call z,loc_199E	; 195B
	call m,loc_199E	; 195E
	ld ix,0fd68h	; 1961
	dec (ix+2)	; 1965
	call z,loc_199E	; 1968
	call m,loc_199E	; 196B
	ld ix,0fd78h	; 196E
	dec (ix+2)	; 1972
	call z,loc_199E	; 1975
	call m,loc_199E	; 1978
	pop ix	; 197B
	push ix	; 197D
	ld ix,0fd88h	; 197F
	ld a,(ix+2)	; 1983
	sub 005h	; 1986
	bit 7,a	; 1988
	call nz,loc_19C0	; 198A
	ld (ix+2),a	; 198D
	pop ix	; 1990
	ld a,(iy+7)	; 1992
	sub 006h	; 1995
	call c,loc_19B9	; 1997
	ld (iy+7),a	; 199A
	ret	; 199D
loc_199E:
	ld (ix+2),000h	; 199E
	ld (ix+1),000h	; 19A2
	ret	; 19A6
loc_19A7:
	ld (iy+1),07eh	; 19A7
	set 3,(iy+0)	; 19AB
	ret	; 19AF
	ld (iy+6),001h	; 19B0 not referenced
	set 4,(iy+0)	; 19B4 not referenced
	ret	; 19B8 not referenced
loc_19B9:
	ld a,000h	; 19B9
	set 5,(iy+0)	; 19BB
	ret	; 19BF
loc_19C0:
	xor a	; 19C0
	ret	; 19C1
loc_19C2:
	push hl	; 19C2
	xor a	; 19C3
	ld (0fd29h),a	; 19C4
	ld (0fd39h),a	; 19C7
	ld (0fd49h),a	; 19CA
	ld (0fd59h),a	; 19CD
	ld (0fd69h),a	; 19D0
	ld (0fd79h),a	; 19D3
	pop hl	; 19D6
	ret	; 19D7
loc_19D8:
	bit 0,(ix+1)	; 19D8
	ret z	; 19DC
	ld a,(iy+1)	; 19DD
	add a,(ix+2)	; 19E0
	add a,(ix+3)	; 19E3
	jr c,loc_19EC	; 19E6
	cp 07fh	; 19E8
	jr c,loc_19F2	; 19EA
loc_19EC:
	ld (ix+1),000h	; 19EC
	ld a,078h	; 19F0
loc_19F2:
	ld b,a	; 19F2
	ld a,(0fe38h)	; 19F3
	call loc_29B9	; 19F6
	ret	; 19F9
loc_19FA:
	bit 0,(ix+1)	; 19FA
	ret z	; 19FE
	ld a,(ix+2)	; 19FF
	sub (ix+3)	; 1A02
	jr nc,loc_1A09	; 1A05
	ld a,001h	; 1A07
loc_1A09:
	push af	; 1A09
	push ix	; 1A0A
	ld a,(0fe38h)	; 1A0C
	sub 008h	; 1A0F
	call EffectSlot_Get	; 1A11
	jr c,loc_1A21	; 1A14
	xor a	; 1A16
	or (ix+7)	; 1A17
	jr nz,loc_1A35	; 1A1A
	or (ix+0)	; 1A1C
	jr nz,loc_1A35	; 1A1F
loc_1A21:
	pop ix	; 1A21
	pop af	; 1A23
	ld b,a	; 1A24
	ld a,(ix+1)	; 1A25
	and 0c0h	; 1A28
	or b	; 1A2A
	ld b,a	; 1A2B
	ld a,(0fe38h)	; 1A2C
	sub 008h	; 1A2F
	call loc_2A52	; 1A31
	ret	; 1A34
loc_1A35:
	pop ix	; 1A35
	pop af	; 1A37
	ret	; 1A38
loc_1A39:
	bit 0,(ix+1)	; 1A39
	ret z	; 1A3D
	ld a,(iy+7)	; 1A3E
	bit 7,(ix+2)	; 1A41
	jr nz,loc_1A4E	; 1A45
	add a,(ix+2)	; 1A47
	jr c,loc_1A63	; 1A4A
	jr loc_1A54	; 1A4C
loc_1A4E:
	add a,(ix+2)	; 1A4E
	jp m,loc_1A63	; 1A51
loc_1A54:
	sub (ix+3)	; 1A54
	jr c,loc_1A63	; 1A57
	sub (ix+3)	; 1A59
	jr c,loc_1A63	; 1A5C
	sub (ix+3)	; 1A5E
	jr nc,loc_1A68	; 1A61
loc_1A63:
	ld (ix+1),000h	; 1A63
	xor a	; 1A67
loc_1A68:
	ld b,a	; 1A68
	ld a,(0fe2fh)	; 1A69
	or a	; 1A6C
	ret nz	; 1A6D
	call loc_2A6F	; 1A6E
	ret	; 1A71
loc_1A72:
	ld a,(iy+0)	; 1A72
	and 0c7h	; 1A75
	ld (iy+0),a	; 1A77
	xor a	; 1A7A
	ld (0fe23h),a	; 1A7B
	jp loc_27EA	; 1A7E
loc_1A81:
	cp 005h	; 1A81
	ret nc	; 1A83
	ld b,a	; 1A84
	dec a	; 1A85
	ld e,a	; 1A86
	ld d,000h	; 1A87
	ld hl,0fc3ah	; 1A89
	add hl,de	; 1A8C
	ld a,(hl)	; 1A8D
	or a	; 1A8E
	ret nz	; 1A8F
	ex af,af'	; 1A90
	ld a,b	; 1A91
	ex af,af'	; 1A92
	call loc_1C56	; 1A93
	ld e,(iy+4)	; 1A96
	ld d,(iy+5)	; 1A99
	ld hl,00000h	; 1A9C
	or a	; 1A9F
	sbc hl,de	; 1AA0
	ret z	; 1AA2
	bit 2,(iy+8)	; 1AA3
	ret nz	; 1AA7
	bit 4,(iy+8)	; 1AA8
	jr nz,loc_1ABE	; 1AAC
	bit 3,(iy+8)	; 1AAE
	jr nz,loc_1ABE	; 1AB2
	dec (iy+14)	; 1AB4
	ret nz	; 1AB7
	ld a,(iy+3)	; 1AB8
	ld (iy+14),a	; 1ABB
loc_1ABE:
	set 4,(iy+8)	; 1ABE
	res 0,(iy+8)	; 1AC2
	dec (iy+10)	; 1AC6
	ret nz	; 1AC9
	ld a,(iy+15)	; 1ACA
	ld (iy+10),a	; 1ACD
	ld hl,01be4h	; 1AD0
	push hl	; 1AD3
	ld c,(iy+0)	; 1AD4
	ld b,(iy+1)	; 1AD7
	ld a,d	; 1ADA
	or a	; 1ADB
	jp p,loc_1AEB	; 1ADC
	ld hl,00000h	; 1ADF
	or a	; 1AE2
	sbc hl,bc	; 1AE3
	ld c,l	; 1AE5
	ld b,h	; 1AE6
	set 0,(iy+8)	; 1AE7
loc_1AEB:
	ld l,(iy+6)	; 1AEB
	ld h,(iy+7)	; 1AEE
	ld a,(iy+2)	; 1AF1
	or a	; 1AF4
	jp z,loc_1B11	; 1AF5
	cp 001h	; 1AF8
	jp z,loc_1B28	; 1AFA
	cp 002h	; 1AFD
	jp z,loc_1B4B	; 1AFF
	cp 003h	; 1B02
	jp z,loc_1B82	; 1B04
	cp 004h	; 1B07
	jp z,loc_1B9E	; 1B09
	jp loc_1BBB	; 1B0C
loc_1B0F:
	ex de,hl	; 1B0F
	ret	; 1B10
loc_1B11:
	add hl,bc	; 1B11
	ld c,l	; 1B12
	ld b,h	; 1B13
	or a	; 1B14
	bit 0,(iy+8)	; 1B15
	call nz,loc_1B0F	; 1B19
	sbc hl,de	; 1B1C
	call p,loc_1BDC	; 1B1E
	ld (iy+6),c	; 1B21
	ld (iy+7),b	; 1B24
	ret	; 1B27
loc_1B28:
	bit 1,(iy+8)	; 1B28
	jr nz,loc_1B3E	; 1B2C
	call loc_1B51	; 1B2E
	bit 1,(iy+8)	; 1B31
	jr nz,loc_1B47	; 1B35
loc_1B37:
	ld c,(iy+4)	; 1B37
	ld b,(iy+5)	; 1B3A
	ret	; 1B3D
loc_1B3E:
	call loc_1B68	; 1B3E
	bit 1,(iy+8)	; 1B41
	jr z,loc_1B37	; 1B45
loc_1B47:
	ld bc,00000h	; 1B47
	ret	; 1B4A
loc_1B4B:
	bit 1,(iy+8)	; 1B4B
	jr nz,loc_1B68	; 1B4F
loc_1B51:
	add hl,bc	; 1B51
	ld c,l	; 1B52
	ld b,h	; 1B53
	or a	; 1B54
	bit 0,(iy+8)	; 1B55
	call nz,loc_1B0F	; 1B59
	sbc hl,de	; 1B5C
	call p,loc_1BD1	; 1B5E
	ld (iy+6),c	; 1B61
	ld (iy+7),b	; 1B64
	ret	; 1B67
loc_1B68:
	sbc hl,bc	; 1B68
	ld c,l	; 1B6A
	ld b,h	; 1B6B
	ld de,00000h	; 1B6C
	bit 0,(iy+8)	; 1B6F
	call nz,loc_1B0F	; 1B73
	sbc hl,de	; 1B76
	call m,loc_1BDC	; 1B78
	ld (iy+6),c	; 1B7B
	ld (iy+7),b	; 1B7E
	ret	; 1B81
loc_1B82:
	push de	; 1B82
	ld e,(iy+9)	; 1B83
	ld d,000h	; 1B86
	ld a,(de)	; 1B88
	inc e	; 1B89
	ld (iy+9),e	; 1B8A
	pop de	; 1B8D
	bit 1,a	; 1B8E
	jr nz,loc_1B9A	; 1B90
	bit 1,(iy+8)	; 1B92
	jr z,loc_1B51	; 1B96
	jr loc_1B68	; 1B98
loc_1B9A:
	ld bc,00000h	; 1B9A
	ret	; 1B9D
loc_1B9E:
	bit 1,(iy+8)	; 1B9E
	jr nz,loc_1BAE	; 1BA2
	call loc_1BD1	; 1BA4
	ld (iy+6),c	; 1BA7
	ld (iy+7),b	; 1BAA
	ret	; 1BAD
loc_1BAE:
	call loc_1B68	; 1BAE
	bit 1,(iy+8)	; 1BB1
	ret nz	; 1BB5
	set 2,(iy+8)	; 1BB6
	ret	; 1BBA
loc_1BBB:
	bit 1,(iy+8)	; 1BBB
	jr nz,loc_1BC4	; 1BBF
	jp loc_1B51	; 1BC1
loc_1BC4:
	call loc_1B68	; 1BC4
	bit 1,(iy+8)	; 1BC7
	ret nz	; 1BCB
	set 2,(iy+8)	; 1BCC
	ret	; 1BD0
loc_1BD1:
	set 1,(iy+8)	; 1BD1
	ld c,(iy+4)	; 1BD5
	ld b,(iy+5)	; 1BD8
	ret	; 1BDB
loc_1BDC:
	res 1,(iy+8)	; 1BDC
	ld bc,00000h	; 1BE0
	ret	; 1BE3
	ex af,af'	; 1BE4 not referenced
	ld d,a	; 1BE5 not referenced
	ex af,af'	; 1BE6 not referenced
	ld a,d	; 1BE7 not referenced
	call loc_1C13	; 1BE8 not referenced
	add hl,bc	; 1BEB not referenced
	ex af,af'	; 1BEC not referenced
	cp 003h	; 1BED not referenced
	jr nc,loc_1C01	; 1BEF not referenced
	ld e,0a4h	; 1BF1 not referenced
	add a,e	; 1BF3 not referenced
	ld d,a	; 1BF4 not referenced
	ld e,h	; 1BF5 not referenced
	call Ym_WriteA	; 1BF6 not referenced
	sub 004h	; 1BF9 not referenced
	ld d,a	; 1BFB not referenced
	ld e,l	; 1BFC not referenced
	call Ym_WriteA	; 1BFD not referenced
	ret	; 1C00 not referenced
loc_1C01:
	sub 002h	; 1C01 not referenced
	ld e,0a4h	; 1C03 not referenced
	add a,e	; 1C05 not referenced
	ld d,a	; 1C06 not referenced
	ld e,h	; 1C07 not referenced
	call Ym_WriteB	; 1C08 not referenced
	sub 004h	; 1C0B not referenced
	ld d,a	; 1C0D not referenced
	ld e,l	; 1C0E not referenced
	call Ym_WriteB	; 1C0F not referenced
	ret	; 1C12 not referenced
loc_1C13:
	ld hl,0fadeh	; 1C13 not referenced
	cp 003h	; 1C16 not referenced
	jr c,loc_1C1F	; 1C18 not referenced
	ld hl,0fb65h	; 1C1A not referenced
	sub 002h	; 1C1D not referenced
loc_1C1F:
	ld e,a	; 1C1F not referenced
	ld d,000h	; 1C20 not referenced
	add hl,de	; 1C22 not referenced
	ld e,070h	; 1C23 not referenced
	ld d,000h	; 1C25 not referenced
	add hl,de	; 1C27 not referenced
	ld e,(hl)	; 1C28 not referenced
	inc hl	; 1C29 not referenced
	inc hl	; 1C2A not referenced
	inc hl	; 1C2B not referenced
	inc hl	; 1C2C not referenced
	ld d,(hl)	; 1C2D not referenced
	ex de,hl	; 1C2E not referenced
	ret	; 1C2F not referenced
loc_1C30:
	push iy	; 1C30
	ld a,(0fe38h)	; 1C32
	ld b,a	; 1C35
	call loc_1C56	; 1C36
	ld a,(iy+3)	; 1C39
	or a	; 1C3C
	jr z,loc_1C4F	; 1C3D
	ld (iy+14),a	; 1C3F
	ld (iy+8),000h	; 1C42
	ld a,(iy+15)	; 1C46
	ld (iy+10),a	; 1C49
	pop iy	; 1C4C
	ret	; 1C4E
loc_1C4F:
	set 3,(iy+8)	; 1C4F
	pop iy	; 1C53
	ret	; 1C55
loc_1C56:
	ld iy,0fc80h	; 1C56
	ld de,00010h	; 1C5A
loc_1C5D:
	add iy,de	; 1C5D
	djnz loc_1C5D	; 1C5F
	ret	; 1C61
loc_1C62:
	ld a,(0fe2fh)	; 1C62
	or a	; 1C65
	jr nz,loc_1C6F	; 1C66
	ld a,(0fa88h)	; 1C68
	or a	; 1C6B
	ret z	; 1C6C
	jr loc_1C74	; 1C6D
loc_1C6F:
	ld a,(0fa89h)	; 1C6F
	or a	; 1C72
	ret z	; 1C73
loc_1C74:
	ld a,(0faa2h)	; 1C74
	or a	; 1C77
	ret nz	; 1C78
	ld a,(0fa9ch)	; 1C79
	or a	; 1C7C
	ret z	; 1C7D
	cp 002h	; 1C7E
	jr z,loc_1CAB	; 1C80
	ld a,(0faa3h)	; 1C82
	dec a	; 1C85
	ld (0faa3h),a	; 1C86
	ret nz	; 1C89
	ld a,(0fa9eh)	; 1C8A
	ld c,a	; 1C8D
	ld a,(0faa1h)	; 1C8E
	ld (0faa3h),a	; 1C91
	ld a,(0fa9fh)	; 1C94
	ld b,a	; 1C97
	ld a,(0faa0h)	; 1C98
	sub b	; 1C9B
	jr c,loc_1CD4	; 1C9C
	cp c	; 1C9E
	jr c,loc_1CD4	; 1C9F
	ld (0faa0h),a	; 1CA1
	ld d,01bh	; 1CA4
	ld e,a	; 1CA6
	call Ym_WriteA	; 1CA7
	ret	; 1CAA
loc_1CAB:
	ld a,(0faa3h)	; 1CAB
	dec a	; 1CAE
	ld (0faa3h),a	; 1CAF
	ret nz	; 1CB2
	ld a,(0fa9eh)	; 1CB3
	ld c,a	; 1CB6
	ld a,(0faa1h)	; 1CB7
	ld (0faa3h),a	; 1CBA
	ld a,(0fa9fh)	; 1CBD
	ld b,a	; 1CC0
	ld a,(0faa0h)	; 1CC1
	add a,b	; 1CC4
	jr c,loc_1CD4	; 1CC5
	cp c	; 1CC7
	jr nc,loc_1CD4	; 1CC8
	ld (0faa0h),a	; 1CCA
	ld d,01bh	; 1CCD
	ld e,a	; 1CCF
	call Ym_WriteA	; 1CD0
	ret	; 1CD3
loc_1CD4:
	ld a,(0fa9eh)	; 1CD4
	ld d,01bh	; 1CD7
	ld e,a	; 1CD9
	call Ym_WriteA	; 1CDA
	ld a,001h	; 1CDD
	ld (0faa2h),a	; 1CDF
	ret	; 1CE2
loc_1CE3:
	ld a,(0fc35h)	; 1CE3
	or a	; 1CE6
	jr nz,loc_1CF6	; 1CE7
	ld a,(0fe2fh)	; 1CE9
	or a	; 1CEC
	jr nz,loc_1CF6	; 1CED
	ld a,(0fa88h)	; 1CEF
	or a	; 1CF2
	ret z	; 1CF3
	jr loc_1CFB	; 1CF4
loc_1CF6:
	ld a,(0fa89h)	; 1CF6
	or a	; 1CF9
	ret z	; 1CFA
loc_1CFB:
	ld a,(0fa9ch)	; 1CFB
	or a	; 1CFE
	ret z	; 1CFF
	cp 002h	; 1D00
	jr z,loc_1D07	; 1D02
	ld a,b	; 1D04
	jr loc_1D10	; 1D05
loc_1D07:
	ld a,(0fa9dh)	; 1D07
	ld d,01bh	; 1D0A
	ld e,a	; 1D0C
	call Ym_WriteA	; 1D0D
loc_1D10:
	ld (0faa0h),a	; 1D10
	xor a	; 1D13
	ld (0faa2h),a	; 1D14
	ld a,(0faa1h)	; 1D17
	ld (0faa3h),a	; 1D1A
	ret	; 1D1D
loc_1D1E:
	ld a,(0fe2fh)	; 1D1E
	or a	; 1D21
	jr nz,loc_1D2B	; 1D22
	ld a,(0fc33h)	; 1D24
	or a	; 1D27
	ret z	; 1D28
	jr loc_1D30	; 1D29
loc_1D2B:
	ld a,(0fc34h)	; 1D2B
	or a	; 1D2E
	ret z	; 1D2F
loc_1D30:
	ld a,(0fa8eh)	; 1D30
	or a	; 1D33
	ret nz	; 1D34
	ld de,(0fa96h)	; 1D35
	ld hl,00000h	; 1D39
	or a	; 1D3C
	sbc hl,de	; 1D3D
	ret z	; 1D3F
	ld a,(0fa90h)	; 1D40
	or a	; 1D43
	jr z,loc_1D51	; 1D44
	ld a,(0fa91h)	; 1D46
	or a	; 1D49
	jr z,loc_1D51	; 1D4A
	dec a	; 1D4C
	ld (0fa91h),a	; 1D4D
	ret	; 1D50
loc_1D51:
	ld hl,(0fa8ch)	; 1D51
	ld de,(0fa8ah)	; 1D54
	add hl,de	; 1D58
	ld d,019h	; 1D59
	ld e,l	; 1D5B
	call Ym_WriteA	; 1D5C
	ld d,01ah	; 1D5F
	ld e,h	; 1D61
	call Ym_WriteA	; 1D62
	ld hl,(0fa8ch)	; 1D65
	ld bc,(0fa96h)	; 1D68
	xor a	; 1D6C
	ld (0fa99h),a	; 1D6D
	ld a,(0fa95h)	; 1D70
	or a	; 1D73
	jp p,loc_1D85	; 1D74
	push hl	; 1D77
	ld hl,00000h	; 1D78
	sbc hl,bc	; 1D7B
	ld c,l	; 1D7D
	ld b,h	; 1D7E
	ld a,001h	; 1D7F
	ld (0fa99h),a	; 1D81
	pop hl	; 1D84
loc_1D85:
	ld a,(0fa8fh)	; 1D85
	cp 000h	; 1D88
	jp z,loc_1DF3	; 1D8A
	cp 001h	; 1D8D
	jp z,loc_1E0B	; 1D8F
	cp 003h	; 1D92
	jp z,loc_1E2D	; 1D94
	cp 002h	; 1D97
	jp z,loc_1E45	; 1D99
	cp 004h	; 1D9C
	jp z,loc_1E57	; 1D9E
	cp 005h	; 1DA1
	jp z,loc_1DAE	; 1DA3
	ld a,(0fa98h)	; 1DA6
	or a	; 1DA9
	ret nz	; 1DAA
	jp loc_1DB4	; 1DAB
loc_1DAE:
	ld a,(0fa98h)	; 1DAE
	or a	; 1DB1
	jr nz,loc_1DCC	; 1DB2
loc_1DB4:
	add hl,bc	; 1DB4
	ld c,l	; 1DB5
	ld b,h	; 1DB6
	ld de,(0fa94h)	; 1DB7
	ld a,(0fa99h)	; 1DBB
	or a	; 1DBE
	call nz,loc_1B0F	; 1DBF
	sbc hl,de	; 1DC2
	call p,loc_1E6C	; 1DC4
	ld (0fa8ch),bc	; 1DC7
	ret	; 1DCB
loc_1DCC:
	sbc hl,bc	; 1DCC
	ld c,l	; 1DCE
	ld b,h	; 1DCF
	ld de,(0fa92h)	; 1DD0
	ld a,(0fa99h)	; 1DD4
	or a	; 1DD7
	call nz,loc_1B0F	; 1DD8
	sbc hl,de	; 1DDB
	jp m,loc_1DE5	; 1DDD
	ld (0fa8ch),bc	; 1DE0
	ret	; 1DE4
loc_1DE5:
	ld a,001h	; 1DE5
	ld (0fa8eh),a	; 1DE7
	ld de,(0fa92h)	; 1DEA
	ld (0fa8ch),de	; 1DEE
	ret	; 1DF2
loc_1DF3:
	add hl,bc	; 1DF3
	ld c,l	; 1DF4
	ld b,h	; 1DF5
	ld de,(0fa94h)	; 1DF6
	ld a,(0fa99h)	; 1DFA
	or a	; 1DFD
	call nz,loc_1B0F	; 1DFE
	sbc hl,de	; 1E01
	call p,loc_1E6C	; 1E03
	ld (0fa8ch),bc	; 1E06
	ret	; 1E0A
loc_1E0B:
	ld a,(0fa98h)	; 1E0B
	or a	; 1E0E
	jr nz,loc_1E14	; 1E0F
	jp loc_1DB4	; 1E11
loc_1E14:
	sbc hl,bc	; 1E14
	ld c,l	; 1E16
	ld b,h	; 1E17
	ld de,(0fa92h)	; 1E18
	ld a,(0fa99h)	; 1E1C
	or a	; 1E1F
	call nz,loc_1B0F	; 1E20
	sbc hl,de	; 1E23
	jp m,loc_1E63	; 1E25
	ld (0fa8ch),bc	; 1E28
	ret	; 1E2C
loc_1E2D:
	push de	; 1E2D
	ld de,(0fa9ah)	; 1E2E
	ld a,(de)	; 1E32
	inc e	; 1E33
	ld (0fa9ah),de	; 1E34
	pop de	; 1E38
	bit 1,a	; 1E39
	ret nz	; 1E3B
	ld a,(0fa98h)	; 1E3C
	or a	; 1E3F
	jp z,loc_1DB4	; 1E40
	jr loc_1E14	; 1E43
loc_1E45:
	ld a,(0fa98h)	; 1E45
	or a	; 1E48
	jr nz,loc_1DCC	; 1E49
	ld a,001h	; 1E4B
	ld (0fa98h),a	; 1E4D
	ld hl,(0fa94h)	; 1E50
	ld (0fa8ch),hl	; 1E53
	ret	; 1E56
loc_1E57:
	ld a,(0fa98h)	; 1E57
	or a	; 1E5A
	jr nz,loc_1E60	; 1E5B
	jp loc_1DB4	; 1E5D
loc_1E60:
	jp loc_1DE5	; 1E60
loc_1E63:
	xor a	; 1E63
	ld (0fa98h),a	; 1E64
	ld bc,(0fa92h)	; 1E67
	ret	; 1E6B
loc_1E6C:
	ld a,001h	; 1E6C
	ld (0fa98h),a	; 1E6E
	ld bc,(0fa94h)	; 1E71
	ret	; 1E75
loc_1E76:
	ld a,(0fa90h)	; 1E76
	or a	; 1E79
	ret z	; 1E7A
	dec a	; 1E7B
	ld (0fa91h),a	; 1E7C
	ld hl,00000h	; 1E7F
	ld (0fa8ch),hl	; 1E82
	xor a	; 1E85
	ld (0fa98h),a	; 1E86
	ld (0fa8eh),a	; 1E89
	ret	; 1E8C
loc_1E8D:
	ld a,(0fe2fh)	; 1E8D
	or a	; 1E90
	ret nz	; 1E91
	ld a,(0fe1dh)	; 1E92
	or a	; 1E95
	ret z	; 1E96
	ld a,(0fe1eh)	; 1E97
	ld b,a	; 1E9A
	ld a,(0fe1fh)	; 1E9B
	sub b	; 1E9E
	jr c,loc_1EB1	; 1E9F
	ld (0fe1fh),a	; 1EA1
	push hl	; 1EA4
	ld hl,0fc8bh	; 1EA5
	ld (hl),a	; 1EA8
	pop hl	; 1EA9
	ld d,01bh	; 1EAA
	ld e,a	; 1EAC
	call Ym_WriteA	; 1EAD
	ret	; 1EB0
loc_1EB1:
	ld de,01b00h	; 1EB1
	call Ym_WriteA	; 1EB4
	xor a	; 1EB7
	ld (0fe1fh),a	; 1EB8
	push hl	; 1EBB
	ld hl,0fc8bh	; 1EBC
	ld (hl),a	; 1EBF
	pop hl	; 1EC0
	ret	; 1EC1
loc_1EC2:
	ld e,a	; 1EC2
	ld d,000h	; 1EC3
	ld hl,01edeh	; 1EC5
	add hl,de	; 1EC8
	ld c,(hl)	; 1EC9
	ld a,b	; 1ECA
	add a,c	; 1ECB
	or a	; 1ECC
	jp m,loc_1ED5	; 1ECD
	ld e,a	; 1ED0
	ld d,000h	; 1ED1
	jr loc_1ED8	; 1ED3
loc_1ED5:
	ld e,a	; 1ED5
	ld d,0ffh	; 1ED6
loc_1ED8:
	ld hl,01f06h	; 1ED8
	add hl,de	; 1EDB
	ld e,(hl)	; 1EDC
	ret	; 1EDD
	defb 007h,001h,003h,000h,006h,008h,00ah,000h,000h,000h,009h,00bh,000h,002h,004h,005h	; 1EDE
	defb 0ach,0c1h,0cdh,0c2h,0ceh,0cfh,0c4h,0c0h,0c5h,0cah,0c6h,0cbh,0cch,0e1h,0edh,0e2h	; 1EEE
	defb 0eeh,0efh,0e4h,0e0h,0e5h,0eah,0e6h,0ebh,00ch,001h,00dh,002h,00eh,00fh,004h,000h	; 1EFE
	defb 005h,00ah,006h,00bh,02ch,021h,02dh,022h,02eh,02fh,024h,020h,025h,02ah,026h,02bh	; 1F0E
loc_1F1E:
	push af	; 1F1E
	push bc	; 1F1F
	push de	; 1F20
	push hl	; 1F21
	push ix	; 1F22
	push iy	; 1F24
	ld a,0ffh	; 1F26
	ld (0fe2dh),a	; 1F28
	ld (0fe2eh),a	; 1F2B
	ld (0fe20h),sp	; 1F2E
	in a,(006h)	; 1F32
	ld (0fe33h),a	; 1F34
	bit 7,a	; 1F37
	call nz,AdpcmB_End	; 1F39
	ld b,005h	; 1F3C
	ld a,(0fe33h)	; 1F3E
	bit 5,a	; 1F41
	call nz,loc_02D0	; 1F43
	ld b,004h	; 1F46
	ld a,(0fe33h)	; 1F48
	bit 4,a	; 1F4B
	call nz,loc_02D0	; 1F4D
	ld b,003h	; 1F50
	ld a,(0fe33h)	; 1F52
	bit 3,a	; 1F55
	call nz,loc_02D0	; 1F57
	ld b,002h	; 1F5A
	ld a,(0fe33h)	; 1F5C
	bit 2,a	; 1F5F
	call nz,loc_02D0	; 1F61
	ld b,001h	; 1F64
	ld a,(0fe33h)	; 1F66
	bit 1,a	; 1F69
	call nz,loc_02D0	; 1F6B
	ld b,000h	; 1F6E
	ld a,(0fe33h)	; 1F70
	bit 0,a	; 1F73
	call nz,loc_02D0	; 1F75
	in a,(004h)	; 1F78
	ld (0fe32h),a	; 1F7A
	bit 1,a	; 1F7D
	jp nz,loc_2036	; 1F7F
	bit 0,a	; 1F82
	jr nz,loc_1F86	; 1F84
loc_1F86:
	xor a	; 1F86
	ld (0fe2dh),a	; 1F87
	ld a,001h	; 1F8A
	ld (0fc38h),a	; 1F8C
	call loc_11F5	; 1F8F
	call loc_1D1E	; 1F92
	call loc_1C62	; 1F95
	call loc_1E8D	; 1F98
	ld a,001h	; 1F9B
	call loc_1A81	; 1F9D
	ld a,002h	; 1FA0
	call loc_1A81	; 1FA2
	ld a,003h	; 1FA5
	call loc_1A81	; 1FA7
	ld a,004h	; 1FAA
	call loc_1A81	; 1FAC
	ld a,(0fe18h)	; 1FAF
	or a	; 1FB2
	jp z,loc_1FE6	; 1FB3
	ld a,005h	; 1FB6
	ld (0fe38h),a	; 1FB8
	ld ix,0fd98h	; 1FBB
	call loc_2127	; 1FBF
	ld a,006h	; 1FC2
	ld (0fe38h),a	; 1FC4
	ld ix,0fda8h	; 1FC7
	call loc_2127	; 1FCB
	ld a,007h	; 1FCE
	ld (0fe38h),a	; 1FD0
	ld ix,0fdb8h	; 1FD3
	call loc_2127	; 1FD7
	ld a,000h	; 1FDA
	ld (0fe38h),a	; 1FDC
	ld ix,0fdc8h	; 1FDF
	call loc_2127	; 1FE3
loc_1FE6:
	ld a,(0fbf3h)	; 1FE6
	or a	; 1FE9
	jr z,loc_1FF8	; 1FEA
	ld a,00bh	; 1FEC
	ld (0fe38h),a	; 1FEE
	ld ix,0fde8h	; 1FF1
	call loc_2127	; 1FF5
loc_1FF8:
	ld a,(0fbfch)	; 1FF8
	or a	; 1FFB
	jr z,loc_200A	; 1FFC
	ld a,00ch	; 1FFE
	ld (0fe38h),a	; 2000
	ld ix,0fdf8h	; 2003
	call loc_2127	; 2007
loc_200A:
	ld a,(0fc05h)	; 200A
	or a	; 200D
	jr z,loc_201C	; 200E
	ld a,00dh	; 2010
	ld (0fe38h),a	; 2012
	ld ix,0fe08h	; 2015
	call loc_2127	; 2019
loc_201C:
	ld a,(0fc35h)	; 201C
	or a	; 201F
	jp z,loc_22BC	; 2020
	ld iy,0fac6h	; 2023
	ld a,00eh	; 2027
	ld (0fe38h),a	; 2029
	ld ix,0fdd8h	; 202C
	call loc_2127	; 2030
	jp loc_22BC	; 2033
loc_2036:
	xor a	; 2036
	ld (0fe2eh),a	; 2037
	ld (0fc38h),a	; 203A
	ld a,(0fe29h)	; 203D
	or a	; 2040
	jp z,loc_22BC	; 2041
	ld ix,0fce8h	; 2044
	ld iy,0fabeh	; 2048
	ld a,(0fe23h)	; 204C
	or a	; 204F
	call nz,loc_18EF	; 2050
	ld a,001h	; 2053
	ld (0fe38h),a	; 2055
	ld ix,0fce8h	; 2058
	call loc_2127	; 205C
	ld a,(0fe23h)	; 205F
	or a	; 2062
	call nz,loc_19D8	; 2063
	ld a,002h	; 2066
	ld (0fe38h),a	; 2068
	ld ix,0fcf8h	; 206B
	call loc_2127	; 206F
	ld a,(0fe23h)	; 2072
	or a	; 2075
	call nz,loc_19D8	; 2076
	ld a,003h	; 2079
	ld (0fe38h),a	; 207B
	ld ix,0fd08h	; 207E
	call loc_2127	; 2082
	ld a,(0fe23h)	; 2085
	or a	; 2088
	call nz,loc_19D8	; 2089
	ld a,004h	; 208C
	ld (0fe38h),a	; 208E
	ld ix,0fd18h	; 2091
	call loc_2127	; 2095
	ld a,(0fe23h)	; 2098
	or a	; 209B
	call nz,loc_19D8	; 209C
	ld a,008h	; 209F
	ld (0fe38h),a	; 20A1
	ld ix,0fd28h	; 20A4
	call loc_2127	; 20A8
	ld a,(0fe23h)	; 20AB
	or a	; 20AE
	call nz,loc_19FA	; 20AF
	ld a,009h	; 20B2
	ld (0fe38h),a	; 20B4
	ld ix,0fd38h	; 20B7
	call loc_2127	; 20BB
	ld a,(0fe23h)	; 20BE
	or a	; 20C1
	call nz,loc_19FA	; 20C2
	ld a,00ah	; 20C5
	ld (0fe38h),a	; 20C7
	ld ix,0fd48h	; 20CA
	call loc_2127	; 20CE
	ld a,(0fe23h)	; 20D1
	or a	; 20D4
	call nz,loc_19FA	; 20D5
	ld a,00bh	; 20D8
	ld (0fe38h),a	; 20DA
	ld ix,0fd58h	; 20DD
	call loc_2127	; 20E1
	ld a,(0fe23h)	; 20E4
	or a	; 20E7
	call nz,loc_19FA	; 20E8
	ld a,00ch	; 20EB
	ld (0fe38h),a	; 20ED
	ld ix,0fd68h	; 20F0
	call loc_2127	; 20F4
	ld a,(0fe23h)	; 20F7
	or a	; 20FA
	call nz,loc_19FA	; 20FB
	ld a,00dh	; 20FE
	ld (0fe38h),a	; 2100
	ld ix,0fd78h	; 2103
	call loc_2127	; 2107
	ld a,(0fe23h)	; 210A
	or a	; 210D
	call nz,loc_19FA	; 210E
	ld a,00eh	; 2111
	ld (0fe38h),a	; 2113
	ld ix,0fd88h	; 2116
	call loc_2127	; 211A
	ld a,(0fe23h)	; 211D
	or a	; 2120
	call nz,loc_1A39	; 2121
	jp loc_22BC	; 2124
loc_2127:
	bit 0,(ix+1)	; 2127
	ret z	; 212B
	bit 0,(ix+0)	; 212C
	jp z,loc_213F	; 2130
	nop	; 2133
	bit 1,(ix+0)	; 2134
	jp nz,loc_2264	; 2138
	jp loc_2280	; 213B
	defb 0c9h	; 213E
loc_213F:
	ld a,(ix+0)	; 213F
	and 008h	; 2142
	ld b,0f3h	; 2144
	or b	; 2146
	ld (ix+0),a	; 2147
	ld l,(ix+9)	; 214A
	ld h,(ix+10)	; 214D
	call Track_ReadByte	; 2150
	ld (ix+9),l	; 2153
	ld (ix+10),h	; 2156
	ld a,(0fe38h)	; 2159
	or a	; 215C
	jp z,loc_21AA	; 215D
	cp 008h	; 2160
	jp nc,loc_21B7	; 2162
	call loc_224C	; 2165
	ld a,(0fe38h)	; 2168
	cp 005h	; 216B
	jr nc,loc_219C	; 216D
	ld a,(iy+1)	; 216F
	add a,(ix+2)	; 2172
	add a,(ix+3)	; 2175
	jr c,loc_217E	; 2178
	cp 07fh	; 217A
	jr c,loc_2180	; 217C
loc_217E:
	ld a,07fh	; 217E
loc_2180:
	ld b,a	; 2180
	ld a,(0fe38h)	; 2181
	call loc_29B9	; 2184
	bit 3,(ix+0)	; 2187
	jr nz,loc_2198	; 218B
	push af	; 218D
	push bc	; 218E
	push de	; 218F
	ld d,000h	; 2190
	call loc_159C	; 2192
	pop de	; 2195
	pop bc	; 2196
	pop af	; 2197
loc_2198:
	call loc_12A7	; 2198
	ret	; 219B
loc_219C:
	ld a,(ix+3)	; 219C
	ld b,a	; 219F
	ld a,(0fe38h)	; 21A0
	call loc_2A45	; 21A3
	call loc_133D	; 21A6
	ret	; 21A9
loc_21AA:
	ld a,(ix+0)	; 21AA
	and 0f0h	; 21AD
	ld d,a	; 21AF
	ld e,(ix+13)	; 21B0
	call loc_13CE	; 21B3
	ret	; 21B6
loc_21B7:
	cp 00eh	; 21B7
	jp z,loc_21DD	; 21B9
	ld a,(ix+0)	; 21BC
	and 0f0h	; 21BF
	ld d,a	; 21C1
	ld e,(ix+13)	; 21C2
	ld a,(ix+2)	; 21C5
	sub (ix+3)	; 21C8
	jr nc,loc_21CE	; 21CB
	xor a	; 21CD
loc_21CE:
	ld b,a	; 21CE
	ld a,(ix+1)	; 21CF
	and 0c0h	; 21D2
	or b	; 21D4
	ld b,a	; 21D5
	ld a,(0fe38h)	; 21D6
	call loc_1423	; 21D9
	ret	; 21DC
loc_21DD:
	ld a,(ix+8)	; 21DD
	cp 001h	; 21E0
	jr nz,loc_21F4	; 21E2
	ld a,(ix+0)	; 21E4
	and 0f0h	; 21E7
	ld d,a	; 21E9
	ld a,(ix+6)	; 21EA
	ld e,(ix+13)	; 21ED
	or e	; 21F0
	ld e,a	; 21F1
	jr loc_21F7	; 21F2
loc_21F4:
	call loc_224C	; 21F4
loc_21F7:
	ld a,(iy+7)	; 21F7
	add a,(ix+2)	; 21FA
	sub (ix+3)	; 21FD
	jr c,loc_220C	; 2200
	sub (ix+3)	; 2202
	jr c,loc_220C	; 2205
	sub (ix+3)	; 2207
	jr nc,loc_220D	; 220A
loc_220C:
	xor a	; 220C
loc_220D:
	ld b,a	; 220D
	ld a,(0fe1dh)	; 220E
	or a	; 2211
	jr z,loc_2218	; 2212
	ld a,b	; 2214
	ld (0fe1fh),a	; 2215
loc_2218:
	ld a,(0fe38h)	; 2218
	bit 2,(ix+0)	; 221B
	jr nz,loc_2227	; 221F
	bit 3,(ix+0)	; 2221
	jr nz,loc_223B	; 2225
loc_2227:
	call loc_1477	; 2227
	bit 2,(ix+0)	; 222A
	ret nz	; 222E
	ld d,011h	; 222F
	ld a,(ix+1)	; 2231
	and 0c0h	; 2234
	ld e,a	; 2236
	call Ym_WriteA	; 2237
	ret	; 223A
loc_223B:
	ld d,005h	; 223B
	call loc_1477	; 223D
	ld d,011h	; 2240
	ld a,(ix+1)	; 2242
	and 0c0h	; 2245
	ld e,a	; 2247
	call Ym_WriteA	; 2248
	ret	; 224B
loc_224C:
	ld a,(ix+6)	; 224C
	ld b,(ix+7)	; 224F
	call loc_1EC2	; 2252
	ld a,(ix+0)	; 2255
	and 0f0h	; 2258
	ld d,a	; 225A
	ld a,(ix+14)	; 225B
	add a,(ix+13)	; 225E
	add a,e	; 2261
	ld e,a	; 2262
	ret	; 2263
loc_2264:
	dec (ix+4)	; 2264
	ret nz	; 2267
	res 1,(ix+0)	; 2268
	ld a,(ix+5)	; 226C
	or a	; 226F
	jr z,loc_2284	; 2270
	bit 3,(ix+0)	; 2272
	ret nz	; 2276
	ld a,(0fe38h)	; 2277
	ld d,000h	; 227A
	call loc_159C	; 227C
	ret	; 227F
loc_2280:
	dec (ix+5)	; 2280
	ret nz	; 2283
loc_2284:
	res 0,(ix+0)	; 2284
	bit 3,(ix+0)	; 2288
	jp nz,loc_213F	; 228C
	ld a,(0fe38h)	; 228F
	cp 005h	; 2292
	jp c,loc_22B5	; 2294
loc_2297:
	cp 00eh	; 2297
	jp z,loc_213F	; 2299
	cp 008h	; 229C
	jr nc,loc_22A8	; 229E
	ld d,000h	; 22A0
	call loc_159C	; 22A2
	jp loc_213F	; 22A5
loc_22A8:
	cp 00eh	; 22A8
	jp c,loc_213F	; 22AA
	ld d,000h	; 22AD
	call loc_159C	; 22AF
	jp loc_213F	; 22B2
loc_22B5:
	cp 001h	; 22B5
	jr c,loc_2297	; 22B7
	jp loc_213F	; 22B9
loc_22BC:
	ld a,(0fe2eh)	; 22BC
	or a	; 22BF
	jp nz,loc_22C9	; 22C0
	call loc_1688	; 22C3
	jp loc_22CC	; 22C6
loc_22C9:
	call loc_1681	; 22C9
loc_22CC:
	pop iy	; 22CC
	pop ix	; 22CE
	pop hl	; 22D0
	pop de	; 22D1
	pop bc	; 22D2
	pop af	; 22D3
	ei	; 22D4
	ret	; 22D5
; Track_ReadByte [C] reads the next byte of a track: length and note
Track_ReadByte:
	ld a,(0fe38h)	; 22D6
	ld b,a	; 22D9
	ex af,af'	; 22DA
	ld a,b	; 22DB
	ex af,af'	; 22DC
	ld a,(hl)	; 22DD
	or a	; 22DE
	jp z,loc_235F	; 22DF
	cp 031h	; 22E2
	jp c,loc_2363	; 22E4
	cp 060h	; 22E7
	jp c,loc_23DA	; 22E9
	bit 7,a	; 22EC
	jp nz,loc_22F4	; 22EE
	jp Track_ReadByte	; 22F1
loc_22F4:
	sub 080h	; 22F4
	ex af,af'	; 22F6
	ld c,a	; 22F7
	ex af,af'	; 22F8
	call Fm_LoadPatch	; 22F9
	ld a,(0fe38h)	; 22FC
	call loc_187F	; 22FF
	inc hl	; 2302
	bit 7,(hl)	; 2303
	call nz,loc_2315	; 2305
	bit 7,(hl)	; 2308
	call nz,loc_2345	; 230A
	bit 7,(hl)	; 230D
	call nz,loc_233D	; 230F
	jp Track_ReadByte	; 2312
loc_2315:
	ld a,(0fe38h)	; 2315
	cp 008h	; 2318
	jr nc,loc_2324	; 231A
	ld a,(hl)	; 231C
	sub 088h	; 231D
	ld (ix+2),a	; 231F
	inc hl	; 2322
	ret	; 2323
loc_2324:
	cp 00eh	; 2324
	jr z,loc_2335	; 2326
	ld a,(0fe23h)	; 2328
	or a	; 232B
	ret nz	; 232C
	ld a,(hl)	; 232D
	sub 080h	; 232E
	ld (ix+2),a	; 2330
	inc hl	; 2333
	ret	; 2334
loc_2335:
	ld a,(hl)	; 2335
	sub 0b8h	; 2336
	ld (ix+2),a	; 2338
	inc hl	; 233B
	ret	; 233C
loc_233D:
	ld a,(hl)	; 233D
	sub 0b8h	; 233E
	ld (ix+15),a	; 2340
	inc hl	; 2343
	ret	; 2344
loc_2345:
	ld a,(hl)	; 2345
	and 00fh	; 2346
	bit 0,a	; 2348
	jr z,loc_2352	; 234A
	and 00eh	; 234C
	neg	; 234E
	jr loc_2354	; 2350
loc_2352:
	and 00eh	; 2352
loc_2354:
	rrca	; 2354
	rrca	; 2355
	rrca	; 2356
	rrca	; 2357
	and 0f0h	; 2358
	ld (ix+14),a	; 235A
	inc hl	; 235D
	ret	; 235E
loc_235F:
	inc hl	; 235F
	ld a,(hl)	; 2360
	jr loc_2363	; 2361
loc_2363:
	ex af,af'	; 2363
	ld a,(0fe38h)	; 2364
	ex af,af'	; 2367
	call Track_SetLength	; 2368
	ld (ix+4),b	; 236B
	ld (ix+5),a	; 236E
	inc hl	; 2371
	ld a,(hl)	; 2372
	bit 6,a	; 2373
	jr nz,loc_23C2	; 2375
	bit 7,a	; 2377
	jr z,loc_2381	; 2379
	res 3,(ix+0)	; 237B
	jr loc_2385	; 237F
loc_2381:
	set 3,(ix+0)	; 2381
loc_2385:
	ld a,(0fe38h)	; 2385
	cp 00eh	; 2388
	jr nz,loc_2399	; 238A
	xor a	; 238C
	ld (0fe1dh),a	; 238D
	bit 5,(hl)	; 2390
	jr z,loc_2399	; 2392
	ld a,0ffh	; 2394
	ld (0fe1dh),a	; 2396
loc_2399:
	ld a,(hl)	; 2399
	and 01fh	; 239A
	ld (ix+3),a	; 239C
	inc hl	; 239F
	ld a,(0fe38h)	; 23A0
	or a	; 23A3
	jr z,loc_23B8	; 23A4
	cp 008h	; 23A6
	jr nc,loc_23B8	; 23A8
loc_23AA:
	ld a,(hl)	; 23AA
	and 00fh	; 23AB
	ld (ix+6),a	; 23AD
	ld a,(hl)	; 23B0
	and 0f0h	; 23B1
	ld (ix+13),a	; 23B3
	inc hl	; 23B6
	ret	; 23B7
loc_23B8:
	cp 00eh	; 23B8
	jr z,loc_23AA	; 23BA
	ld a,(hl)	; 23BC
	ld (ix+13),a	; 23BD
	inc hl	; 23C0
	ret	; 23C1
loc_23C2:
	ld a,(0fe38h)	; 23C2
	cp 00eh	; 23C5
	jr nz,loc_23CD	; 23C7
	xor a	; 23C9
	ld (0fe1dh),a	; 23CA
loc_23CD:
	ld a,00fh	; 23CD
	and (ix+0)	; 23CF
	or 004h	; 23D2
	ld (ix+0),a	; 23D4
	inc hl	; 23D7
	inc hl	; 23D8
	ret	; 23D9
loc_23DA:
	sub 030h	; 23DA
	inc hl	; 23DC
	exx	; 23DD
	ld hl,Track_ReadByte	; 23DE
	push hl	; 23E1
	ld e,a	; 23E2
	add a,a	; 23E3
	add a,e	; 23E4
	ld e,a	; 23E5
	ld d,000h	; 23E6
	ld hl,MusicOpcodeTable	; 23E8
	add hl,de	; 23EB
	jp (hl)	; 23EC
; MusicOpcodeTable [C] 48 jp instructions: bytes $30 to $5F of the music data
MusicOpcodeTable:
	jp loc_247D	; 23ED
	jp Music31_Repeat	; 23F0
	jp Music31_Repeat	; 23F3
	jp Music33_Tempo	; 23F6
	jp Music34_RepeatEnd	; 23F9
	jp Music35_Call	; 23FC
	jp Music36_Return	; 23FF
	jp Music37_TimerA	; 2402
	jp Music34_RepeatEnd	; 2405
	jp Music39_Jump	; 2408
	jp Music3A_Transpose	; 240B
	jp Music3B_Effect	; 240E
	jp loc_247D	; 2411
	jp Music3D_Gate	; 2414
	jp loc_247D	; 2417
	jp Music3F_Fade	; 241A
	jp Music40_End	; 241D
	jp Music41_Halt	; 2420
	jp Music42_Restart	; 2423
	jp Music43_VoiceB	; 2426
	jp Music44_Side	; 2429
	jp Music45_Clear	; 242C
	jp Music46_SampleB	; 242F
	jp Music47_NextTune	; 2432
	jp loc_247D	; 2435
	jp loc_247D	; 2438
	jp loc_247D	; 243B
	jp Music4B_VibratoB	; 243E
	jp Music4C_VibratoBOn	; 2441
	jp loc_2730	; 2444
	jp Music4E_Lfo	; 2447
	jp loc_2662	; 244A
	jp Music50_ChipWrite	; 244D
	jp loc_2652	; 2450
	jp loc_2686	; 2453
	jp loc_263A	; 2456
	jp loc_2602	; 2459
	jp loc_25E8	; 245C
	jp Music56_Volume	; 245F
	jp loc_2592	; 2462
	jp loc_257F	; 2465
	jp loc_255E	; 2468
	jp loc_2508	; 246B
	jp loc_24FE	; 246E
	jp loc_24F7	; 2471
	jp loc_24F0	; 2474
	jp loc_24E9	; 2477
	jp loc_247F	; 247A
loc_247D:
	exx	; 247D
	ret	; 247E
loc_247F:
	exx	; 247F
	push ix	; 2480
	ld a,(0fe38h)	; 2482
	cp 005h	; 2485
	jr z,loc_24B3	; 2487
	cp 006h	; 2489
	jr z,loc_24A3	; 248B
	cp 007h	; 248D
	jp nz,loc_24E2	; 248F
	ld ix,0f81ch	; 2492
	xor a	; 2496
	cp (ix+0)	; 2497
	jp nz,loc_24E5	; 249A
	ld de,(0f804h)	; 249D
	jr loc_24C1	; 24A1
loc_24A3:
	ld ix,0f811h	; 24A3
	xor a	; 24A7
	cp (ix+0)	; 24A8
	jr nz,loc_24E5	; 24AB
	ld de,(0f802h)	; 24AD
	jr loc_24C1	; 24B1
loc_24B3:
	ld ix,0f806h	; 24B3
	xor a	; 24B7
	cp (ix+0)	; 24B8
	jr nz,loc_24E5	; 24BB
	ld de,(0f800h)	; 24BD
loc_24C1:
	xor a	; 24C1
	ld (0fe3eh),a	; 24C2
	ld (0fe3fh),a	; 24C5
	ld (ix+0),0ffh	; 24C8
	ld (ix+1),e	; 24CC
	ld (ix+2),d	; 24CF
	ld a,(hl)	; 24D2
	ld (ix+7),a	; 24D3
	ld (ix+8),a	; 24D6
	inc hl	; 24D9
	ld (ix+3),000h	; 24DA
	ld (ix+4),000h	; 24DE
loc_24E2:
	pop ix	; 24E2
	ret	; 24E4
loc_24E5:
	inc hl	; 24E5
	pop ix	; 24E6
	ret	; 24E8
loc_24E9:
	exx	; 24E9
	ld a,(hl)	; 24EA
	ld (0fe1eh),a	; 24EB
	inc hl	; 24EE
	ret	; 24EF
loc_24F0:
	exx	; 24F0
	ld a,(hl)	; 24F1
	ld (0fc34h),a	; 24F2
	inc hl	; 24F5
	ret	; 24F6
loc_24F7:
	exx	; 24F7
	ld a,(hl)	; 24F8
	ld (0fa89h),a	; 24F9
	inc hl	; 24FC
	ret	; 24FD
loc_24FE:
	exx	; 24FE
	ld a,(hl)	; 24FF
	ld (0fc39h),a	; 2500
	ld (0fa88h),a	; 2503
	inc hl	; 2506
	ret	; 2507
loc_2508:
	exx	; 2508
	ld a,(0fe38h)	; 2509
	cp 00bh	; 250C
	jr z,loc_2518	; 250E
	cp 00ch	; 2510
	jr z,loc_2530	; 2512
	cp 00dh	; 2514
	jr z,loc_2547	; 2516
loc_2518:
	xor a	; 2518
	ld (0fbf3h),a	; 2519
	ld de,00088h	; 251C
	call Ym_WriteB	; 251F
	ld de,01c08h	; 2522
	call Ym_WriteA	; 2525
	ld de,01c00h	; 2528
	call Ym_WriteA	; 252B
	ret	; 252E
	defb 0c9h	; 252F
loc_2530:
	xor a	; 2530
	ld (0fbfch),a	; 2531
	ld de,00090h	; 2534
	call Ym_WriteB	; 2537
	ld de,01c10h	; 253A
	call Ym_WriteA	; 253D
	ld de,01c00h	; 2540
	call Ym_WriteA	; 2543
	ret	; 2546
loc_2547:
	xor a	; 2547
	ld (0fc05h),a	; 2548
	ld de,000a0h	; 254B
	call Ym_WriteB	; 254E
	ld de,01c20h	; 2551
	call Ym_WriteA	; 2554
	ld de,01c00h	; 2557
	call Ym_WriteA	; 255A
	ret	; 255D
loc_255E:
	exx	; 255E
	xor a	; 255F
	ld (0fc35h),a	; 2560
	ld (0fe2fh),a	; 2563
	ld de,01001h	; 2566
	call Ym_WriteA	; 2569
	ld de,01c80h	; 256C
	call Ym_WriteA	; 256F
	ld de,01c00h	; 2572
	call Ym_WriteA	; 2575
	ld de,01000h	; 2578
	call Ym_WriteA	; 257B
	ret	; 257E
loc_257F:
	exx	; 257F
	ld a,(0fc35h)	; 2580
	or a	; 2583
	jr nz,loc_258C	; 2584
	ld a,(hl)	; 2586
	ld (0fc31h),a	; 2587
	inc hl	; 258A
	ret	; 258B
loc_258C:
	ld a,(hl)	; 258C
	ld (0fc32h),a	; 258D
	inc hl	; 2590
	ret	; 2591
loc_2592:
	exx	; 2592
	ld a,(0fc38h)	; 2593
	or a	; 2596
	jr nz,loc_25BE	; 2597
	ld a,001h	; 2599
	ld (0fc31h),a	; 259B
	ld a,(0fc35h)	; 259E
	or a	; 25A1
	jr nz,loc_25C5	; 25A2
loc_25A4:
	ld a,(hl)	; 25A4
	ld (0fa9ch),a	; 25A5
	inc hl	; 25A8
	ld a,(hl)	; 25A9
	ld (0faa1h),a	; 25AA
	inc hl	; 25AD
	ld a,(hl)	; 25AE
	ld (0fa9dh),a	; 25AF
	inc hl	; 25B2
	ld a,(hl)	; 25B3
	ld (0fa9eh),a	; 25B4
	inc hl	; 25B7
	ld a,(hl)	; 25B8
	ld (0fa9fh),a	; 25B9
	inc hl	; 25BC
	ret	; 25BD
loc_25BE:
	ld a,001h	; 25BE
	ld (0fc32h),a	; 25C0
	jr loc_25A4	; 25C3
loc_25C5:
	ld a,(hl)	; 25C5
	ld (0fab6h),a	; 25C6
	inc hl	; 25C9
	ld a,(hl)	; 25CA
	ld (0fabbh),a	; 25CB
	inc hl	; 25CE
	ld a,(hl)	; 25CF
	ld (0fab7h),a	; 25D0
	inc hl	; 25D3
	ld a,(hl)	; 25D4
	ld (0fab8h),a	; 25D5
	inc hl	; 25D8
	ld a,(hl)	; 25D9
	ld (0fab9h),a	; 25DA
	inc hl	; 25DD
	ret	; 25DE
; Music56_Volume [C] 1 byte: volume + $80
Music56_Volume:
	exx	; 25DF
	ld a,(hl)	; 25E0
	sub 080h	; 25E1
	ld (ix+2),a	; 25E3
	inc hl	; 25E6
	ret	; 25E7
loc_25E8:
	exx	; 25E8
	ld a,(0fe40h)	; 25E9
	cp 004h	; 25EC
	jr nz,loc_25F4	; 25EE
	xor a	; 25F0
	ld (0fe40h),a	; 25F1
loc_25F4:
	xor a	; 25F4
	ld (0fe18h),a	; 25F5
	call Ssg_AllOff	; 25F8
	ld sp,(0fe20h)	; 25FB
	jp loc_22BC	; 25FF
loc_2602:
	exx	; 2602
	ld a,(hl)	; 2603
	push hl	; 2604
	push ix	; 2605
	push iy	; 2607
	call loc_08BD	; 2609
	pop iy	; 260C
	pop ix	; 260E
	pop hl	; 2610
	inc hl	; 2611
	ret	; 2612
; Music33_Tempo [C] 1 byte: timer B of the YM2610
Music33_Tempo:
	exx	; 2613
	ld a,(hl)	; 2614
	exx	; 2615
	call Tempo_Set	; 2616
	exx	; 2619
	inc hl	; 261A
	ret	; 261B
; Music37_TimerA [C] 2 bytes: registers $25 and $24
Music37_TimerA:
	exx	; 261C
	push ix	; 261D
	ld ix,0faceh	; 261F
	ld e,(hl)	; 2623
	ld d,025h	; 2624
	call Ym_WriteA	; 2626
	ld (ix+5),e	; 2629
	inc hl	; 262C
	ld e,(hl)	; 262D
	ld d,024h	; 262E
	call Ym_WriteA	; 2630
	ld (ix+4),e	; 2633
	inc hl	; 2636
	pop ix	; 2637
	ret	; 2639
loc_263A:
	exx	; 263A
	ld a,(hl)	; 263B
	ld e,a	; 263C
	ld d,00dh	; 263D
	call Ym_WriteA	; 263F
	inc hl	; 2642
	ld e,(hl)	; 2643
	ld d,00bh	; 2644
	call Ym_WriteA	; 2646
	inc hl	; 2649
	ld e,(hl)	; 264A
	ld d,00ch	; 264B
	call Ym_WriteA	; 264D
	inc hl	; 2650
	ret	; 2651
loc_2652:
	exx	; 2652
	ld a,(hl)	; 2653
	ld (0fe1ah),a	; 2654
	inc hl	; 2657
	ret	; 2658
; Music50_ChipWrite [C] 2 bytes: register and value
Music50_ChipWrite:
	exx	; 2659
	ld d,(hl)	; 265A
	inc hl	; 265B
	ld e,(hl)	; 265C
	inc hl	; 265D
	call Ym_WriteA	; 265E
	ret	; 2661
loc_2662:
	exx	; 2662
	ld a,(hl)	; 2663
	push af	; 2664
	exx	; 2665
	ld hl,0fc3ah	; 2666
	ld a,(0fe38h)	; 2669
	dec a	; 266C
	ld e,a	; 266D
	ld d,000h	; 266E
	add hl,de	; 2670
	pop af	; 2671
	ld (hl),a	; 2672
	exx	; 2673
	inc hl	; 2674
	ret	; 2675
; Music4E_Lfo [C] 1 byte: register $22 of the YM2610
Music4E_Lfo:
	exx	; 2676
	ld e,(hl)	; 2677
	ld d,022h	; 2678
	call Ym_WriteA	; 267A
	inc hl	; 267D
	ret	; 267E
; Music4C_VibratoBOn [C] 1 byte
Music4C_VibratoBOn:
	exx	; 267F
	ld a,(hl)	; 2680
	ld (0fc33h),a	; 2681
	inc hl	; 2684
	ret	; 2685
loc_2686:
	exx	; 2686
	ld a,(hl)	; 2687
	ld (0fc34h),a	; 2688
	inc hl	; 268B
	ret	; 268C
; Music4B_VibratoB [C] 8 bytes: vibrato of the ADPCM-B notes
Music4B_VibratoB:
	exx	; 268D
	ld a,(0fc38h)	; 268E
	or a	; 2691
	jr nz,loc_26C2	; 2692
	ld a,001h	; 2694
	ld (0fc31h),a	; 2696
	ld a,(0fc35h)	; 2699
	or a	; 269C
	jr nz,loc_26C9	; 269D
loc_269F:
	ld a,(hl)	; 269F
	ld (0fa90h),a	; 26A0
	inc hl	; 26A3
	ld a,(hl)	; 26A4
	ld (0fa8fh),a	; 26A5
	inc hl	; 26A8
	ld e,(hl)	; 26A9
	inc hl	; 26AA
	ld d,(hl)	; 26AB
	inc hl	; 26AC
	ld (0fa92h),de	; 26AD
	ld e,(hl)	; 26B1
	inc hl	; 26B2
	ld d,(hl)	; 26B3
	inc hl	; 26B4
	ld (0fa94h),de	; 26B5
	ld e,(hl)	; 26B9
	inc hl	; 26BA
	ld d,(hl)	; 26BB
	inc hl	; 26BC
	ld (0fa96h),de	; 26BD
	ret	; 26C1
loc_26C2:
	ld a,001h	; 26C2
	ld (0fc32h),a	; 26C4
	jr loc_269F	; 26C7
loc_26C9:
	ld a,(hl)	; 26C9
	ld (0faaah),a	; 26CA
	inc hl	; 26CD
	ld a,(hl)	; 26CE
	ld (0faa9h),a	; 26CF
	inc hl	; 26D2
	ld e,(hl)	; 26D3
	inc hl	; 26D4
	ld d,(hl)	; 26D5
	inc hl	; 26D6
	ld (0faach),de	; 26D7
	ld e,(hl)	; 26DB
	inc hl	; 26DC
	ld d,(hl)	; 26DD
	inc hl	; 26DE
	ld (0faaeh),de	; 26DF
	ld e,(hl)	; 26E3
	inc hl	; 26E4
	ld d,(hl)	; 26E5
	inc hl	; 26E6
	ld (0fab0h),de	; 26E7
	ret	; 26EB
; Music47_NextTune [C] 1 byte: code of the tune to start
Music47_NextTune:
	exx	; 26EC
	ld a,(hl)	; 26ED
	call loc_0F26	; 26EE
	ld sp,(0fe20h)	; 26F1
	jp loc_22BC	; 26F5
; Music46_SampleB [C] 1 byte: sample of the ADPCM-B notes
Music46_SampleB:
	exx	; 26F8
	ld a,(hl)	; 26F9
	cp 040h	; 26FA
	jr c,loc_2708	; 26FC
	cp 080h	; 26FE
	jr c,loc_270F	; 2700
	cp 0c0h	; 2702
	jr c,loc_2720	; 2704
	inc hl	; 2706
	ret	; 2707
loc_2708:
	ld a,001h	; 2708
	ld (ix+8),a	; 270A
	inc hl	; 270D
	ret	; 270E
loc_270F:
	sub 040h	; 270F
	push hl	; 2711
	call loc_1619	; 2712
	ld (0fe3ch),a	; 2715
	ld a,002h	; 2718
	ld (ix+8),a	; 271A
	pop hl	; 271D
	inc hl	; 271E
	ret	; 271F
loc_2720:
	sub 080h	; 2720
	push hl	; 2722
	call loc_160C	; 2723
	ld (0fe3ch),hl	; 2726
	xor a	; 2729
	ld (ix+8),a	; 272A
	pop hl	; 272D
	inc hl	; 272E
	ret	; 272F
loc_2730:
	ld hl,0fc07h	; 2730
	ld de,00007h	; 2733
	ld b,006h	; 2736
loc_2738:
	ld (hl),000h	; 2738
	add hl,de	; 273A
	djnz loc_2738	; 273B
	exx	; 273D
	ret	; 273E
; Music45_Clear [C] clears $FC41
Music45_Clear:
	exx	; 273F
	xor a	; 2740
	ld (0fc3eh),a	; 2741
	ret	; 2744
; Music44_Side [C] 1 byte: left, right or both
Music44_Side:
	ld a,(0fe38h)	; 2745
	cp 005h	; 2748
	jr c,loc_2759	; 274A
	cp 008h	; 274C
	jp c,loc_27E2	; 274E
	cp 00eh	; 2751
	jp c,loc_279D	; 2753
	jp loc_27D0	; 2756
loc_2759:
	cp 003h	; 2759
	jr nc,loc_276F	; 275B
	ld l,0b4h	; 275D
	add a,l	; 275F
	ld c,a	; 2760
	ld l,a	; 2761
	ld h,000h	; 2762
	ld de,0faaeh	; 2764
	call loc_2783	; 2767
	call Ym_WriteA	; 276A
	exx	; 276D
	ret	; 276E
loc_276F:
	sub 002h	; 276F
	ld l,0b4h	; 2771
	add a,l	; 2773
	ld c,a	; 2774
	ld l,a	; 2775
	ld h,000h	; 2776
	ld de,0fb35h	; 2778
	call loc_2783	; 277B
	call Ym_WriteB	; 277E
	exx	; 2781
	ret	; 2782
loc_2783:
	add hl,de	; 2783
	ld a,03fh	; 2784
	and (hl)	; 2786
	ld (hl),a	; 2787
	exx	; 2788
	ld a,(hl)	; 2789
	and 003h	; 278A
	rrca	; 278C
	rrca	; 278D
	inc hl	; 278E
	exx	; 278F
	ld e,a	; 2790
	or (ix+1)	; 2791
	ld (ix+1),a	; 2794
	ld a,e	; 2797
	or (hl)	; 2798
	ld (hl),a	; 2799
	ld d,c	; 279A
	ld e,a	; 279B
	ret	; 279C
loc_279D:
	push iy	; 279D
	sub 008h	; 279F
	ld d,000h	; 27A1
	ld e,a	; 27A3
	ld iy,0fc50h	; 27A4
	add iy,de	; 27A8
	ld c,008h	; 27AA
	add a,c	; 27AC
	ld d,a	; 27AD
	ld a,(iy+8)	; 27AE
	and 01fh	; 27B1
	ld b,a	; 27B3
	exx	; 27B4
	ld a,(hl)	; 27B5
	inc hl	; 27B6
	rrca	; 27B7
	rrca	; 27B8
	and 0c0h	; 27B9
	ld e,a	; 27BB
	ld a,03fh	; 27BC
	and (ix+1)	; 27BE
	or e	; 27C1
	ld (ix+1),a	; 27C2
	ld a,e	; 27C5
	exx	; 27C6
	or b	; 27C7
	ld e,a	; 27C8
	ld (iy+8),e	; 27C9
	exx	; 27CC
	pop iy	; 27CD
	ret	; 27CF
loc_27D0:
	exx	; 27D0
	ld a,(ix+1)	; 27D1
	and 03fh	; 27D4
	ld b,a	; 27D6
	ld a,(hl)	; 27D7
	rrca	; 27D8
	rrca	; 27D9
	and 0c0h	; 27DA
	or b	; 27DC
	ld (ix+1),a	; 27DD
	inc hl	; 27E0
	ret	; 27E1
loc_27E2:
	exx	; 27E2
	inc hl	; 27E3
	ret	; 27E4
; Music41_Halt [C] stops the Z80
Music41_Halt:
	exx	; 27E5
	di	; 27E6
	halt	; 27E7
	ret	; 27E8
; Music40_End [C] end of the tune
Music40_End:
	exx	; 27E9
loc_27EA:
	xor a	; 27EA
	ld (0fe29h),a	; 27EB
	ld (0fe28h),a	; 27EE
	call Fm_AllOff	; 27F1
	ld a,(0fe2fh)	; 27F4
	or a	; 27F7
	jr nz,loc_280C	; 27F8
	ld de,01001h	; 27FA
	call Ym_WriteA	; 27FD
	ld de,01000h	; 2800
	call Ym_WriteA	; 2803
	ld de,00087h	; 2806
	call Ym_WriteB	; 2809
loc_280C:
	ld d,001h	; 280C
	ld e,03fh	; 280E
	call Ym_WriteB	; 2810
	call Bank_SetDefault	; 2813
	ld sp,(0fe20h)	; 2816
	jp loc_22BC	; 281A
; Music42_Restart [C] back to the first byte of the track
Music42_Restart:
	exx	; 281D
	ld l,(ix+11)	; 281E
	ld h,(ix+12)	; 2821
	ld (ix+9),l	; 2824
	ld (ix+10),h	; 2827
	ret	; 282A
; Music39_Jump [C] 2 bytes: address; ends most looping tunes
Music39_Jump:
	exx	; 282B
	ld e,(hl)	; 282C
	inc hl	; 282D
	ld h,(hl)	; 282E
	ld l,e	; 282F
	ret	; 2830
; Music31_Repeat [C] start of a passage played n times; 1 byte: n
Music31_Repeat:
	ld hl,0f827h	; 2831
	call loc_284A	; 2834
	exx	; 2837
	ld a,(hl)	; 2838
	inc hl	; 2839
	push hl	; 283A
	exx	; 283B
	ld c,a	; 283C
	inc (hl)	; 283D
	ld a,(hl)	; 283E
	call loc_2881	; 283F
	pop de	; 2842
	ld (hl),c	; 2843
	inc hl	; 2844
	ld (hl),e	; 2845
	inc hl	; 2846
	ld (hl),d	; 2847
	exx	; 2848
	ret	; 2849
loc_284A:
	ld a,(0fc38h)	; 284A
	or a	; 284D
	jr nz,loc_285C	; 284E
	ld a,(0fe38h)	; 2850
loc_2853:
	add a,a	; 2853
	add a,a	; 2854
	add a,a	; 2855
	add a,a	; 2856
	ld e,a	; 2857
	ld d,000h	; 2858
	add hl,de	; 285A
	ret	; 285B
loc_285C:
	ld a,(0fe38h)	; 285C
	cp 00dh	; 285F
	jr z,loc_2875	; 2861
	cp 00ch	; 2863
	jr z,loc_2879	; 2865
	cp 00bh	; 2867
	jr z,loc_287D	; 2869
	cp 010h	; 286B
	jr z,loc_2871	; 286D
	jr loc_2853	; 286F
loc_2871:
	ld a,010h	; 2871
	jr loc_2853	; 2873
loc_2875:
	ld a,00fh	; 2875
	jr loc_2853	; 2877
loc_2879:
	ld a,011h	; 2879
	jr loc_2853	; 287B
loc_287D:
	ld a,012h	; 287D
	jr loc_2853	; 287F
loc_2881:
	ld e,a	; 2881
	add a,a	; 2882
	add a,e	; 2883
	ld e,a	; 2884
	ld d,000h	; 2885
	add hl,de	; 2887
	ret	; 2888
; Music34_RepeatEnd [C] end of the passage
Music34_RepeatEnd:
	ld hl,0f827h	; 2889
	call loc_284A	; 288C
	ld a,(hl)	; 288F
	ld b,h	; 2890
	ld c,l	; 2891
	call loc_2881	; 2892
	dec (hl)	; 2895
	jr z,loc_28A0	; 2896
	inc hl	; 2898
	ld e,(hl)	; 2899
	inc hl	; 289A
	ld d,(hl)	; 289B
	push de	; 289C
	exx	; 289D
	pop hl	; 289E
	ret	; 289F
loc_28A0:
	ld h,b	; 28A0
	ld l,c	; 28A1
	dec (hl)	; 28A2
	exx	; 28A3
	ret	; 28A4
; Music35_Call [C] plays a passage kept elsewhere; 2 bytes: address
Music35_Call:
	ld hl,0f957h	; 28A5
	call loc_284A	; 28A8
	inc (hl)	; 28AB
	ld a,(hl)	; 28AC
	call loc_2881	; 28AD
	exx	; 28B0
	ld e,(hl)	; 28B1
	inc hl	; 28B2
	ld d,(hl)	; 28B3
	inc hl	; 28B4
	ex de,hl	; 28B5
	push de	; 28B6
	exx	; 28B7
	pop de	; 28B8
	ld (hl),e	; 28B9
	inc hl	; 28BA
	ld (hl),d	; 28BB
	exx	; 28BC
	ret	; 28BD
; Music36_Return [C] end of a passage that was called
Music36_Return:
	exx	; 28BE
	push hl	; 28BF
	ld hl,0f957h	; 28C0
	call loc_284A	; 28C3
	ld a,(hl)	; 28C6
	or a	; 28C7
	jr z,loc_28D4	; 28C8
	dec (hl)	; 28CA
	call loc_2881	; 28CB
	ld e,(hl)	; 28CE
	inc hl	; 28CF
	ld h,(hl)	; 28D0
	ld l,e	; 28D1
	pop de	; 28D2
	ret	; 28D3
loc_28D4:
	pop hl	; 28D4
	ret	; 28D5
; Music3B_Effect [C] 1 byte: number in EffectBank18
Music3B_Effect:
	exx	; 28D6
	push ix	; 28D7
	push iy	; 28D9
	push hl	; 28DB
	ld a,(hl)	; 28DC
	call PlayEffectBank18	; 28DD
	pop hl	; 28E0
	pop iy	; 28E1
	pop ix	; 28E3
	inc hl	; 28E5
	ret	; 28E6
; Music43_VoiceB [C] 1 byte: number in VoiceBank19
Music43_VoiceB:
	exx	; 28E7
	push ix	; 28E8
	push iy	; 28EA
	push hl	; 28EC
	ld a,(hl)	; 28ED
	call loc_04D4	; 28EE
	pop hl	; 28F1
	pop iy	; 28F2
	pop ix	; 28F4
	inc hl	; 28F6
	ret	; 28F7
; Music3D_Gate [C] 1 byte: row of GateTable
Music3D_Gate:
	exx	; 28F8
	ld b,(hl)	; 28F9
	ld a,(0fe38h)	; 28FA
	call loc_2959	; 28FD
	inc hl	; 2900
	ret	; 2901
; Music3F_Fade [C] 1 byte: speed
Music3F_Fade:
	exx	; 2902
	ld a,001h	; 2903
	ld (0fe23h),a	; 2905
	ld a,(hl)	; 2908
	ld (iy+2),a	; 2909
	inc hl	; 290C
	ret	; 290D
; Music3A_Transpose [C] 1 byte: semitones + $88
Music3A_Transpose:
	exx	; 290E
	ld a,(hl)	; 290F
	sub 088h	; 2910
	ld (ix+7),a	; 2912
	inc hl	; 2915
	ret	; 2916
; Track_SetLength [C] length of a note in ticks
Track_SetLength:
	push hl	; 2917
	ld c,a	; 2918
	rrca	; 2919
	rrca	; 291A
	rrca	; 291B
	and 01fh	; 291C
	push af	; 291E
	ld hl,0fcd9h	; 291F
	ex af,af'	; 2922
	ld e,a	; 2923
	ld d,000h	; 2924
	ex af,af'	; 2926
	add hl,de	; 2927
	ld b,(hl)	; 2928
	ld a,007h	; 2929
	cp b	; 292B
	jp z,loc_2953	; 292C
	pop af	; 292F
	ld d,c	; 2930
	or a	; 2931
	jr z,loc_2940	; 2932
	inc b	; 2934
	ld e,000h	; 2935
	ld c,a	; 2937
loc_2938:
	add a,e	; 2938
	ld e,c	; 2939
	djnz loc_2938	; 293A
	ld b,a	; 293C
	ld a,d	; 293D
	jr loc_2956	; 293E
loc_2940:
	ld a,c	; 2940
	ld e,b	; 2941
	ld d,000h	; 2942
	ld hl,GateTable	; 2944
	add hl,de	; 2947
	add a,a	; 2948
	add a,a	; 2949
	add a,a	; 294A
	ld e,a	; 294B
	ld d,000h	; 294C
	add hl,de	; 294E
	ld b,(hl)	; 294F
	ld a,c	; 2950
	jr loc_2956	; 2951
loc_2953:
	pop af	; 2953
	ld a,c	; 2954
	ld b,c	; 2955
loc_2956:
	sub b	; 2956
	pop hl	; 2957
	ret	; 2958
loc_2959:
	push af	; 2959
	push hl	; 295A
	push de	; 295B
	ld e,a	; 295C
	ld d,000h	; 295D
	ld hl,0fcd9h	; 295F
	add hl,de	; 2962
	ld a,b	; 2963
	and 007h	; 2964
	ld (hl),a	; 2966
	pop de	; 2967
	pop hl	; 2968
	pop af	; 2969
	ret	; 296A
; Tempo_Set [C] YM2610 timer B
Tempo_Set:
	push ix	; 296B
	ld ix,0faceh	; 296D
	ld e,a	; 2971
	ld d,026h	; 2972
	call Ym_WriteA	; 2974
	ld (ix+6),a	; 2977
	pop ix	; 297A
	ret	; 297C
loc_297D:
	push ix	; 297D
	ld ix,0faceh	; 297F
	and 00fh	; 2983
	add a,a	; 2985
	ld e,a	; 2986
	ld d,000h	; 2987
	ld hl,dat_2A8B	; 2989
	add hl,de	; 298C
	ld e,(hl)	; 298D
	ld d,025h	; 298E
	call Ym_WriteA	; 2990
	ld (ix+5),e	; 2993
	inc hl	; 2996
	ld e,(hl)	; 2997
	ld d,024h	; 2998
	call Ym_WriteA	; 299A
	ld (ix+4),e	; 299D
	pop ix	; 29A0
	ret	; 29A2
; Ym_WriteA [C] register D = E, first port
Ym_WriteA:
	push af	; 29A3
	ld a,d	; 29A4
	out (004h),a	; 29A5
	rst 008h	; 29A7
	ld a,e	; 29A8
	out (005h),a	; 29A9
	rst 010h	; 29AB
	pop af	; 29AC
	ret	; 29AD
; Ym_WriteB [C] register D = E, second port
Ym_WriteB:
	push af	; 29AE
	ld a,d	; 29AF
	out (006h),a	; 29B0
	rst 008h	; 29B2
	ld a,e	; 29B3
	out (007h),a	; 29B4
	rst 010h	; 29B6
	pop af	; 29B7
	ret	; 29B8
loc_29B9:
	push af	; 29B9
	push bc	; 29BA
	push de	; 29BB
	push hl	; 29BC
	push ix	; 29BD
	cp 003h	; 29BF
	jr nc,loc_29CE	; 29C1
	ld c,005h	; 29C3
	ld hl,0fadeh	; 29C5
	exx	; 29C8
	ld c,004h	; 29C9
	jp loc_29D8	; 29CB
loc_29CE:
	ld c,007h	; 29CE
	ld hl,0fb65h	; 29D0
	exx	; 29D3
	ld c,006h	; 29D4
	sub 002h	; 29D6
loc_29D8:
	ld l,a	; 29D8
	ld a,040h	; 29D9
	add a,l	; 29DB
	ld b,a	; 29DC
	ex af,af'	; 29DD
	ld a,b	; 29DE
	ex af,af'	; 29DF
	ld a,l	; 29E0
	exx	; 29E1
	ld e,a	; 29E2
	ld d,000h	; 29E3
	add hl,de	; 29E5
	push hl	; 29E6
	pop ix	; 29E7
	ld a,07fh	; 29E9
	and b	; 29EB
	ld b,a	; 29EC
	ld e,080h	; 29ED
	ld d,000h	; 29EF
	add hl,de	; 29F1
	ld a,(hl)	; 29F2
	and 007h	; 29F3
	ld e,a	; 29F5
	ld d,000h	; 29F6
	ld hl,dat_2A83	; 29F8
	add hl,de	; 29FB
	ld a,(hl)	; 29FC
	bit 0,a	; 29FD
	call nz,loc_2A18	; 29FF
	bit 1,a	; 2A02
	call nz,loc_2A21	; 2A04
	bit 2,a	; 2A07
	call nz,loc_2A2A	; 2A09
	bit 3,a	; 2A0C
	call nz,loc_2A33	; 2A0E
	pop ix	; 2A11
	pop hl	; 2A13
	pop de	; 2A14
	pop bc	; 2A15
	pop af	; 2A16
	ret	; 2A17
loc_2A18:
	ld (ix+16),b	; 2A18
	ld l,000h	; 2A1B
	call loc_2A38	; 2A1D
	ret	; 2A20
loc_2A21:
	ld (ix+24),b	; 2A21
	ld l,008h	; 2A24
	call loc_2A38	; 2A26
	ret	; 2A29
loc_2A2A:
	ld (ix+20),b	; 2A2A
	ld l,004h	; 2A2D
	call loc_2A38	; 2A2F
	ret	; 2A32
loc_2A33:
	ld (ix+28),b	; 2A33
	ld l,00ch	; 2A36
loc_2A38:
	ex af,af'	; 2A38
	add a,l	; 2A39
	exx	; 2A3A
	out (c),a	; 2A3B
	ld a,b	; 2A3D
	ex af,af'	; 2A3E
	rst 008h	; 2A3F
	exx	; 2A40
	out (c),b	; 2A41
	rst 010h	; 2A43
	ret	; 2A44
loc_2A45:
	ex af,af'	; 2A45
	push de	; 2A46
	add a,003h	; 2A47
	ld d,a	; 2A49
	ld a,b	; 2A4A
	ld e,b	; 2A4B
	call Ym_WriteA	; 2A4C
	pop de	; 2A4F
	ex af,af'	; 2A50
	ret	; 2A51
loc_2A52:
	push af	; 2A52
	push de	; 2A53
	push ix	; 2A54
	ld ix,0fc50h	; 2A56
	ld e,a	; 2A5A
	ld d,000h	; 2A5B
	add ix,de	; 2A5D
	ld d,008h	; 2A5F
	add a,d	; 2A61
	ld d,a	; 2A62
	ld e,b	; 2A63
	ld (ix+8),e	; 2A64
	call Ym_WriteB	; 2A67
	pop ix	; 2A6A
	pop de	; 2A6C
	pop af	; 2A6D
	ret	; 2A6E
loc_2A6F:
	push de	; 2A6F
	push ix	; 2A70
	ld ix,0fc80h	; 2A72
	ld (ix+11),b	; 2A76
	ld d,01bh	; 2A79
	ld e,b	; 2A7B
	call Ym_WriteA	; 2A7C
	pop ix	; 2A7F
	pop de	; 2A81
	ret	; 2A82
dat_2A83:
	defb 008h,008h,008h,008h,00ah,00eh,00eh,00fh	; 2A83
dat_2A8B:
	defb 0ebh,002h,0d5h,001h,0c0h,000h,051h,000h,032h,000h,028h,000h,01eh,000h	; 2A8B
; GateTable [C] ticks cut from the end of a note: 8 columns of the length / 4, 8 rows chosen by command $3D
GateTable:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 2A99
	defb 001h,001h,001h,001h,002h,002h,002h,002h,001h,001h,002h,002h,002h,002h,003h,003h	; 2AA9
	defb 001h,001h,002h,002h,003h,003h,004h,004h,001h,001h,002h,003h,003h,004h,005h,005h	; 2AB9
	defb 001h,002h,002h,003h,004h,005h,005h,006h,001h,002h,003h,004h,004h,005h,006h,007h	; 2AC9
; ChannelBits [C] 1, 2, 4, 8, 16, 32
ChannelBits:
	defb 001h,002h,004h,008h,010h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2AD9
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2AE9
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2AF9
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2B09
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2B19
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2B29
	defb 000h,000h,000h,000h,000h,000h,000h	; 2B39
; MusicBanks [C] 1 = the tune is in the second position of the ROM windows
MusicBanks:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2B40
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2B50
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2B60
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2B70
; FmPatches [C] FM instruments of 52 bytes
FmPatches:
	defb 000h,001h,000h,000h,000h,000h,006h,000h,001h,001h,01eh,008h,023h,000h,000h,001h	; 2B80
	defb 003h,001h,01fh,01fh,01fh,01fh,002h,006h,002h,00ch,00ah,00ah,009h,00fh,001h,001h	; 2B90
	defb 000h,00ah,004h,005h,002h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2BA0
	defb 000h,000h,032h,002h,000h,000h,003h,0fdh,0fdh,003h,007h,004h,000h,001h,046h,04bh	; 2BB0
	defb 014h,000h,000h,000h,000h,001h,019h,019h,019h,019h,008h,00ah,00bh,00ah,008h,008h	; 2BC0
	defb 008h,008h,006h,00ah,00bh,00bh,008h,009h,007h,006h,000h,000h,000h,000h,000h,000h	; 2BD0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,005h,003h,002h,0fdh,000h,007h,001h	; 2BE0
	defb 003h,001h,028h,000h,000h,000h,001h,000h,000h,000h,01ah,018h,01ah,01ah,002h,002h	; 2BF0
	defb 004h,002h,000h,004h,002h,006h,002h,002h,001h,000h,005h,005h,007h,007h,000h,000h	; 2C00
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,00fh,003h,004h,003h,000h	; 2C10
	defb 0fdh,003h,005h,001h,005h,001h,02dh,000h,02dh,014h,001h,000h,000h,000h,019h,01bh	; 2C20
	defb 019h,019h,00dh,00ch,00ah,008h,009h,00ah,000h,000h,008h,008h,00fh,00fh,00ah,006h	; 2C30
	defb 006h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2C40
	defb 007h,006h,000h,000h,000h,000h,004h,004h,002h,001h,032h,005h,000h,000h,000h,000h	; 2C50
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh	; 2C60
	defb 00fh,00fh,00ah,00ah,00ah,00ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2C70
	defb 000h,000h,014h,00fh,007h,005h,0fdh,000h,000h,000h,002h,004h,001h,001h,01bh,014h	; 2C80
	defb 028h,000h,000h,000h,000h,000h,019h,019h,017h,018h,008h,004h,003h,002h,009h,004h	; 2C90
	defb 005h,003h,008h,00fh,00fh,00fh,007h,005h,007h,007h,000h,000h,000h,000h,000h,000h	; 2CA0
	defb 000h,000h,000h,000h,000h,000h,018h,00fh,005h,000h,001h,000h,0ffh,000h,000h,003h	; 2CB0
	defb 005h,005h,01ch,01eh,019h,000h,000h,000h,000h,000h,01ch,01ch,01ah,01bh,00fh,01fh	; 2CC0
	defb 01fh,01fh,001h,001h,001h,001h,003h,000h,000h,000h,003h,003h,003h,008h,000h,000h	; 2CD0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,004h,000h,001h	; 2CE0
	defb 001h,0ffh,000h,001h,001h,002h,01eh,000h,00fh,014h,000h,000h,000h,000h,01ch,01dh	; 2CF0
	defb 01ch,01eh,003h,008h,007h,002h,001h,001h,008h,001h,005h,005h,005h,005h,007h,008h	; 2D00
	defb 007h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,00fh	; 2D10
	defb 007h,002h,001h,0fdh,0fdh,003h,005h,008h,001h,001h,01eh,019h,032h,00ah,000h,000h	; 2D20
	defb 000h,000h,019h,019h,019h,012h,00ch,00fh,000h,000h,002h,005h,005h,005h,001h,000h	; 2D30
	defb 000h,000h,005h,005h,005h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2D40
	defb 000h,000h,000h,000h,000h,005h,001h,001h,001h,0ffh,001h,001h,001h,000h,008h,014h	; 2D50
	defb 000h,000h,001h,001h,001h,001h,01ch,01ch,01ch,01ch,00fh,00fh,00ah,00ah,00dh,005h	; 2D60
	defb 008h,00dh,009h,002h,002h,002h,008h,009h,009h,009h,000h,000h,000h,000h,000h,000h	; 2D70
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,002h,000h,000h,000h,000h,00ah,003h	; 2D80
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,00fh,00ah	; 2D90
	defb 00ah,010h,008h,008h,008h,00dh,00ah,00ah,00ah,00ah,001h,001h,001h,006h,000h,000h	; 2DA0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,001h,0ffh	; 2DB0
	defb 001h,001h,000h,000h,000h,000h,000h,014h,050h,000h,001h,001h,001h,001h,01fh,019h	; 2DC0
	defb 01ah,01fh,012h,00ch,01fh,00dh,01fh,009h,007h,007h,00ah,00fh,00fh,00fh,00fh,00fh	; 2DD0
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2DE0
	defb 007h,005h,003h,0fdh,0fdh,0fdh,001h,000h,002h,000h,020h,000h,000h,000h,000h,000h	; 2DF0
	defb 000h,000h,01fh,01fh,01fh,01fh,001h,005h,003h,001h,008h,000h,000h,000h,005h,008h	; 2E00
	defb 008h,008h,005h,005h,007h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2E10
	defb 000h,000h,018h,00fh,007h,005h,000h,001h,003h,0fdh,00fh,001h,001h,001h,01ah,07fh	; 2E20
	defb 07fh,07fh,000h,000h,000h,000h,01eh,01fh,01fh,01fh,00ah,01fh,01fh,01fh,00fh,00fh	; 2E30
	defb 00fh,00fh,00ah,000h,000h,000h,00ch,00ch,00ch,00ch,000h,000h,000h,000h,000h,000h	; 2E40
	defb 000h,000h,000h,000h,000h,000h,000h,000h,005h,001h,003h,0fdh,0fdh,003h,009h,007h	; 2E50
	defb 001h,001h,031h,02eh,01ah,000h,000h,000h,000h,000h,013h,015h,00bh,00eh,012h,00eh	; 2E60
	defb 01fh,01fh,004h,006h,003h,001h,005h,006h,000h,000h,004h,00ah,00ah,008h,000h,000h	; 2E70
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,005h,000h,003h	; 2E80
	defb 001h,001h,004h,002h,001h,001h,019h,018h,01fh,01fh,003h,001h,000h,002h,019h,01bh	; 2E90
	defb 019h,019h,009h,007h,006h,006h,000h,00ah,000h,000h,008h,008h,00fh,00fh,00ah,006h	; 2EA0
	defb 006h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2EB0
	defb 004h,000h,000h,0fdh,000h,000h,006h,005h,000h,001h,019h,050h,019h,000h,000h,000h	; 2EC0
	defb 000h,000h,01fh,01fh,01fh,01fh,00fh,00ch,009h,00ch,00fh,008h,00ch,008h,00fh,009h	; 2ED0
	defb 004h,004h,008h,008h,008h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2EE0
	defb 000h,000h,032h,002h,007h,003h,003h,003h,003h,003h,00ch,009h,000h,001h,029h,020h	; 2EF0
	defb 00fh,000h,003h,000h,000h,003h,01fh,01fh,01fh,01fh,004h,005h,004h,001h,004h,004h	; 2F00
	defb 004h,002h,00fh,000h,001h,00ah,007h,007h,007h,00ch,000h,000h,000h,000h,000h,000h	; 2F10
	defb 000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,002h,003h,003h,003h,00ah,008h	; 2F20
	defb 000h,001h,01ch,019h,00fh,000h,001h,000h,001h,003h,01fh,01fh,01fh,01fh,008h,00dh	; 2F30
	defb 008h,003h,009h,004h,004h,008h,008h,002h,005h,00ah,007h,007h,007h,00ch,000h,000h	; 2F40
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,032h,002h,000h,005h,001h,0ffh	; 2F50
	defb 001h,001h,001h,000h,000h,000h,00fh,014h,050h,000h,001h,001h,001h,001h,01fh,019h	; 2F60
	defb 01ah,01fh,012h,00ch,01fh,00dh,01fh,009h,007h,007h,00ah,00fh,00fh,00fh,00fh,00fh	; 2F70
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2F80
	defb 000h,002h,003h,0fdh,001h,003h,000h,006h,000h,001h,012h,012h,037h,000h,000h,000h	; 2F90
	defb 000h,000h,01fh,01fh,01fh,01eh,00ch,00fh,00ch,00fh,00dh,00ch,00ch,00ch,00dh,00fh	; 2FA0
	defb 00dh,00dh,00dh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2FB0
	defb 000h,000h,000h,000h,006h,005h,001h,000h,000h,003h,001h,000h,001h,001h,015h,000h	; 2FC0
	defb 050h,050h,000h,000h,000h,001h,010h,00eh,014h,01ch,00ch,00ah,010h,00ah,009h,008h	; 2FD0
	defb 005h,009h,002h,005h,005h,001h,008h,008h,009h,008h,000h,000h,000h,000h,000h,000h	; 2FE0
	defb 000h,000h,000h,000h,000h,000h,032h,002h,007h,005h,0fdh,0fdh,003h,003h,000h,004h	; 2FF0
	defb 001h,001h,01bh,00fh,032h,00fh,002h,000h,000h,000h,010h,010h,010h,010h,00ah,00ch	; 3000
	defb 005h,000h,001h,00fh,003h,005h,000h,009h,009h,009h,007h,009h,007h,007h,000h,000h	; 3010
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,000h,0fdh,003h	; 3020
	defb 001h,000h,003h,003h,000h,000h,017h,028h,019h,000h,001h,003h,003h,003h,01fh,01dh	; 3030
	defb 01fh,01fh,012h,00ah,004h,003h,00fh,008h,008h,008h,00bh,005h,00dh,00bh,000h,000h	; 3040
	defb 000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,032h,002h	; 3050
	defb 007h,004h,003h,001h,001h,000h,001h,000h,000h,000h,01eh,014h,00fh,000h,000h,000h	; 3060
	defb 000h,000h,014h,001h,00ah,014h,00ah,000h,008h,007h,000h,01fh,000h,000h,000h,01fh	; 3070
	defb 000h,001h,000h,01fh,006h,00bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3080
	defb 000h,000h,000h,000h,001h,004h,000h,000h,000h,000h,000h,000h,006h,001h,014h,000h	; 3090
	defb 01ah,000h,000h,001h,003h,001h,019h,019h,019h,019h,002h,006h,002h,00ch,00ah,00ah	; 30A0
	defb 009h,00fh,001h,001h,000h,00ah,004h,005h,002h,005h,000h,000h,000h,000h,000h,000h	; 30B0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,004h,001h,000h,000h,001h,008h,000h	; 30C0
	defb 000h,000h,026h,01eh,00fh,005h,001h,001h,000h,001h,019h,01ch,01ah,019h,00ch,008h	; 30D0
	defb 005h,008h,008h,008h,005h,008h,00fh,008h,008h,00ah,007h,007h,007h,00ch,000h,000h	; 30E0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,00fh,000h,004h,003h,0fdh	; 30F0
	defb 0fdh,003h,003h,008h,004h,000h,015h,063h,040h,05ah,000h,000h,000h,000h,00fh,00fh	; 3100
	defb 00fh,00fh,00ch,00ch,00ch,005h,006h,005h,006h,000h,000h,001h,009h,002h,007h,007h	; 3110
	defb 007h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3120
	defb 007h,001h,003h,0fdh,0fdh,003h,002h,000h,000h,000h,016h,00fh,014h,000h,000h,000h	; 3130
	defb 000h,000h,01eh,01ch,01ch,01eh,001h,000h,000h,00fh,000h,000h,002h,000h,000h,002h	; 3140
	defb 009h,002h,002h,006h,009h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3150
	defb 000h,000h,000h,000h,007h,004h,0ffh,0fdh,0fdh,003h,00ah,002h,000h,000h,032h,000h	; 3160
	defb 00ah,000h,000h,002h,002h,002h,016h,00fh,018h,00ch,000h,000h,000h,000h,000h,000h	; 3170
	defb 000h,000h,00fh,00fh,00fh,00fh,00ah,008h,005h,005h,000h,000h,000h,000h,000h,000h	; 3180
	defb 000h,000h,000h,000h,000h,000h,014h,00fh,000h,004h,001h,000h,000h,000h,005h,009h	; 3190
	defb 001h,001h,023h,032h,050h,00ah,001h,000h,001h,002h,019h,019h,019h,01bh,00ch,00fh	; 31A0
	defb 000h,000h,009h,00dh,009h,005h,009h,00eh,002h,000h,008h,005h,005h,004h,000h,000h	; 31B0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,005h,000h,000h	; 31C0
	defb 001h,001h,002h,002h,001h,001h,019h,000h,000h,000h,001h,001h,000h,002h,01ch,01bh	; 31D0
	defb 01bh,01bh,00eh,00bh,00ch,00bh,00ch,00ah,009h,009h,00dh,00ch,008h,00ah,005h,006h	; 31E0
	defb 007h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 31F0
	defb 000h,003h,0fdh,000h,001h,003h,006h,002h,001h,001h,01bh,023h,025h,000h,001h,001h	; 3200
	defb 000h,002h,009h,00fh,00fh,00ch,00ah,008h,005h,009h,009h,004h,000h,000h,00fh,00fh	; 3210
	defb 00fh,00fh,00ah,008h,005h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3220
	defb 000h,000h,014h,00fh,003h,004h,003h,000h,0fdh,003h,00fh,001h,001h,001h,026h,012h	; 3230
	defb 018h,000h,000h,000h,000h,000h,01fh,01bh,01fh,01eh,00fh,007h,006h,007h,000h,00ah	; 3240
	defb 000h,000h,008h,008h,00fh,00fh,00ah,006h,006h,007h,000h,000h,000h,000h,000h,000h	; 3250
	defb 000h,000h,000h,000h,000h,000h,014h,00fh,002h,003h,001h,0ffh,0ffh,001h,005h,000h	; 3260
	defb 001h,005h,01eh,019h,028h,00ah,000h,001h,000h,000h,01ch,01ch,01ch,01ch,00ch,00eh	; 3270
	defb 008h,008h,008h,008h,005h,005h,008h,005h,008h,008h,005h,005h,005h,004h,000h,000h	; 3280
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 3290
	defb 000h,000h,006h,000h,001h,001h,01eh,008h,023h,000h,000h,000h,000h,000h,01fh,01fh	; 32A0
	defb 01fh,01fh,002h,006h,002h,007h,005h,005h,009h,008h,001h,001h,000h,008h,004h,005h	; 32B0
	defb 002h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,032h,002h	; 32C0
; MusicTable [C] address of each tune, from code $20
MusicTable:
	defb 014h,055h,07dh,055h,0d2h,05eh,0dah,066h,020h,077h,0cbh,07dh,02eh,08ah,068h,094h	; 32D0
	defb 011h,096h,000h,000h,000h,000h,019h,09eh,002h,0a6h,09dh,0afh,0fah,0b0h,0c8h,0b2h	; 32E0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 32F0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3300
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3310
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3320
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3330
	defb 082h,0bch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,08dh,0cbh	; 3340
; SsgEffectTable [C] address of each SSG effect, from code $60
SsgEffectTable:
	defb 098h,036h,08ah,039h,0a1h,03bh,040h,03ch,032h,03fh,0d1h,03fh,0a4h,040h,053h,041h	; 3350
	defb 0bah,041h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3360
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3370
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,059h,042h	; 3380
; MusicData [I] tunes and SSG effects
; the bytes come from the dump (build/m1_music.bin)
	incbin "build/m1_music.bin"
; EffectBank18Allowed [C] bitmap: numbers that command $18 accepts
EffectBank18Allowed:
	defb 000h,000h,000h,000h,000h,000h,0fch,000h,0f0h,000h,007h,0ffh,0ffh,0ffh,0feh,000h	; 42FB
	defb 000h,00fh,0ffh,0ffh,0ffh,0bfh,07fh,0ffh,0ffh,0ffh,0f8h,0ffh,0ffh,0ffh,000h,000h	; 430B
; EffectBank18 [C] records of 11 bytes: priority, start, end, repeats, repeat start and end, volume and side
EffectBank18:
	defb 00ah,000h,000h,009h,000h,000h,000h,000h,0ffh,0ffh,0d0h,00ah,000h,000h,009h,000h	; 431B
	defb 000h,000h,000h,0ffh,0ffh,094h,00ah,000h,000h,009h,000h,000h,000h,000h,0ffh,0ffh	; 432B
	defb 054h,00ah,00ah,000h,017h,000h,000h,000h,000h,0ffh,0ffh,0d2h,00ah,00ah,000h,017h	; 433B
	defb 000h,000h,000h,000h,0ffh,0ffh,096h,00ah,00ah,000h,017h,000h,000h,000h,000h,0ffh	; 434B
	defb 0ffh,056h,005h,0c6h,017h,0e2h,017h,000h,000h,000h,0ffh,0ffh,0dbh,005h,0c6h,017h	; 435B
	defb 0e2h,017h,000h,000h,000h,0ffh,0ffh,09fh,005h,0c6h,017h,0e2h,017h,000h,000h,000h	; 436B
	defb 0ffh,0ffh,05fh,003h,018h,000h,02ch,000h,000h,000h,000h,0ffh,0ffh,0deh,003h,018h	; 437B
	defb 000h,02ch,000h,000h,000h,000h,0ffh,0ffh,09fh,003h,018h,000h,02ch,000h,000h,000h	; 438B
	defb 000h,0ffh,0ffh,05fh,003h,02dh,000h,054h,000h,000h,000h,000h,0ffh,0ffh,0dch,003h	; 439B
	defb 02dh,000h,054h,000h,000h,000h,000h,0ffh,0ffh,09fh,003h,02dh,000h,054h,000h,000h	; 43AB
	defb 000h,000h,0ffh,0ffh,05fh,00fh,055h,000h,061h,000h,000h,000h,000h,0ffh,0ffh,0d7h	; 43BB
	defb 00fh,055h,000h,061h,000h,000h,000h,000h,0ffh,0ffh,098h,00fh,055h,000h,061h,000h	; 43CB
	defb 000h,000h,000h,0ffh,0ffh,058h,00ah,062h,000h,070h,000h,000h,000h,000h,0ffh,0ffh	; 43DB
	defb 0d5h,00ah,062h,000h,070h,000h,000h,000h,000h,0ffh,0ffh,099h,00ah,062h,000h,070h	; 43EB
	defb 000h,000h,000h,000h,0ffh,0ffh,059h,00ah,0cch,013h,0edh,013h,000h,000h,000h,0ffh	; 43FB
	defb 0ffh,0d7h,00ah,0cch,013h,0edh,013h,000h,000h,000h,0ffh,0ffh,09bh,00ah,0cch,013h	; 440B
	defb 0edh,013h,000h,000h,000h,0ffh,0ffh,05bh,00ah,071h,000h,086h,000h,000h,000h,000h	; 441B
	defb 0ffh,0ffh,0d7h,00ah,071h,000h,086h,000h,000h,000h,000h,0ffh,0ffh,09bh,00ah,071h	; 442B
	defb 000h,086h,000h,000h,000h,000h,0ffh,0ffh,05bh,00fh,0edh,015h,0fdh,015h,000h,000h	; 443B
	defb 000h,0ffh,0ffh,0ceh,00fh,0edh,015h,0fdh,015h,000h,000h,000h,0ffh,0ffh,092h,00fh	; 444B
	defb 0edh,015h,0fdh,015h,000h,000h,000h,0ffh,0ffh,052h,005h,087h,000h,091h,000h,000h	; 445B
	defb 000h,000h,0ffh,0ffh,0d4h,005h,087h,000h,091h,000h,000h,000h,000h,0ffh,0ffh,098h	; 446B
	defb 005h,087h,000h,091h,000h,000h,000h,000h,0ffh,0ffh,058h,003h,092h,000h,0bch,000h	; 447B
	defb 000h,000h,000h,0ffh,0ffh,0dbh,003h,092h,000h,0bch,000h,000h,000h,000h,0ffh,0ffh	; 448B
	defb 09fh,003h,092h,000h,0bch,000h,000h,000h,000h,0ffh,0ffh,05fh,005h,0bdh,000h,0d9h	; 449B
	defb 000h,000h,000h,000h,0ffh,0ffh,0dbh,005h,0bdh,000h,0d9h,000h,000h,000h,000h,0ffh	; 44AB
	defb 0ffh,09fh,005h,0bdh,000h,0d9h,000h,000h,000h,000h,0ffh,0ffh,05fh,00fh,0dah,000h	; 44BB
	defb 0fbh,000h,000h,000h,000h,0ffh,0ffh,0d9h,00fh,0dah,000h,0fbh,000h,000h,000h,000h	; 44CB
	defb 0ffh,0ffh,09dh,00fh,0dah,000h,0fbh,000h,000h,000h,000h,0ffh,0ffh,05dh,006h,0fch	; 44DB
	defb 000h,020h,001h,000h,000h,000h,0ffh,0ffh,0d9h,006h,0fch,000h,020h,001h,000h,000h	; 44EB
	defb 000h,0ffh,0ffh,09dh,006h,0fch,000h,020h,001h,000h,000h,000h,0ffh,0ffh,05dh,002h	; 44FB
	defb 021h,001h,03fh,001h,000h,000h,000h,0ffh,0ffh,0d7h,00ah,040h,001h,059h,001h,000h	; 450B
	defb 000h,000h,0ffh,0ffh,0dah,00ah,040h,001h,059h,001h,000h,000h,000h,0ffh,0ffh,09eh	; 451B
	defb 005h,0cbh,001h,0eah,001h,000h,000h,000h,0ffh,0ffh,0dah,005h,0cbh,001h,0eah,001h	; 452B
	defb 000h,000h,000h,0ffh,0ffh,09eh,005h,0cbh,001h,0eah,001h,000h,000h,000h,0ffh,0ffh	; 453B
	defb 05eh,005h,0a0h,017h,0c5h,017h,000h,000h,000h,0ffh,0ffh,0dah,005h,0a0h,017h,0c5h	; 454B
	defb 017h,000h,000h,000h,0ffh,0ffh,09eh,005h,0a0h,017h,0c5h,017h,000h,000h,000h,0ffh	; 455B
	defb 0ffh,05eh,005h,000h,002h,014h,002h,000h,000h,000h,0ffh,0ffh,0dch,005h,000h,002h	; 456B
	defb 014h,002h,000h,000h,000h,0ffh,0ffh,09fh,005h,000h,002h,014h,002h,000h,000h,000h	; 457B
	defb 0ffh,0ffh,05fh,005h,015h,002h,032h,002h,000h,000h,000h,0ffh,0ffh,0d8h,005h,015h	; 458B
	defb 002h,032h,002h,000h,000h,000h,0ffh,0ffh,09ch,005h,015h,002h,032h,002h,000h,000h	; 459B
	defb 000h,0ffh,0ffh,05ch,000h,0f9h,016h,04dh,017h,000h,000h,000h,0ffh,0ffh,0d8h,00fh	; 45AB
	defb 0a5h,005h,0e0h,005h,000h,000h,000h,0ffh,0ffh,0d0h,005h,0a5h,005h,0e0h,005h,000h	; 45BB
	defb 000h,000h,0ffh,0ffh,09ch,005h,0a5h,005h,0e0h,005h,000h,000h,000h,0ffh,0ffh,05ch	; 45CB
	defb 005h,096h,002h,0a4h,002h,000h,000h,000h,0ffh,0ffh,0d0h,003h,0a5h,002h,0dfh,002h	; 45DB
	defb 000h,000h,000h,0ffh,0ffh,0dbh,005h,0e0h,002h,0edh,002h,000h,000h,000h,0ffh,0ffh	; 45EB
	defb 0d9h,005h,0eeh,002h,015h,003h,000h,000h,000h,0ffh,0ffh,0d7h,000h,016h,003h,029h	; 45FB
	defb 003h,000h,000h,000h,0ffh,0ffh,0d8h,000h,02ah,003h,03ch,003h,000h,000h,000h,0ffh	; 460B
	defb 0ffh,0d8h,000h,03dh,003h,04dh,003h,000h,000h,000h,0ffh,0ffh,0d8h,000h,04eh,003h	; 461B
	defb 063h,003h,000h,000h,000h,0ffh,0ffh,0d8h,000h,064h,003h,07eh,003h,000h,000h,000h	; 462B
	defb 0ffh,0ffh,0d8h,000h,07fh,003h,098h,003h,000h,000h,000h,0ffh,0ffh,0d8h,000h,099h	; 463B
	defb 003h,0a5h,003h,000h,000h,000h,0ffh,0ffh,0d8h,000h,0b6h,003h,0edh,003h,0ffh,0b6h	; 464B
	defb 003h,0edh,003h,0d8h,000h,0eeh,003h,0ffh,003h,000h,000h,000h,0ffh,0ffh,0d8h,000h	; 465B
	defb 0e1h,005h,0eah,005h,000h,000h,000h,0ffh,0ffh,0d8h,00fh,0e1h,005h,0eah,005h,000h	; 466B
	defb 000h,000h,0ffh,0ffh,0d0h,008h,000h,004h,00dh,004h,000h,000h,000h,0ffh,0ffh,0d8h	; 467B
	defb 000h,092h,015h,09ah,015h,000h,000h,000h,0ffh,0ffh,0d8h,000h,09bh,015h,0adh,015h	; 468B
	defb 000h,000h,000h,0ffh,0ffh,0d8h,000h,0cfh,00dh,0e8h,00dh,000h,000h,000h,0ffh,0ffh	; 469B
	defb 0d8h,000h,0e9h,00dh,0fdh,00dh,000h,000h,000h,0ffh,0ffh,0d8h,000h,033h,004h,04eh	; 46AB
	defb 004h,000h,000h,000h,0ffh,0ffh,0d8h,005h,04fh,004h,081h,004h,000h,000h,000h,0ffh	; 46BB
	defb 0ffh,0d9h,005h,04fh,004h,081h,004h,000h,000h,000h,0ffh,0ffh,09fh,005h,04fh,004h	; 46CB
	defb 081h,004h,000h,000h,000h,0ffh,0ffh,05fh,005h,082h,004h,0afh,004h,000h,000h,000h	; 46DB
	defb 0ffh,0ffh,0d4h,005h,0b0h,004h,0dbh,004h,000h,000h,000h,0ffh,0ffh,0d6h,006h,050h	; 46EB
	defb 002h,064h,002h,000h,000h,000h,0ffh,0ffh,0d9h,005h,065h,002h,08eh,002h,000h,000h	; 46FB
	defb 000h,0ffh,0ffh,0d7h,005h,08fh,002h,095h,002h,000h,000h,000h,0ffh,0ffh,0d6h,005h	; 470B
	defb 0dch,004h,00dh,005h,000h,000h,000h,0ffh,0ffh,0d0h,005h,0dbh,004h,00dh,005h,000h	; 471B
	defb 000h,000h,0ffh,0ffh,094h,005h,0dch,004h,00dh,005h,000h,000h,000h,0ffh,0ffh,054h	; 472B
	defb 003h,00eh,005h,033h,005h,000h,000h,000h,0ffh,0ffh,0d9h,003h,00eh,005h,033h,005h	; 473B
	defb 000h,000h,000h,0ffh,0ffh,09dh,005h,00eh,005h,033h,005h,000h,000h,000h,0ffh,0ffh	; 474B
	defb 05dh,005h,034h,005h,083h,005h,000h,000h,000h,0ffh,0ffh,0d4h,004h,084h,005h,0a4h	; 475B
	defb 005h,000h,000h,000h,0ffh,0ffh,0dbh,004h,084h,005h,0a4h,005h,000h,000h,000h,0ffh	; 476B
	defb 0ffh,09fh,004h,084h,005h,0a4h,005h,000h,000h,000h,0ffh,0ffh,05fh,001h,000h,006h	; 477B
	defb 03ch,006h,000h,000h,000h,0ffh,0ffh,0d5h,001h,03dh,006h,068h,006h,0ffh,03dh,006h	; 478B
	defb 068h,006h,0d6h,001h,069h,006h,0b8h,006h,000h,000h,000h,0ffh,0ffh,0d2h,001h,0b9h	; 479B
	defb 006h,0ebh,006h,0ffh,0b9h,006h,0ebh,006h,0d7h,005h,0ech,006h,015h,007h,000h,000h	; 47AB
	defb 000h,0ffh,0ffh,0d4h,005h,0ech,006h,015h,007h,000h,000h,000h,0ffh,0ffh,098h,005h	; 47BB
	defb 0ech,006h,015h,007h,000h,000h,000h,0ffh,0ffh,058h,001h,016h,007h,047h,007h,0ffh	; 47CB
	defb 016h,007h,047h,007h,0d6h,008h,048h,007h,085h,007h,000h,000h,000h,0ffh,0ffh,0cfh	; 47DB
	defb 005h,086h,007h,0eah,007h,000h,000h,000h,0ffh,0ffh,0dbh,005h,000h,008h,019h,008h	; 47EB
	defb 000h,000h,000h,0ffh,0ffh,0d5h,005h,000h,008h,019h,008h,000h,000h,000h,0ffh,0ffh	; 47FB
	defb 099h,005h,000h,008h,019h,008h,000h,000h,000h,0ffh,0ffh,059h,005h,01ah,008h,036h	; 480B
	defb 008h,000h,000h,000h,0ffh,0ffh,0dbh,005h,01ah,008h,036h,008h,000h,000h,000h,0ffh	; 481B
	defb 0ffh,09eh,005h,01ah,008h,036h,008h,000h,000h,000h,0ffh,0ffh,05eh,000h,037h,008h	; 482B
	defb 03ch,008h,000h,000h,000h,0ffh,0ffh,0dah,000h,03dh,008h,041h,008h,000h,000h,000h	; 483B
	defb 0ffh,0ffh,0dah,000h,042h,008h,085h,008h,000h,000h,000h,0ffh,0ffh,0dah,000h,086h	; 484B
	defb 008h,0e0h,008h,000h,000h,000h,0ffh,0ffh,0dah,000h,0a6h,003h,0b5h,003h,000h,000h	; 485B
	defb 000h,0ffh,0ffh,0d8h,000h,0ebh,007h,0f3h,007h,000h,000h,000h,0ffh,0ffh,0dbh,000h	; 486B
	defb 0f4h,007h,0fch,007h,000h,000h,000h,0ffh,0ffh,0dbh,000h,028h,015h,040h,015h,000h	; 487B
	defb 000h,000h,0ffh,0ffh,0d8h,000h,0e1h,008h,0fbh,008h,000h,000h,000h,0ffh,0ffh,0d8h	; 488B
	defb 000h,041h,015h,05ch,015h,000h,000h,000h,0ffh,0ffh,0d8h,000h,0fch,008h,016h,009h	; 489B
	defb 000h,000h,000h,0ffh,0ffh,0d8h,000h,017h,009h,02fh,009h,000h,000h,000h,0ffh,0ffh	; 48AB
	defb 0d8h,000h,030h,009h,04ah,009h,000h,000h,000h,0ffh,0ffh,0d8h,000h,04bh,009h,063h	; 48BB
	defb 009h,000h,000h,000h,0ffh,0ffh,0d8h,000h,064h,009h,07bh,009h,000h,000h,000h,0ffh	; 48CB
	defb 0ffh,0d8h,000h,07ch,009h,094h,009h,000h,000h,000h,0ffh,0ffh,0d8h,000h,05dh,015h	; 48DB
	defb 076h,015h,000h,000h,000h,0ffh,0ffh,0d8h,000h,095h,009h,0afh,009h,000h,000h,000h	; 48EB
	defb 0ffh,0ffh,0d8h,000h,0b0h,009h,0c8h,009h,000h,000h,000h,0ffh,0ffh,0d8h,000h,077h	; 48FB
	defb 015h,091h,015h,000h,000h,000h,0ffh,0ffh,0d8h,000h,0c9h,009h,0efh,009h,000h,000h	; 490B
	defb 000h,0ffh,0ffh,0d8h,005h,0b3h,013h,0cbh,013h,000h,000h,000h,0ffh,0ffh,0dbh,005h	; 491B
	defb 0b3h,013h,0cbh,013h,000h,000h,000h,0ffh,0ffh,09eh,005h,0b3h,013h,0cbh,013h,000h	; 492B
	defb 000h,000h,0ffh,0ffh,05eh,003h,014h,00ah,03eh,00ah,000h,000h,000h,0ffh,0ffh,0dbh	; 493B
	defb 003h,014h,00ah,03eh,00ah,000h,000h,000h,0ffh,0ffh,09fh,003h,014h,00ah,03eh,00ah	; 494B
	defb 000h,000h,000h,0ffh,0ffh,05fh,006h,03fh,00ah,05ch,00ah,000h,000h,000h,0ffh,0ffh	; 495B
	defb 0dah,006h,03fh,00ah,05ch,00ah,000h,000h,000h,0ffh,0ffh,09eh,006h,03fh,00ah,05ch	; 496B
	defb 00ah,000h,000h,000h,0ffh,0ffh,05eh,005h,05dh,00ah,0a7h,00ah,000h,000h,000h,0ffh	; 497B
	defb 0ffh,0dfh,008h,0a8h,00ah,0beh,00ah,000h,000h,000h,0ffh,0ffh,0dah,008h,0a8h,00ah	; 498B
	defb 0beh,00ah,000h,000h,000h,0ffh,0ffh,09eh,008h,0a8h,00ah,0beh,00ah,000h,000h,000h	; 499B
	defb 0ffh,0ffh,05eh,005h,0bfh,00ah,0e4h,00ah,000h,000h,000h,0ffh,0ffh,0dfh,005h,0e5h	; 49AB
	defb 00ah,00bh,00bh,000h,000h,000h,0ffh,0ffh,0d3h,00ah,00ch,00bh,01ah,00bh,000h,000h	; 49BB
	defb 000h,0ffh,0ffh,0d3h,007h,01bh,00bh,06ah,00bh,000h,000h,000h,0ffh,0ffh,0d0h,00ah	; 49CB
	defb 06bh,00bh,08eh,00bh,000h,000h,000h,0ffh,0ffh,0d4h,00ah,08fh,00bh,0a6h,00bh,000h	; 49DB
	defb 000h,000h,0ffh,0ffh,0d0h,005h,0a7h,00bh,0dfh,00bh,000h,000h,000h,0ffh,0ffh,0dbh	; 49EB
	defb 005h,000h,00ch,043h,00ch,000h,000h,000h,0ffh,0ffh,0d3h,003h,044h,00ch,0c3h,00ch	; 49FB
	defb 000h,000h,000h,0ffh,0ffh,0d4h,003h,0c4h,00ch,05ch,00dh,000h,000h,000h,0ffh,0ffh	; 4A0B
	defb 0d8h,005h,05dh,00dh,07fh,00dh,000h,000h,000h,0ffh,0ffh,0d4h,005h,05dh,00dh,07fh	; 4A1B
	defb 00dh,000h,000h,000h,0ffh,0ffh,098h,005h,05dh,00dh,07fh,00dh,000h,000h,000h,0ffh	; 4A2B
	defb 0ffh,058h,00ah,00eh,004h,032h,004h,000h,000h,000h,0ffh,0ffh,0d6h,008h,080h,00dh	; 4A3B
	defb 09ch,00dh,000h,000h,000h,0ffh,0ffh,0d2h,001h,000h,00eh,071h,00eh,0ffh,000h,00eh	; 4A4B
	defb 06eh,00eh,0d3h,000h,0e1h,016h,0f8h,016h,000h,000h,000h,0ffh,0ffh,0d8h,002h,072h	; 4A5B
	defb 00eh,094h,00eh,000h,000h,000h,0ffh,0ffh,0dbh,001h,095h,00eh,0bah,00eh,0ffh,095h	; 4A6B
	defb 00eh,0bah,00eh,0d3h,003h,0bbh,00eh,0d3h,00eh,000h,000h,000h,0ffh,0ffh,0d9h,008h	; 4A7B
	defb 0d4h,00eh,0eeh,00eh,000h,000h,000h,0ffh,0ffh,0d9h,008h,0efh,00eh,00ch,00fh,000h	; 4A8B
	defb 000h,000h,0ffh,0ffh,0d2h,005h,00dh,00fh,033h,00fh,000h,000h,000h,0ffh,0ffh,0dah	; 4A9B
	defb 001h,04eh,017h,09fh,017h,000h,000h,000h,0ffh,0ffh,0d8h,008h,034h,00fh,061h,00fh	; 4AAB
	defb 000h,000h,000h,0ffh,0ffh,0dah,008h,062h,00fh,091h,00fh,000h,000h,000h,0ffh,0ffh	; 4ABB
	defb 0d0h,006h,092h,00fh,0bfh,00fh,000h,000h,000h,0ffh,0ffh,0d2h,00ah,0c0h,00fh,0f3h	; 4ACB
	defb 00fh,000h,000h,000h,0ffh,0ffh,0dah,005h,000h,010h,016h,010h,000h,000h,000h,0ffh	; 4ADB
	defb 0ffh,0d5h,005h,017h,010h,047h,010h,000h,000h,000h,0ffh,0ffh,0d8h,00fh,048h,010h	; 4AEB
	defb 059h,010h,000h,000h,000h,0ffh,0ffh,0cch,00fh,048h,010h,059h,010h,000h,000h,000h	; 4AFB
	defb 0ffh,0ffh,090h,00fh,048h,010h,059h,010h,000h,000h,000h,0ffh,0ffh,050h,001h,05ah	; 4B0B
	defb 010h,09ch,010h,0ffh,068h,010h,07fh,010h,0cfh,001h,09dh,010h,0e9h,010h,0ffh,0aah	; 4B1B
	defb 010h,0bfh,010h,0d2h,004h,0eah,010h,0feh,010h,000h,000h,000h,0ffh,0ffh,0d8h,000h	; 4B2B
	defb 0ffh,010h,049h,011h,000h,000h,000h,0ffh,0ffh,0dfh,004h,04ah,011h,064h,011h,000h	; 4B3B
	defb 000h,000h,0ffh,0ffh,0dbh,004h,04ah,011h,064h,011h,000h,000h,000h,0ffh,0ffh,09fh	; 4B4B
	defb 004h,04ah,011h,064h,011h,000h,000h,000h,0ffh,0ffh,05fh,004h,0e0h,00bh,0ffh,00bh	; 4B5B
	defb 000h,000h,000h,0ffh,0ffh,0dbh,004h,0e0h,00bh,0ffh,00bh,000h,000h,000h,0ffh,0ffh	; 4B6B
	defb 09fh,004h,0e0h,00bh,0ffh,00bh,000h,000h,000h,0ffh,0ffh,05fh,003h,065h,011h,085h	; 4B7B
	defb 011h,000h,000h,000h,0ffh,0ffh,0dfh,003h,086h,011h,0b4h,011h,000h,000h,000h,0ffh	; 4B8B
	defb 0ffh,0dfh,003h,0b5h,011h,0d9h,011h,000h,000h,000h,0ffh,0ffh,0dfh,003h,092h,016h	; 4B9B
	defb 0e0h,016h,000h,000h,000h,0ffh,0ffh,0dch,003h,000h,012h,037h,012h,000h,000h,000h	; 4BAB
	defb 0ffh,0ffh,0ddh,003h,038h,012h,06eh,012h,000h,000h,000h,0ffh,0ffh,0deh,004h,06fh	; 4BBB
	defb 012h,08ch,012h,000h,000h,000h,0ffh,0ffh,0deh,000h,08dh,012h,0c1h,012h,000h,000h	; 4BCB
	defb 000h,0ffh,0ffh,0dfh,004h,0c2h,012h,0d9h,012h,000h,000h,000h,0ffh,0ffh,0ddh,000h	; 4BDB
	defb 0dah,012h,004h,013h,000h,000h,000h,0ffh,0ffh,0dfh,004h,0ebh,005h,0ffh,005h,000h	; 4BEB
	defb 000h,000h,0ffh,0ffh,0dfh,000h,005h,013h,02ah,013h,000h,000h,000h,0ffh,0ffh,0dch	; 4BFB
	defb 004h,000h,00ah,013h,00ah,000h,000h,000h,0ffh,0ffh,0dfh,000h,0dah,011h,0feh,011h	; 4C0B
	defb 000h,000h,000h,0ffh,0ffh,0dfh,004h,02bh,013h,046h,013h,000h,000h,000h,0ffh,0ffh	; 4C1B
	defb 0dch,000h,047h,013h,08ch,013h,000h,000h,000h,0ffh,0ffh,0dfh,009h,000h,014h,01ah	; 4C2B
	defb 014h,000h,000h,000h,0ffh,0ffh,0dfh,008h,01bh,014h,045h,014h,000h,000h,000h,0ffh	; 4C3B
	defb 0ffh,0d6h,008h,046h,014h,08dh,014h,000h,000h,000h,0ffh,0ffh,0d6h,008h,08eh,014h	; 4C4B
	defb 0b1h,014h,000h,000h,000h,0ffh,0ffh,0d7h,00fh,0b2h,014h,0d4h,014h,000h,000h,000h	; 4C5B
	defb 0ffh,0ffh,0d4h,008h,0d5h,014h,004h,015h,000h,000h,000h,0ffh,0ffh,0d6h,006h,005h	; 4C6B
	defb 015h,027h,015h,000h,000h,000h,0ffh,0ffh,0d9h,008h,034h,016h,091h,016h,000h,000h	; 4C7B
	defb 000h,0ffh,0ffh,0d9h,005h,08dh,013h,0b2h,013h,000h,000h,000h,0ffh,0ffh,0d4h,008h	; 4C8B
	defb 09dh,00dh,0b4h,00dh,000h,000h,000h,0ffh,0ffh,0d4h,008h,0b5h,00dh,0ceh,00dh,000h	; 4C9B
	defb 000h,000h,0ffh,0ffh,0d7h,00ah,040h,001h,059h,001h,000h,000h,000h,0ffh,0ffh,05eh	; 4CAB
	defb 005h,05ah,001h,095h,001h,000h,000h,000h,0ffh,0ffh,0d5h,006h,096h,001h,0a2h,001h	; 4CBB
	defb 000h,000h,000h,0ffh,0ffh,0d7h,005h,0a3h,001h,0cah,001h,000h,000h,000h,0ffh,0ffh	; 4CCB
	defb 0dch,005h,0a3h,001h,0cah,001h,000h,000h,000h,0ffh,0ffh,09fh,005h,0a3h,001h,0cah	; 4CDB
	defb 001h,000h,000h,000h,0ffh,0ffh,05fh,005h,000h,002h,014h,002h,000h,000h,000h,0ffh	; 4CEB
	defb 0ffh,0dch,005h,000h,002h,014h,002h,000h,000h,000h,0ffh,0ffh,09fh,005h,000h,002h	; 4CFB
	defb 014h,002h,000h,000h,000h,0ffh,0ffh,05fh,005h,015h,002h,032h,002h,000h,000h,000h	; 4D0B
	defb 0ffh,0ffh,0d0h,005h,015h,002h,032h,002h,000h,000h,000h,0ffh,0ffh,094h,005h,015h	; 4D1B
	defb 002h,032h,002h,000h,000h,000h,0ffh,0ffh,054h,006h,033h,002h,04fh,002h,000h,000h	; 4D2B
	defb 000h,0ffh,0ffh,0d4h,00ah,0aeh,015h,0ech,015h,000h,000h,000h,0ffh,0ffh,0d1h,005h	; 4D3B
	defb 01ah,016h,033h,016h,000h,000h,000h,0ffh,0ffh,0d4h,006h,0f0h,009h,0fbh,009h,000h	; 4D4B
	defb 000h,000h,0ffh,0ffh,0d0h,005h,0a5h,005h,0e0h,005h,000h,000h,000h,0ffh,0ffh,0d8h	; 4D5B
; EffectSequenceTable [C] address of each small sequence
EffectSequenceTable:
	defb 090h,033h,0bbh,033h,0ebh,033h,005h,034h,01fh,034h,038h,034h,08fh,034h,0bbh,034h	; 4D6B
	defb 0eeh,034h,02fh,035h,073h,035h,0a3h,035h,0d3h,035h,039h,036h	; 4D7B
; VoiceBank19Allowed [C] bitmap: numbers that command $19 accepts
VoiceBank19Allowed:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4D87
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4D97
; VoiceBank19 [C] records of 26 bytes for ADPCM-B
VoiceBank19:
	defb 000h,000h,018h,030h,018h,000h,000h,018h,000h,018h,05ah,037h,080h,000h,030h,000h	; 4DA7
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,031h,018h,065h,018h,000h	; 4DB7
	defb 000h,018h,000h,018h,05ah,037h,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; 4DC7
	defb 000h,000h,000h,000h,000h,066h,018h,0c4h,018h,000h,000h,018h,000h,018h,05ah,037h	; 4DD7
	defb 080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c5h	; 4DE7
	defb 018h,051h,019h,000h,000h,018h,000h,018h,0b3h,06eh,080h,000h,030h,000h,000h,000h	; 4DF7
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ah,0deh,01ah,000h,000h,018h	; 4E07
	defb 000h,018h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4E17
	defb 000h,000h,000h,0dfh,01ah,024h,01bh,000h,000h,018h,000h,018h,0b3h,06eh,080h,000h	; 4E27
	defb 030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,025h,01bh,059h	; 4E37
	defb 01bh,000h,000h,018h,000h,018h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h	; 4E47
	defb 000h,000h,000h,000h,000h,000h,000h,05ah,01bh,092h,01bh,000h,000h,018h,000h,018h	; 4E57
	defb 0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4E67
	defb 000h,093h,01bh,0d5h,01bh,000h,000h,018h,000h,018h,0b3h,06eh,080h,000h,030h,000h	; 4E77
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ch,037h,01ch,000h	; 4E87
	defb 000h,018h,000h,018h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; 4E97
	defb 000h,000h,000h,000h,000h,038h,01ch,077h,01ch,000h,000h,018h,000h,018h,0b3h,06eh	; 4EA7
	defb 080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,052h	; 4EB7
	defb 019h,060h,019h,000h,000h,018h,000h,018h,05ah,037h,080h,000h,030h,000h,000h,000h	; 4EC7
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,01ch,0d0h,01ch,000h,000h,018h	; 4ED7
	defb 000h,018h,05ah,037h,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4EE7
	defb 000h,000h,000h,0d1h,01ch,0dah,01ch,000h,000h,018h,000h,018h,05ah,037h,080h,000h	; 4EF7
	defb 030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0dbh,01ch,0e3h	; 4F07
	defb 01ch,000h,000h,018h,000h,018h,05ah,037h,080h,000h,030h,000h,000h,000h,000h,000h	; 4F17
	defb 000h,000h,000h,000h,000h,000h,000h,0e4h,01ch,0fch,01ch,000h,000h,018h,000h,018h	; 4F27
	defb 05ah,037h,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4F37
	defb 000h,0fdh,01ch,013h,01dh,000h,000h,018h,000h,018h,05ah,037h,080h,000h,030h,000h	; 4F47
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,01dh,09ch,01dh,000h	; 4F57
	defb 000h,018h,000h,018h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; 4F67
	defb 000h,000h,000h,000h,000h,000h,01eh,078h,01eh,000h,000h,018h,000h,018h,0b3h,06eh	; 4F77
	defb 080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,079h	; 4F87
	defb 01eh,003h,01fh,000h,000h,018h,000h,018h,0b3h,06eh,080h,000h,030h,000h,000h,000h	; 4F97
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,01fh,01dh,01fh,000h,000h,018h	; 4FA7
	defb 000h,018h,0e7h,024h,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4FB7
	defb 000h,000h,000h,01eh,01fh,03ah,01fh,000h,000h,018h,000h,018h,0e7h,024h,080h,000h	; 4FC7
	defb 030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03bh,01fh,056h	; 4FD7
	defb 01fh,000h,000h,018h,000h,018h,0e7h,024h,080h,000h,030h,000h,000h,000h,000h,000h	; 4FE7
	defb 000h,000h,000h,000h,000h,000h,000h,057h,01fh,073h,01fh,000h,000h,018h,000h,018h	; 4FF7
	defb 0e7h,024h,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5007
	defb 000h,074h,01fh,08dh,01fh,000h,000h,018h,000h,018h,0e7h,024h,080h,000h,030h,000h	; 5017
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,08eh,01fh,0b1h,01fh,000h	; 5027
	defb 000h,018h,000h,018h,0e7h,024h,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; 5037
	defb 000h,000h,000h,000h,000h,0b2h,01fh,0e9h,01fh,000h,000h,018h,000h,018h,0e7h,024h	; 5047
	defb 080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0eah	; 5057
	defb 01fh,0f9h,01fh,000h,000h,018h,000h,018h,0e7h,024h,080h,000h,030h,000h,000h,000h	; 5067
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5077
; VoiceSequenceTable [I] address of each small sequence of ADPCM-B samples, for numbers $F0 and up: empty in this game
VoiceSequenceTable:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 507F
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 508F
; VoiceNumbersOld [I] first form of VoiceNumbers: only the routine at $07BA reads it and nothing calls that
VoiceNumbersOld:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 509F
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh,01fh	; 50AF
	defb 020h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh	; 50BF
	defb 030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh	; 50CF
dat_50DF:
	defb 0b5h,014h,000h,000h,000h,000h,000h,000h,085h,013h,0f0h,015h,0b4h,018h,000h,000h	; 50DF
	defb 000h,000h,000h,000h,04bh,017h,02ch,01ah,000h,000h,000h,000h,000h,000h,000h,000h	; 50EF
	defb 08dh,029h,069h,01dh,0fch,020h,000h,000h,035h,027h,0f2h,02bh,069h,031h,000h,000h	; 50FF
	defb 000h,000h,000h,000h,0b5h,02eh,02eh,034h,0b5h,01bh,025h,01fh,0f0h,022h,000h,025h	; 510F
	defb 0e5h,052h,0bch,03ah,0d8h,041h,000h,000h,065h,04eh,0c5h,057h,076h,062h,000h,000h	; 511F
	defb 000h,000h,000h,000h,000h,05dh,065h,068h,05ah,037h,030h,03eh,0b7h,045h,0ech,049h	; 512F
	defb 0d8h,0a5h,035h,075h,068h,083h,000h,000h,060h,09ch,0c4h,0aeh,065h,0c4h,000h,000h	; 513F
	defb 000h,000h,000h,000h,0eah,0b9h,00fh,0d0h,089h,06eh,020h,07ch,0cch,08bh,0dah,093h	; 514F
	defb 0fch,0dch,0b9h,0f7h	; 515F
dat_5163:
	defb 00fh,00fh,00fh,01fh,01fh,01fh,01fh,01fh,000h,000h,000h,020h,020h,020h,020h,020h	; 5163
	defb 001h,001h,001h,021h,021h,021h,021h,021h,002h,002h,002h,022h,022h,022h,022h,022h	; 5173
	defb 015h,015h,015h,023h,023h,023h,023h,023h,005h,005h,005h,005h,005h,005h,005h,005h	; 5183
	defb 006h,006h,006h,006h,006h,006h,006h,006h,007h,007h,007h,007h,007h,007h,007h,007h	; 5193
	defb 010h,010h,010h,010h,010h,010h,010h,010h,006h,006h,006h,006h,006h,006h,006h,006h	; 51A3
	defb 007h,007h,007h,007h,007h,007h,007h,007h,009h,009h,009h,009h,009h,009h,009h,009h	; 51B3
	defb 012h,012h,012h,012h,012h,012h,012h,012h,03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 51C3
	defb 03dh,03dh,03dh,03dh,03dh,03dh,03dh,03dh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh	; 51D3
	defb 045h,045h,045h,045h,045h,045h,045h,045h,040h,040h,040h,041h,041h,041h,041h,041h	; 51E3
	defb 042h,042h,042h,043h,043h,043h,043h,043h,044h,044h,044h,044h,044h,044h,044h,044h	; 51F3
	defb 045h,045h,045h,045h,045h,045h,045h,045h,046h,046h,046h,046h,046h,046h,046h,046h	; 5203
dat_5213:
	defb 08dh,029h,069h,01dh,0fch,020h,000h,000h,035h,027h,0f2h,02bh,069h,031h,000h,000h	; 5213
	defb 000h,000h,000h,000h,0b5h,02eh,02eh,034h,0b5h,01bh,025h,01fh,0f0h,022h,000h,025h	; 5223
	defb 0e5h,052h,0bch,03ah,0d8h,041h,000h,000h,065h,04eh,0c5h,057h,076h,062h,000h,000h	; 5233
	defb 000h,000h,000h,000h,000h,05dh,065h,068h,05ah,037h,030h,03eh,0b7h,045h,0ech,049h	; 5243
	defb 0d8h,0a5h,035h,075h,068h,083h,0fch,0dch,060h,09ch,0c4h,0aeh,065h,0c4h,000h,000h	; 5253
	defb 000h,000h,000h,000h,0eah,0b9h,00fh,0d0h,089h,06eh,020h,07ch,0cch,08bh,0dah,093h	; 5263
	defb 08dh,029h,069h,01dh,0fch,020h,000h,000h,035h,027h,0f2h,02bh,069h,031h,000h,000h	; 5273
	defb 000h,000h,000h,000h,0b5h,02eh,02eh,034h,0b5h,01bh,025h,01fh,0f0h,022h,000h,025h	; 5283
	defb 0e5h,052h,0bch,03ah,0d8h,041h,000h,000h,065h,04eh,0c5h,057h,076h,062h,000h,000h	; 5293
	defb 000h,000h,000h,000h,000h,05dh,065h,068h,05ah,037h,030h,03eh,0b7h,045h,0ech,049h	; 52A3
	defb 0d8h,0a5h,035h,075h,068h,083h,0fch,0dch,060h,09ch,0c4h,0aeh,065h,0c4h,000h,000h	; 52B3
	defb 000h,000h,000h,000h,0eah,0b9h,00fh,0d0h,089h,06eh,020h,07ch,0cch,08bh,0dah,093h	; 52C3
	defb 095h,054h,06ch,03ch,088h,043h,000h,000h,015h,050h,075h,059h,026h,064h,000h,000h	; 52D3
	defb 000h,000h,000h,000h,0b0h,05eh,015h,06ah,00ah,039h,0e0h,03fh,067h,047h,09ch,04bh	; 52E3
	defb 038h,0a9h,095h,078h,0c8h,086h,05ch,0e0h,0c0h,09fh,024h,0b2h,0c5h,0c7h,000h,000h	; 52F3
	defb 000h,000h,000h,000h,04ah,0bdh,06fh,0d3h,0e9h,071h,080h,07fh,02ch,08fh,03ah,097h	; 5303
; CommandKinds [C] kind of each code: 1 system, 2 music, 3 effect, 4 voice, 5 SSG, 0 ignored
CommandKinds:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 5313
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,000h,001h,001h,001h,000h	; 5323
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,002h,002h,002h,002h,002h	; 5333
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5343
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5353
	defb 000h,000h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,000h,002h	; 5363
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,000h,000h,000h,000h,000h,000h,000h	; 5373
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h	; 5383
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 5393
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,000h,000h,000h,000h	; 53A3
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 53B3
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 53C3
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 53D3
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 53E3
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 53F3
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 5403
; VoiceNumbers [C] number of codes $80 to $BF
VoiceNumbers:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 5413
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh,01fh	; 5423
	defb 020h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh	; 5433
	defb 030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh	; 5443
; EffectNumbers [C] number of codes $C0 to $FF
EffectNumbers:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 5453
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh,01fh	; 5463
	defb 020h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh	; 5473
	defb 0f0h,0f1h,0f2h,0f3h,0f4h,0f5h,0f6h,0f7h,0f8h,0f9h,0fah,0fbh,0fch,0fdh,03eh,03fh	; 5483
; OverrideCode [C] codes that play even when effects are off
OverrideCode:
	defb 07fh	; 5493
dat_5494:
	defb 09eh,003h,08fh,002h,0dfh,002h,000h,000h,06ah,003h,0d5h,003h,04eh,004h,000h,000h	; 5494
	defb 000h,000h,000h,000h,010h,004h,08fh,004h,06ah,002h,0b6h,002h,00bh,003h,039h,003h	; 54A4
	defb 0b8h,003h,0a2h,002h,0f4h,002h,000h,000h,082h,003h,0f0h,003h,06ch,004h,000h,000h	; 54B4
	defb 000h,000h,000h,000h,02ch,004h,0b0h,004h,07ch,002h,0cah,002h,020h,003h,050h,003h	; 54C4
dat_54D4:
	defb 0f3h,009h,012h,00eh,089h,00ch,000h,000h,08ah,00ah,064h,009h,05eh,008h,000h,000h	; 54D4
	defb 000h,000h,000h,000h,0ddh,008h,0e6h,007h,0e8h,00eh,048h,00dh,0d5h,00bh,02bh,00bh	; 54E4
	defb 0ach,009h,0a6h,00dh,02fh,00ch,000h,000h,03fh,00ah,021h,009h,022h,008h,000h,000h	; 54F4
	defb 000h,000h,000h,000h,09eh,008h,0ach,007h,048h,00eh,0e9h,00ch,07fh,00bh,0dbh,00ah	; 5504
; the bytes come from the dump (build/m1_music1.bin)
	incbin "build/m1_music1.bin"
