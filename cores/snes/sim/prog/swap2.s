; second cartridge bench program (a game's start, the checks of what a game reads after a start): the registers a power-on leaves ($213E, $213F, $4210, DMA
; channel registers), the S-SMP's boot ROM handshake ($AA / $BB, the upload of a block, the started program's answer), the vertical blank and the NMI,
; the battery RAM at $70:0000 (the first byte, a written pattern read back), a DMA ROM -> work RAM, the video RAM, the colour RAM and the object RAM read back,
; the multiplier, the longest V counter seen (the frame's line count). Every result is a byte at $7E0300 +; DONE at $7EFFFF. Ours, no third party code.
        .title "SNES SWAP PROG 2"
        .vector reset = reset
        .vector nmi = nmi
        .vector ereset = reset
        .org $008000
spcprg: .db $8F,$5A,$F4,$2F,$FE ; mov $F4,#$5A ; bra $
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
        sta $2100               ; forced blank
        stz $4200
        stz $420B
        stz $420C
        lda #$01
        sta $7E0310             ; stage 1
        lda $213F
        sta $7E0300             ; STAT78 (bit 4: 1 = PAL)
        lda $213E
        sta $7E0301             ; STAT77
        lda $4210
        sta $7E0302             ; RDNMI
        ldx #$00                ; the DMA channels' registers as the start leaves them
dmar:   lda $4300,x
        sta $7E0340,x
        lda $4305,x
        sta $7E0350,x
        txa
        clc
        adc #$10
        tax
        cpx #$80
        bne dmar
        lda #$02
        sta $7E0310             ; stage 2: the S-SMP's boot ROM
w_aa:   lda $2140
        cmp #$AA
        bne w_aa
        sta $7E0303
w_bb:   lda $2141
        cmp #$BB
        bne w_bb
        sta $7E0304
        ; the upload of one block (5 bytes) to $0400: the real boot ROM's protocol
        lda #$00
        sta $2142
        lda #$04
        sta $2143
        lda #$01
        sta $2141
        lda #$CC
        sta $2140
w_cc:   lda $2140
        cmp #$CC
        bne w_cc
        ldx #$00
by:     lda spcprg,x
        sta $2141
        stx $2140
w_e:    lda $2140
        sta $05
        cpx $05
        bne w_e
        inx
        cpx #$05
        bne by
        lda #$00
        sta $2142
        lda #$04
        sta $2143
        stz $2141
        lda #$07                ; the counter after the last byte + 2
        sta $2140
w_5a:   lda $2140
        cmp #$5A
        bne w_5a
        sta $7E0306             ; the started program's answer
        lda #$03
        sta $7E0310             ; stage 3: the vertical blank and the NMI
        lda #$81
        sta $4200
        lda #$00
        sta $7E0320
        sta $7E0360
        sta $7E0361
wnmi:   lda $2137               ; latch the counters
        lda $213D
        sta $7E0362
        lda $213D
        and #$01
        cmp $7E0361
        bcc nomax
        bne newmax
        lda $7E0362
        cmp $7E0360
        bcc nomax
newmax: lda $7E0362
        sta $7E0360
        lda $213D               ; (the toggle is at the low byte again after the two reads)
        lda $2137
        lda $213D
        lda $213D
        and #$01
        sta $7E0361
nomax:  lda $7E0320
        cmp #$06
        bcc wnmi
        lda $7E0360
        sta $7E0307             ; longest V counter, low byte
        lda $7E0361
        sta $7E0308             ; high bit
        lda #$04
        sta $7E0310             ; stage 4: the battery RAM
        lda $700000
        sta $7E0309             ; the first byte (the application writes $FF)
        ldx #$00
sw:     txa
        eor #$A5
        sta $700000,x
        inx
        bne sw
        lda #$00
        clc
sr:     adc $700000,x
        inx
        bne sr
        sta $7E030A             ; sum of x ^ $A5 = $80
        lda $700010
        sta $7E030B             ; $B5
        lda #$05
        sta $7E0310             ; stage 5: DMA
        lda #$00
        sta $2181
        lda #$40
        sta $2182
        lda #$7E
        stz $2183               ; WMADD = $00:4000 of the work RAM
        stz $4300               ; A -> B, increment, 1 register
        lda #$80
        sta $4301               ; $2180
        lda #$00
        sta $4302
        lda #$80
        sta $4303
        stz $4304               ; from $00:8000
        lda #$00
        sta $4305
        lda #$01
        sta $4306               ; 256 bytes
        lda #$01
        sta $420B
        lda #$00
        clc
        ldx #$00
ds:     adc $7E4000,x
        inx
        bne ds
        sta $7E030C             ; sum of the first 256 bytes of the program
        lda $7E4000
        sta $7E030D
        lda $7E4001
        sta $7E030E
        lda #$06
        sta $7E0310             ; stage 6: the video RAM, the colour RAM, the object RAM
        lda #$80
        sta $2115
        stz $2116
        stz $2117
        ldx #$00
vw:     txa
        eor #$5A
        sta $2118
        txa
        eor #$C3
        sta $2119
        inx
        cpx #$10
        bne vw
        stz $2116
        stz $2117
        lda $2139               ; the dummy read
        lda $213A
        lda $2139
        sta $7E030F             ; word 0 low: $5A
        lda $213A
        sta $7E0311             ; word 0 high: $C3
        lda $2139
        sta $7E0312             ; word 1 low
        lda $213A
        sta $7E0313
        stz $2121
        lda #$1F
        sta $2122
        lda #$7C
        sta $2122
        stz $2121
        lda $213B
        sta $7E0314             ; $1F
        lda $213B
        sta $7E0315             ; $7C (the top bit masked off by the chip)
        stz $2102
        stz $2103
        lda #$11
        sta $2104
        lda #$22
        sta $2104
        stz $2102
        stz $2103
        lda $2138
        sta $7E0316             ; $11
        lda $2138
        sta $7E0317             ; $22
        lda #$07
        sta $4202
        lda #$09
        sta $4203
        nop
        nop
        nop
        nop
        lda $4216
        sta $7E0318             ; 63
        lda $7E0320
        sta $7E0319             ; the NMIs counted up to here
        lda $4210
        sta $7E031A
        lda #$D0
        sta $7EFFFF             ; DONE
forever: bra forever
nmi:    pha
        lda $4210
        lda $7E0320
        clc
        adc #$01
        sta $7E0320
        pla
        rti
