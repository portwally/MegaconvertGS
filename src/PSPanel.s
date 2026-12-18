*-------------------------------------------------------------
* PSPanel.s - Print Shop IIgs full panels ($F8, aux $C324; part of the
* Apple segment): a picture as large as a Print Shop IIgs page's panel,
* 440 x 364 dots, a 1-bit plane for each colour it uses. Byte 0 says
* which: bit k (1-7) for colour k, the Print Shop IIgs graphic's colour
* code (yellow 4, magenta 2, cyan 1: 1 blue, 2 red, 3 purple, 4 yellow,
* 5 green, 6 orange, 7 black; none: white). Then the planes, from bit 1
* up, each 364 rows of 55 bytes (the leftmost dot in bit 7), packed as
* one stream with PackBits: a count byte n below $80 is followed by n + 1
* bytes as they are, one above $80 by a byte repeated 257 - n times, and
* $80 by a 16-bit count and the byte repeated that often. Where planes
* overlap the codes combine, as the inks do on paper. Loaded as a true
* colour picture in the colours MegaconvertGS shows Print Shop IIgs
* graphics in.
*-------------------------------------------------------------

panW        =     55                    ; bytes a row
panRows     =     364

* LoadPSPanel: out: carry clear, or carry set and A = error
LoadPSPanel lda   flen+2
            bne   :long
            lda   flen
            cmp   #2
            bcs   :long
:bad        lda   #errNotPicture
            sec
            rts
:long       lda   [fp]                  ; the planes: their colour codes
            and   #$00FE
            beq   :bad
            sta   t0
            ldx   #0
            ldy   #0                    ; (bit 0, never set, first)
:code       lsr   t0
            bcc   :next
            tya
            sta   PanCodes,x
            inx
            inx
:next       iny
            cpy   #8
            bcc   :code
            stx   PanEnd
            lda   #440
            ldx   #panRows
            stz   ttall
            jsr   MakeTrue              ; (black: every dot's code 0 so far)
            bcc   :read
            rts
:read       lda   fp                    ; q1: the next byte; q2: the end
            clc
            adc   #1
            sta   q1
            lda   fp+2
            adc   #0
            sta   q1+2
            lda   fp
            clc
            adc   flen
            sta   q2
            lda   fp+2
            adc   flen+2
            sta   q2+2
            stz   PanPlane
            stz   PanRow
            jsr   PanStart
:packet     jsr   PanByte               ; the count
            bcs   :colours
            cmp   #$80
            beq   :long80
            bcs   :run
            inc                         ; n + 1 bytes as they are
            sta   PanN
:lit        jsr   PanByte
            bcs   :colours
            jsr   PanPut
            bcs   :colours
            dec   PanN
            bne   :lit
            bra   :packet
:run        eor   #$FF                  ; 257 - n of the next byte
            clc
            adc   #2
            sta   PanN
            bra   :rep
:long80     jsr   PanByte               ; a 16-bit count, then the byte
            bcs   :colours
            sta   PanN
            jsr   PanByte
            bcs   :colours
            xba
            ora   PanN
            sta   PanN
:rep        jsr   PanByte
            bcs   :colours
            ldx   PanN
            beq   :packet
            cmp   #0
            beq   :zeros
            sta   PanRV
:repOne     lda   PanRV
            jsr   PanPut
            bcs   :colours
            dec   PanN
            bne   :repOne
            bra   :packet
:zeros      jsr   PanSkip               ; (nothing to draw: on a row at a time)
            bcc   :packet
:colours    jmp   PanColours

* PanByte: A = the next byte of the file, or carry set at its end.
PanByte     lda   q1+2
            cmp   q2+2
            bne   :cmp
            lda   q1
            cmp   q2
:cmp        bcs   :end
            lda   [q1]
            and   #$00FF
            inc   q1
            bne   :ok
            inc   q1+2
:ok         clc
:end        rts

* PanStart: the current plane's code (PanCode) and row (q0, PanCol 0).
PanStart    ldx   PanPlane
            lda   PanCodes,x
            sta   PanCode
PanRowAt    stz   PanCol
            stz   PanOff
            lda   PanRow
            jmp   TrueRow

* PanPut: byte A at the current place, its set dots given the plane's
* code; then the next place. Carry set: all planes done.
PanPut      cmp   #0
            beq   :step
            sta   PanV
            ldy   PanOff
            ldx   #8
:dot        lda   PanV
            asl
            sta   PanV
            and   #$0100
            beq   :none
            sep   #$20
            mx    %10
            lda   [q0],y
            ora   PanCode
            sta   [q0],y
            rep   #$20
            mx    %00
:none       iny
            iny
            iny
            dex
            bne   :dot
:step       lda   PanOff
            clc
            adc   #24
            sta   PanOff
            inc   PanCol
            lda   PanCol
            cmp   #panW
            bcs   PanNewRow
            clc
            rts

* PanNewRow: on to the next row (and plane). Carry set: all done.
PanNewRow   inc   PanRow
            lda   PanRow
            cmp   #panRows
            bcc   :row
            stz   PanRow
            inc   PanPlane
            inc   PanPlane
            lda   PanPlane
            cmp   PanEnd
            bcc   :plane
            sec
            rts
:plane      jsr   PanStart
            clc
            rts
:row        jsr   PanRowAt
            clc
            rts

* PanSkip: PanN zero bytes: no dots, just on. Carry set: all planes done.
PanSkip     lda   #panW                 ; what is left of the row
            sec
            sbc   PanCol
            cmp   PanN
            beq   :row
            bcc   :row
            lda   PanN                  ; within the row
            clc
            adc   PanCol
            sta   PanCol
            lda   PanN
            asl
            clc
            adc   PanN
            asl
            asl
            asl
            clc
            adc   PanOff
            sta   PanOff
            clc
            rts
:row        sta   t0                    ; to the row's end
            lda   PanN
            sec
            sbc   t0
            sta   PanN
            jsr   PanNewRow
            bcs   :out
            lda   PanN
            bne   PanSkip
            clc
:out        rts

* PanColours: every dot's code becomes its colour.
PanColours  stz   PanRow
:row        lda   PanRow
            jsr   TrueRow
            ldy   #0
:dot        lda   [q0],y
            and   #$0007
            tax
            sep   #$20
            mx    %10
            lda   PanR,x
            sta   [q0],y
            iny
            lda   PanG,x
            sta   [q0],y
            iny
            lda   PanB,x
            sta   [q0],y
            iny
            rep   #$20
            mx    %00
            cpy   #440*3
            bcc   :dot
            inc   PanRow
            lda   PanRow
            cmp   #panRows
            bcc   :row
            lda   #fmtPSPanel
            clc
            rts

* The colours by code: white, blue, red, purple, yellow, green, orange,
* black (the standard 320 mode palette's, as Print Shop IIgs graphics load).
PanR        db    $FF,$00,$DD,$77,$FF,$00,$FF,$00
PanG        db    $FF,$00,$00,$22,$FF,$EE,$77,$00
PanB        db    $FF,$FF,$00,$CC,$00,$00,$00,$00
PanCodes    ds    14
PanEnd      dw    0                     ; planes x 2
PanPlane    dw    0                     ; (x 2)
PanCode     dw    0
PanRow      dw    0
PanCol      dw    0
PanOff      dw    0                     ; PanCol x 24: the dot's place in the row
PanN        dw    0
PanV        dw    0                     ; (PanPut's, shifted)
PanRV       dw    0                     ; the byte a run repeats
