*-------------------------------------------------------------
* PanelSave.s - saving a Print Shop IIgs full panel ($F8, aux type
* $C324; part of the SaveMore segment). Save.s makes the picture's
* 440 x 364 places in the Print Shop IIgs colours (its Apple II save
* engine, kind 10) and hands each finished row to PanelRow, which keeps
* it in a plane for each colour code (1 blue ... 7 black; white: none),
* 55 bytes a row, the leftmost dot in bit 7. PanelPack then writes the
* file as Print Shop IIgs does and PSPanel.s reads it: a byte with bit k
* set for each colour that has a plane, then those planes, from code 1
* up, as one PackBits stream (n + 1 bytes as they are for n below $80,
* a byte 257 - n times for n above, $80 and a 16-bit count for a longer
* run; runs of 3 bytes or more, packets crossing rows and planes).
*-------------------------------------------------------------

_BlockMove  =     $2B02
panPlane    =     20020                 ; bytes a plane: 55 x 364

* PanelRow: A = the row, X = its 440 places (bytes: colour 16-23, 16 the
* paper) in the caller's bank. Row 0 sets up the planes.
PanelRow    ent
            phb                         ; (the caller's bank, at 1,s)
            phk
            plb
            sta   PrY
            stx   PrDots
            lda   1,s
            and   #$00FF
            sta   PrDots+2
            pei   n1+2                  ; (kept for the caller)
            pei   n1
            pei   n0+2
            pei   n0
            lda   PrDots
            sta   n0
            lda   PrDots+2
            sta   n0+2
            lda   PrY
            bne   :have
            jsr   PanelBegin
:have       lda   PBufH
            ora   PBufH+2
            bne   :go
            jmp   :out                  ; (no room: PanelPack says so)
:go         lda   PrY                   ; the row in a plane: 55 y
            asl
            asl
            asl
            sta   PrOff                 ; (8 y)
            asl
            asl
            asl                         ; (64 y)
            sec
            sbc   PrOff
            sec
            sbc   PrY
            sta   PrOff
            ldx   #2                    ; each code's row: the planes' start,
:rows       lda   PlLo,x                ; + (code - 1) planes, + the row
            clc
            adc   PrOff
            sta   PrT
            lda   PlHi,x
            adc   #0
            sta   PrT+2
            lda   PrT
            clc
            adc   PBase
            sta   RowLo,x
            lda   PrT+2
            adc   PBase+2
            sta   RowHi,x
            inx
            inx
            cpx   #16
            bcc   :rows
            stz   PrX
:dot        ldy   PrX
            lda   [n0],y
            and   #$00FF
            sec
            sbc   #16
            beq   :next                 ; (paper: no plane)
            and   #$0007
            asl
            tax
            lda   PBits,x               ; (this colour has a plane)
            tsb   PUsed
            lda   RowLo,x
            sta   n1
            lda   RowHi,x
            sta   n1+2
            lda   PrX
            and   #$0007
            tax
            lda   PrX
            lsr
            lsr
            lsr
            tay
            sep   #$20
            mx    %10
            lda   [n1],y
            ora   PDot,x
            sta   [n1],y
            rep   #$20
            mx    %00
:next       inc   PrX
            lda   PrX
            cmp   #440
            bcc   :dot
:out        pla
            sta   n0
            pla
            sta   n0+2
            pla
            sta   n1
            pla
            sta   n1+2
            plb
            rtl

* PanelBegin: room for the seven planes, all clear (PBufH 0 and PErr the
* error if there is none).
PanelBegin  stz   PUsed
            stz   PErr
            pha                         ; result: handle
            pha
            PushLong 140140
            lda   uid
            pha
            pea   $C008
            PushLong 0
            Tool  _NewHandle
            tax
            pla
            sta   PBufH
            pla
            sta   PBufH+2
            bcc   :got
            stx   PErr
            stz   PBufH
            stz   PBufH+2
            rts
:got        lda   PBufH
            sta   n1
            lda   PBufH+2
            sta   n1+2
            lda   [n1]
            sta   PBase
            tax
            ldy   #2
            lda   [n1],y
            sta   PBase+2
            sta   n1+2
            stx   n1
            ldx   #2                    ; two banks' worth (64K each), then
:bank       ldy   #0                    ; the rest
            tya
:z          sta   [n1],y
            iny
            iny
            bne   :z
            inc   n1+2
            dex
            bne   :bank
            ldy   #140140-$20000
:zr         dey
            dey
            sta   [n1],y
            bne   :zr
            rts

* PanelPack: the file from the planes (otype, oaux: Save.s set them; the
* 2-byte buffer it made is let go). Out: carry clear, or carry set and A =
* error.
PanelPack   ent
            phb
            phk
            plb
            lda   ohnd                  ; (Save.s's stand-in buffer)
            ora   ohnd+2
            beq   :noOut
            PushLongAt ohnd
            Tool  _DisposeHandle
            stz   ohnd
            stz   ohnd+2
:noOut      lda   PBufH
            ora   PBufH+2
            bne   :have
            lda   PErr
            bne   :err
            lda   #errCorrupt
:err        sec
            plb
            rtl
:have       lda   PUsed                 ; (all paper: one empty black plane,
            bne   :used                 ; as a panel has one at least)
            lda   #$0080
            sta   PUsed
:used       stz   PrX                   ; the planes used, moved together:
            ldx   #2                    ; plane k (from 0) of the file
:move       lda   PUsed
            and   PBits+0,x
            beq   :skip
            txa                         ; (already in place: plane code - 1?)
            dec
            dec
            cmp   PrX
            beq   :moved
            stx   t3
            lda   PBase                 ; from: its own place
            clc
            adc   PlLo,x
            sta   t0
            lda   PBase+2
            adc   PlHi,x
            sta   t1
            ldy   PrX                   ; to: the next free one (k planes on)
            lda   PBase
            clc
            adc   PlLoK,y
            sta   t2
            lda   PBase+2
            adc   PlHiK,y
            tay
            pei   t1                    ; source
            pei   t0
            phy                         ; destination
            pei   t2
            PushLong panPlane
            Tool  _BlockMove
            ldx   t3
:moved      inc   PrX
            inc   PrX
:skip       inx
            inx
            cpx   #16
            bcc   :move
            lda   PrX                   ; how much: k planes
            tay
            lda   PlLoK,y
            sta   PkLeft
            lda   PlHiK,y
            sta   PkLeft+2
            lda   #$2C40                ; room: every plane and 1/64 more
            sta   n0
            lda   #$0002
            sta   n0+2
            jsr   OutNew
            bcc   :buf
            pha
            jsr   PanelFree
            pla
            sec
            plb
            rtl
:buf        lda   PUsed                 ; the planes there
            jsr   Put
            lda   PBase
            sta   n1
            lda   PBase+2
            sta   n1+2
:packet     lda   PkLeft                ; all done?
            ora   PkLeft+2
            bne   :more
            jmp   :done
:more       lda   PkLeft+2              ; Lim: what is left, 65535 at most
            beq   :small
            lda   #$FFFF
            bra   :lim
:small      lda   PkLeft
:lim        sta   PkLim
            lda   [n1]                  ; a run: how many of the first byte
            and   #$00FF
            sta   PkByte
            ldy   #1
:run        cpy   PkLim
            bcs   :runEnd
            lda   [n1],y
            and   #$00FF
            cmp   PkByte
            bne   :runEnd
            iny
            bne   :run
:runEnd     cpy   #3
            bcc   :lit
            sty   PkN
            cpy   #129
            bcc   :short
            lda   #$80                  ; a long run: $80, the count, the byte
            jsr   Put
            lda   PkN
            jsr   PutW
            bra   :runB
:short      lda   #257                  ; a run: 257 - n, the byte
            sec
            sbc   PkN
            jsr   Put
:runB       lda   PkByte
            jsr   Put
            bra   :step
:lit        ldy   #0                    ; bytes as they are, up to 128, until
:litN       cpy   PkLim                 ; three alike begin
            bcs   :litEnd
            cpy   #128
            bcs   :litEnd
            tya
            inc
            inc
            cmp   PkLim
            bcs   :litOne
            lda   [n1],y
            sta   t0                    ; (bytes y and y + 1)
            and   #$00FF
            sta   t1
            xba
            eor   t0
            and   #$FF00
            bne   :litOne
            iny
            lda   [n1],y                ; (bytes y + 1 and y + 2)
            dey
            and   #$FF00
            xba
            cmp   t1
            beq   :litEnd
:litOne     iny
            bra   :litN
:litEnd     sty   PkN
            tya
            dec
            jsr   Put
            ldy   #0
:litB       lda   [n1],y
            jsr   Put
            iny
            cpy   PkN
            bcc   :litB
:step       lda   n1                    ; on past them
            clc
            adc   PkN
            sta   n1
            bcc   :nc
            inc   n1+2
:nc         lda   PkLeft
            sec
            sbc   PkN
            sta   PkLeft
            bcs   :nb
            dec   PkLeft+2
:nb         jmp   :packet
:done       jsr   PanelFree
            clc
            plb
            rtl

PanelFree   lda   PBufH
            ora   PBufH+2
            beq   :none
            PushLongAt PBufH
            Tool  _DisposeHandle
            stz   PBufH
            stz   PBufH+2
:none       rts

* By colour code (x 2): where its plane starts (code - 1 planes on); and
* by plane number in the file (x 2): k planes on.
* (k x 20020: 0, 20020, 40040, 60060, 80080, 100100, 120120, 140140)
PlLo        dw    0,0,20020,40040,60060,14544,34564,54584
PlHi        dw    0,0,0,0,0,1,1,1
PlLoK       dw    0,20020,40040,60060,14544,34564,54584,9068
PlHiK       dw    0,0,0,0,1,1,1,2
PBits       dw    $00,$02,$04,$08,$10,$20,$40,$80
PDot        db    $80,$40,$20,$10,$08,$04,$02,$01
RowLo       ds    16
RowHi       ds    16
PBufH       adrl  0
PBase       adrl  0
PErr        dw    0
PUsed       dw    0
PrY         dw    0
PrX         dw    0
PrDots      adrl  0
PrOff       dw    0
PrT         adrl  0
PkLeft      adrl  0
PkLim       dw    0
PkByte      dw    0
PkN         dw    0
