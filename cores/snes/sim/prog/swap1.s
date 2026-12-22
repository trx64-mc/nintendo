; first cartridge bench program (a game that has been running): the real boot ROM's upload of a sound program that plays a voice with echo, programs the S-SMP's timer
; and takes the boot ROM away ($F1 bit 7 = 0), a picture with BG1 on, the video RAM, colour RAM and object RAM written, the NMI and the vertical IRQ on, a DMA and a
; HDMA channel set up and running, the multiplier used. Then it runs on for good. DONE at $7EFFFF as soon as the sound program runs. Ours, no third party code.
        .title "SNES SWAP PROG 1"
        .vector reset = reset
        .vector nmi = nmi
        .vector irq = irq
        .vector ereset = reset
        .org $008000
blocks: .db $00,$04,$42                                         ; $0400: the program and its table
        .db $CD,$00,$F5,$1A,$04,$C4,$F2,$3D,$F5,$1A,$04,$C4,$F3,$3D,$C8,$28,$D0,$F0
        .db $8F,$01,$F1,$8F,$10,$FA,$2F,$FE                     ; mov $F1,#1 (timer 0 on, boot ROM off) ; mov $FA,#$10 ; bra $
        .db $0C,$7F,$1C,$7F,$2C,$00,$3C,$00,$0D,$7F,$2D,$00,$3D,$00,$4D,$01,$5D,$02,$00,$7F,$01,$7F,$02,$00,$03,$10,$04,$00,$05,$00,$07,$7F
        .db $7D,$04,$6D,$10,$6C,$00,$4C,$01
        .db $00,$02,$04, $00,$03,$00,$03                      ; $0200: sample directory
        .db $00,$03,$09, $C3,$78,$78,$78,$78,$78,$78,$78,$78    ; $0300: one looping BRR block
hdma:   .db $10,$0F,$10,$05,$00                                  ; HDMA table: 16 lines brightness $0F, 16 lines $05, end
reset:  sei
        clc
        xce
        rep #$38
        ldx #$1FFF
        txs
        sep #$30
        .a8
        .x8
        lda #$8F
        sta $2100
        stz $4200
        stz $420B
        stz $420C
        ldx #$00
        lda #$CC
        sta $13                 ; the value that starts the first block
        lda #$03
        sta $14                 ; blocks left
w_aa:   lda $2140
        cmp #$AA
        bne w_aa
blk:    lda blocks,x
        sta $2142
        inx
        lda blocks,x
        sta $2143
        inx
        lda blocks,x
        sta $10                 ; length
        inx
        lda #$01
        sta $2141
        lda $13
        sta $2140
w_st:   lda $2140
        cmp $13
        bne w_st
        ldy #$00
byte:   lda blocks,x
        sta $2141
        sty $12
        lda $12
        sta $2140
w_e:    lda $2140
        cmp $12
        bne w_e
        inx
        iny
        cpy $10
        bne byte
        lda $10
        clc
        adc #$02
        sta $13
        lda $14
        sec
        sbc #$01
        sta $14
        bne blk
        lda #$00
        sta $2142
        lda #$04
        sta $2143               ; start at $0400
        stz $2141
        lda $13
        sta $2140
        ; the picture: BG mode 1, BG1 on, tiles and colours written, object RAM written
        lda #$80
        sta $2115
        stz $2116
        stz $2117
        ldx #$00
vw:     txa
        sta $2118
        eor #$FF
        sta $2119
        inx
        bne vw
        stz $2121
        ldx #$00
cw:     txa
        sta $2122
        stz $2122
        inx
        bne cw
        stz $2102
        stz $2103
        ldx #$00
ow:     txa
        sta $2104
        inx
        bne ow
        lda #$01
        sta $2105               ; mode 1
        lda #$01
        sta $212C               ; BG1 on the main screen
        lda #$13
        sta $2133               ; interlace, 224 -> pseudo hires bits; sets a mode the next program must not see
        lda #$0F
        sta $2100
        ; a DMA to the colour RAM left in channel 0, a HDMA channel running in channel 1
        lda #$00
        sta $4300
        lda #$22
        sta $4301
        lda #$00
        sta $4302
        lda #$80
        sta $4303
        stz $4304
        lda #$20
        sta $4305
        stz $4306
        lda #$01
        sta $4310               ; mode 1 (two registers) to $2100 .. no: mode 0 to $2100
        stz $4310
        lda #$00
        sta $4311               ; $2100
        lda #<hdma
        sta $4312
        lda #>hdma
        sta $4313
        lda #$00
        sta $4314
        lda #$02
        sta $420C               ; HDMA channel 1
        lda #$07
        sta $4202
        lda #$09
        sta $4203
        lda #$64
        sta $4209
        stz $420A               ; V-IRQ at line 100
        lda #$A1
        sta $4200               ; NMI, V-IRQ, auto joypad
        cli
        lda #$D0
        sta $7EFFFF             ; DONE
forever: bra forever
nmi:    pha
        lda $4210
        pla
        rti
irq:    pha
        lda $4211
        pla
        rti
