*-------------------------------------------------------------
* SaveMore.s - more save formats (a segment of its own; Save.s's
* SaveFormat calls MoreSave with JSL for save numbers 29-39)
*
* Atari ST Degas Elite (.PC1, .PC2), Amstrad CPC mode 0 and mode 1
* screens (.SCR, and an OCP Art Studio .PAL with their colours), MSX2
* Screens 7 and 8, MacPaint, PC Paintbrush (.PCX), Portable Pixmap
* (.PPM), "3200 color" pictures ($C1/$0002) and DreamGrafix ($C0/$8005,
* LZW), laid out byte for byte as GS Remap saves them (its
* Sources/SCCore/Formats/OtherSaves.swift, SHRFormats.swift and
* IIgsFormats.swift). And their Info on format texts (MoreInfo, for
* Desk.s).
*
* In and out: as Save.s (the picture: scrp, cstr, cscb, cpal, pw, ph,
* p640; the file: pathp; what to write: outp, outl, otype, oaux, ohnd).
* A CPC screen's .PAL file follows the screen in the same buffer: ipg
* points to it and opal is its length (MegaconvertGS.s writes it
* beside the screen); opal is 0 for the others.
*-------------------------------------------------------------
            rel
            mx    %00
            use   macros/Macs.s
            put   Equates.s

svFirst     =     29
svLast      =     39

* MoreSave: A = save number (29-39). Out: carry clear, or carry set and A = error.
MoreSave    ent
            phb
            phk
            plb
            stz   opal
            jsr   GetL32                ; (a palette for every line?)
            sec
            sbc   #svFirst
            cmp   #svLast-svFirst+1
            bcs   :bad
            asl
            tax
            jsr   (:kinds,x)
            plb
            rtl
:bad        lda   #errUnsupported
            sec
            plb
            rtl
:kinds      da    SavePC1,SavePC2,SaveCPC0,SaveCPC1,SaveSC7,SaveSC8
            da    SaveMac,SavePCX,SavePPM,Save3200,SaveDG

* MoreInfo: A = save number (29-39). Out: A = its Info on format text, X = the
* text's bank.
MoreInfo    ent
            phb
            phk
            plb
            sec
            sbc   #svFirst
            asl
            tax
            lda   InfoTx,x
            tay
            phk
            sep   #$20
            mx    %10
            pla
            rep   #$20
            mx    %00
            and   #$00FF
            tax
            tya
            plb
            rtl

* MoreLdInfo: A = load format (fmtPSPanel on). Out: A = its Info on format
* text, X = the text's bank.
MoreLdInfo  ent
            phb
            phk
            plb
            sec
            sbc   #fmtPSPanel
            asl
            tax
            lda   LdInfoTx,x
            tay
            phk
            sep   #$20
            mx    %10
            pla
            rep   #$20
            mx    %00
            and   #$00FF
            tax
            tya
            plb
            rtl

LdInfoTx    da    FiPSPanel
FiPSPanel   asc   '93/Print Shop IIgs full panel: a picture as large as a panel of a Print Shop '
            asc   'IIgs page, ProDOS type $F8, aux type $C324: 440 x 364 dots in up to 7 colors '
            asc   'and white, a plane for each color it uses, packed with PackBits.',0D
            asc   'Loaded as a 440 x 364 true color picture in the colors of Print Shop IIgs '
            asc   'graphics. Open takes a file of that type this way./^#0',00

*-------------------------------------------------------------
* The picture
*-------------------------------------------------------------

* TimesStr: A x the picture's bytes a line (cstr: 160 or 320).
TimesStr    asl
            asl
            asl
            asl
            asl
            sta   t0
            asl
            asl
            clc
            adc   t0
            phx
            ldx   cstr
            cpx   #320
            bne   :done
            asl
:done       plx
            rts

* GetL32: L32 = where the picture's line tables are (a palette for every
* line), from the word after its 16 colour tables; 0: none. Keeps A.
GetL32      pha
            lda   cpal
            clc
            adc   #512
            tay
            lda   [scrp],y
            sta   L32
            pla
            rts

L32         dw    0

* LineTable: A = a line. Out: A = where its colour table is (in scrp).
LineTable   ldy   L32                  ; a palette for every line: its own
            beq   :scb
            asl
            asl
            asl
            asl
            asl
            clc
            adc   L32
            rts
:scb        clc
            adc   cscb
            tay
            lda   [scrp],y
            and   #$000F
            asl
            asl
            asl
            asl
            asl
            clc
            adc   cpal
            rts

* LoadLine: line A of the picture (A < ph). LineV: its pixel values (words, pw
* of them), LineE: the colour table entries they show (640 mode: the column's
* part of the table, 8, 12, 0, 4, then the value), LinePal: where its colour
* table is.
LoadLine    sta   LnY
            jsr   LineTable
            sta   LinePal
            lda   LnY
            jsr   TimesStr
            tay
            ldx   #0                    ; (x * 2)
            lda   pw
            asl
            sta   LnEnd
            lda   p640
            bne   :wide
:narrow     cpx   LnEnd
            bcs   :done
            lda   [scrp],y
            and   #$00FF
            pha
            lsr
            lsr
            lsr
            lsr
            sta   LineV,x
            sta   LineE,x
            pla
            and   #$000F
            sta   LineV+2,x
            sta   LineE+2,x
            inx
            inx
            inx
            inx
            iny
            bra   :narrow
:done       rts
:wide       cpx   LnEnd
            bcs   :done
            lda   [scrp],y
            and   #$00FF
            sta   t0
            lsr
            lsr
            lsr
            lsr
            lsr
            lsr
            sta   LineV,x
            clc
            adc   #8
            sta   LineE,x
            lda   t0
            lsr
            lsr
            lsr
            lsr
            and   #$0003
            sta   LineV+2,x
            clc
            adc   #12
            sta   LineE+2,x
            lda   t0
            lsr
            lsr
            and   #$0003
            sta   LineV+4,x
            sta   LineE+4,x
            lda   t0
            and   #$0003
            sta   LineV+6,x
            clc
            adc   #4
            sta   LineE+6,x
            txa
            clc
            adc   #8
            tax
            iny
            bra   :wide

* EntryCol: A = a colour table entry. Out: A = its 12-bit colour on the line
* LoadLine read.
EntryCol    asl
            clc
            adc   LinePal
            tay
            lda   [scrp],y
            and   #$0FFF
            rts

* Pal0Col: A = an entry of line 0's colour table (Pal0, from OnePal). Out: A
* = its colour.
Pal0Col     asl
            clc
            adc   Pal0
            tay
            lda   [scrp],y
            rts

* OnePal: carry clear if every line shows the same 16 colours (Pal0: where
* line 0's table is); carry set if not.
OnePal      lda   #0
            jsr   LineTable
            sta   Pal0
            lda   #1
            sta   OpY
:line       lda   OpY
            cmp   ph
            bcs   :yes
            jsr   LineTable
            cmp   Pal0
            beq   :next
            sta   OpAt
            stz   OpI
:word       lda   OpAt
            clc
            adc   OpI
            tay
            lda   [scrp],y
            sta   t2
            lda   Pal0
            clc
            adc   OpI
            tay
            lda   [scrp],y
            cmp   t2
            bne   :no
            inc   OpI
            inc   OpI
            lda   OpI
            cmp   #32
            bcc   :word
:next       inc   OpY
            bra   :line
:yes        clc
            rts
:no         sec
            rts

* AllMode: A = 0 (320 mode) or $80 (640 mode). Out: carry clear if every line
* is in that mode.
AllMode     sta   t2
            ldx   #0
:line       cpx   ph
            bcs   :yes
            txa
            clc
            adc   cscb
            tay
            lda   [scrp],y
            and   #$0080
            cmp   t2
            bne   :no
            inx
            bra   :line
:yes        clc
            rts
:no         sec
            rts

* Check320: a 320 mode screen with one palette, 320 x 200 at most (Degas Elite
* low resolution, CPC mode 0). Check640: a 640 mode screen with one palette
* whose four colours are the same in every column, 640 x 200 at most (Degas
* Elite medium resolution, CPC mode 1). Out: carry clear, or carry set and
* A = the error.
Check320    lda   #0
            jsr   AllMode
            bcs   :no
            jsr   OnePal
            bcs   :no
            lda   pw
            cmp   #321
            bcs   :no
            lda   ph
            cmp   #201
            bcs   :no
            clc
            rts
:no         lda   #errNeed320
            sec
            rts
Check640    lda   #$80
            jsr   AllMode
            bcs   :no
            jsr   OnePal
            bcs   :no
            ldy   Pal0                  ; entries 4-15 as 0-3
            ldx   #12
:same       lda   [scrp],y
            sta   t2
            phy
            tya
            clc
            adc   #8
            tay
            lda   [scrp],y
            cmp   t2
            bne   :pull
            tya
            clc
            adc   #8
            tay
            lda   [scrp],y
            cmp   t2
            bne   :pull
            tya
            clc
            adc   #8
            tay
            lda   [scrp],y
            cmp   t2
            bne   :pull
            ply
            iny
            iny
            dex
            dex
            dex
            bne   :same
            lda   pw
            cmp   #641
            bcs   :no
            lda   ph
            cmp   #201
            bcs   :no
            clc
            rts
:pull       ply
:no         lda   #errNeed640
            sec
            rts

* FitsScreen: carry clear if the picture is at most its mode's screen (320 or
* 640 x 200); else carry set and A = the error.
FitsScreen  lda   #320
            ldx   p640
            beq   :w
            asl
:w          sta   FrameW
            lda   pw
            cmp   FrameW
            beq   :h
            bcs   :no
:h          lda   ph
            cmp   #201
            bcs   :no
            clc
            rts
:no         lda   #errScreen
            sec
            rts

*-------------------------------------------------------------
* Output buffer
*-------------------------------------------------------------

* OutNew: a buffer of n0 (long) bytes for the file (it may cross banks).
OutNew      pha
            pha
            PushLongAt n0
            lda   uid
            pha
            pea   $C008
            PushLong 0
            Tool  _NewHandle
            tax
            pla
            sta   ohnd
            pla
            sta   ohnd+2
            txa
            bcs   :err
            lda   ohnd
            sta   n1
            lda   ohnd+2
            sta   n1+2
            lda   [n1]
            sta   outp
            sta   q0
            ldy   #2
            lda   [n1],y
            sta   outp+2
            sta   q0+2
            stz   outl
            stz   outl+2
            clc
:err        rts

* Put: one byte to the output (q0 is where the next goes). Keeps X and Y.
Put         sep   #$20
            mx    %10
            sta   [q0]
            rep   #$20
            mx    %00
            inc   q0
            bne   :n
            inc   q0+2
:n          inc   outl
            bne   :done
            inc   outl+2
:done       rts

* PutWB: a 16-bit number, high byte first. PutW: low byte first.
PutWB       pha
            xba
            jsr   Put
            pla
            jmp   Put
PutW        pha
            jsr   Put
            pla
            xba
            jmp   Put

* PutZeros: X zero bytes.
PutZeros    cpx   #0
            beq   :done
:z          lda   #0
            jsr   Put
            dex
            bne   :z
:done       rts

* PutBytes: X bytes from (this bank) address A.
PutBytes    sta   t0
            stx   t1
            ldy   #0
:b          cpy   t1
            bcs   :done
            lda   (t0),y
            jsr   Put
            iny
            bra   :b
:done       rts

* Done06: the file is a binary file, $06, aux type 0; carry clear.
Done06      lda   #$0006
            sta   otype
            stz   oaux
            stz   oaux+2
            clc
            rts

* PackBits: PkLen bytes at PkBuf to the output, as GS Remap's packBits: runs
* of 3 or more as 1 - n and the byte, the rest as n - 1 and up to 128 bytes.
PackBits    stz   PkI
            stz   PkLit
:loop       lda   PkI
            cmp   PkLen
            bcc   :byte
            jmp   PkFlush
:byte       tax
            lda   PkBuf,x
            and   #$00FF
            sta   PkB
            lda   #1
            sta   PkRun
:run        lda   PkI
            clc
            adc   PkRun
            cmp   PkLen
            bcs   :ran
            tax
            lda   PkBuf,x
            and   #$00FF
            cmp   PkB
            bne   :ran
            lda   PkRun
            cmp   #128
            bcs   :ran
            inc   PkRun
            bra   :run
:ran        lda   PkRun
            cmp   #3
            bcc   :lit
            jsr   PkFlush
            lda   #1
            sec
            sbc   PkRun
            jsr   Put
            lda   PkB
            jsr   Put
            bra   :next
:lit        lda   PkLit
            bne   :more
            lda   PkI
            sta   PkFrom
:more       lda   PkLit
            clc
            adc   PkRun
            sta   PkLit
:next       lda   PkI
            clc
            adc   PkRun
            sta   PkI
            bra   :loop
PkFlush     lda   PkLit
            beq   :done
            cmp   #129
            bcc   :k
            lda   #128
:k          sta   PkK
            dec
            jsr   Put
            ldx   PkFrom
            ldy   PkK
:b          lda   PkBuf,x
            jsr   Put
            inx
            dey
            bne   :b
            stx   PkFrom
            lda   PkLit
            sec
            sbc   PkK
            sta   PkLit
            bra   PkFlush
:done       rts

*-------------------------------------------------------------
* Numbers
*-------------------------------------------------------------

* Mul16: A x X. Out: MLo, MHi (32 bits).
Mul16       sta   MA
            stx   MB
            stz   MLo
            stz   MHi
            stz   MAh
            ldx   #16
:bit        lsr   MB
            bcc   :shift
            lda   MLo
            clc
            adc   MA
            sta   MLo
            lda   MHi
            adc   MAh
            sta   MHi
:shift      asl   MA
            rol   MAh
            dex
            bne   :bit
            rts

* Divide: MLo, MHi / A (not 0), by restoring division. Out: A = the quotient
* (16 bits).
Divide      sta   MD
            stz   MRem
            stz   MQ
            ldx   #32
:bit        asl   MLo
            rol   MHi
            rol   MRem
            asl   MQ
            lda   MRem
            cmp   MD
            bcc   :next
            sbc   MD
            sta   MRem
            inc   MQ
:next       dex
            bne   :bit
            lda   MQ
            rts

*-------------------------------------------------------------
* Atari ST Degas Elite (.PC1: low resolution, .PC2: medium): resolution
* word with bit 15 set, 16 palette words (the STE's form), then each line
* packed with PackBits, each bit plane of it on its own (40 or 80 bytes),
* then the colour animation (limits 0, direction 1: off, delay 0).
*-------------------------------------------------------------
SavePC1     lda   #0
            bra   Elite
SavePC2     lda   #1
Elite       sta   StMed
            bne   :med
            jsr   Check320
            bra   :chk
:med        jsr   Check640
:chk        bcc   :ok
            rts
:ok         lda   #33000
            sta   n0
            stz   n0+2
            jsr   OutNew
            bcc   :head
            rts
:head       lda   #$80
            jsr   Put
            lda   StMed
            jsr   Put
            stz   StI                   ; the palette
:pal        lda   StI
            jsr   Pal0Col
            jsr   StWord
            jsr   PutWB
            inc   StI
            lda   StI
            cmp   #16
            bcc   :pal
            lda   #4                    ; planes, bytes a plane's line
            sta   StPl
            lda   #40
            sta   PkLen
            lda   StMed
            beq   :lo
            lda   #2
            sta   StPl
            lda   #80
            sta   PkLen
:lo         stz   StY
:line       stz   Lim                   ; (below the picture: blank)
            lda   StY
            cmp   ph
            bcs   :planes
            jsr   LoadLine
            lda   pw
            sta   Lim
:planes     stz   StP
:plane      jsr   PlaneBits
            jsr   PackBits
            inc   StP
            lda   StP
            cmp   StPl
            bcc   :plane
            inc   StY
            lda   StY
            cmp   #200
            bcc   :line
            ldx   #16                   ; the colour animation
            jsr   PutZeros
            ldx   #4
:dir        lda   #0
            jsr   Put
            lda   #1
            jsr   Put
            dex
            bne   :dir
            ldx   #8
            jsr   PutZeros
            jmp   Done06

* StWord: A = a 12-bit colour. Out: A = the ST palette word in the STE's
* form (each channel's top three bits, its lowest bit in bit 3).
StWord      sta   t2
            xba
            and   #$000F
            tax
            lda   ChST,x
            and   #$000F
            xba
            sta   t3
            lda   t2
            lsr
            lsr
            lsr
            lsr
            and   #$000F
            tax
            lda   ChST,x
            and   #$000F
            asl
            asl
            asl
            asl
            ora   t3
            sta   t3
            lda   t2
            and   #$000F
            tax
            lda   ChST,x
            and   #$000F
            ora   t3
            rts

* PlaneBits: PkBuf = bit plane StP of LineV (Lim pixels, the rest 0), a bit
* a pixel, the left one in bit 7.
PlaneBits   ldx   #0
:clr        stz   PkBuf,x
            inx
            inx
            cpx   #82
            bcc   :clr
            lda   StP
            asl
            tax
            lda   PMasks,x
            sta   t2
            stz   t3
:px         lda   t3
            cmp   Lim
            bcs   :done
            asl
            tax
            lda   LineV,x
            and   t2
            beq   :next
            lda   t3
            and   #$0007
            tax
            lda   BitM,x
            and   #$00FF
            sta   t1
            lda   t3
            lsr
            lsr
            lsr
            tax
            sep   #$20
            mx    %10
            lda   PkBuf,x
            ora   t1
            sta   PkBuf,x
            rep   #$20
            mx    %00
:next       inc   t3
            bra   :px
:done       rts

*-------------------------------------------------------------
* Amstrad CPC screens (.SCR): a 128-byte AMSDOS header (the file's name,
* type 2: binary, loaded at $C000, 16384 bytes, its checksum) and the
* 16K of screen memory (line y at (y & 7) * 2048 + (y >> 3) * 80). Mode
* 0: 160 x 200 in 16 colours, from a 320 mode screen; mode 1: 320 x 200
* in 4, from a 640 mode screen; each CPC pixel the left one of each pair
* of pixels. The colours, the closest of the CPC's 27, go in OCP Art
* Studio's .PAL (239 bytes): the mode, no animation, 16 inks of 12 bytes
* ($40 + the hardware colour), the border (black), 32 zeros.
*-------------------------------------------------------------
SaveCPC0    lda   #0
            bra   CPC
SaveCPC1    lda   #1
CPC         sta   CpMode
            bne   :m1
            jsr   Check320
            bra   :chk
:m1         jsr   Check640
:chk        bcc   :ok
            rts
:ok         lda   #16512+239
            sta   n0
            stz   n0+2
            jsr   OutNew
            bcc   :head
            rts
:head       jsr   CpcHeader
            ldx   #16384
            jsr   PutZeros
            lda   outp                  ; the screen memory
            clc
            adc   #128
            sta   q1
            lda   outp+2
            adc   #0
            sta   q1+2
            stz   StY
:line       lda   StY
            cmp   ph
            bcc   :read
            jmp   :pal
:read       jsr   LoadLine
            lda   StY                   ; the line's place
            and   #$0007
            xba
            asl
            asl
            asl
            sta   CpL
            lda   StY
            lsr
            lsr
            lsr
            asl
            asl
            asl
            asl
            sta   t0                    ; (y >> 3) * 16
            asl
            asl
            clc
            adc   t0                    ; * 80
            clc
            adc   CpL
            sta   CpL
            stz   t3                    ; x (even)
:px         lda   t3
            cmp   pw
            bcs   :next
            asl
            tax
            lda   LineV,x
            sta   t2
            lda   CpMode
            bne   :px1
            lda   t2                    ; mode 0: 2 pixels a byte
            and   #$000F
            tax
            lda   M0Bits,x
            and   #$00FF
            sta   t1
            lda   t3
            and   #$0002
            beq   :left
            lsr   t1
:left       lda   t3
            lsr
            lsr
            bra   :or
:px1        lda   t3                    ; mode 1: 4 pixels a byte
            lsr
            and   #$0003
            asl
            asl
            sta   t1
            lda   t2
            and   #$0003
            ora   t1
            tax
            lda   M1Bits,x
            and   #$00FF
            sta   t1
            lda   t3
            lsr
            lsr
            lsr
:or         clc
            adc   CpL
            tay
            sep   #$20
            mx    %10
            lda   [q1],y
            ora   t1
            sta   [q1],y
            rep   #$20
            mx    %00
            inc   t3
            inc   t3
            bra   :px
:next       inc   StY
            jmp   :line
:pal        lda   q0                    ; the .PAL file, after the screen
            sta   ipg
            lda   q0+2
            sta   ipg+2
            lda   CpMode
            jsr   Put
            ldx   #2
            jsr   PutZeros
            stz   StI
:ink        lda   StI
            ldx   CpMode
            beq   :all
            and   #$0003
:all        jsr   Pal0Col
            jsr   CpcInk
            clc
            adc   #$40
            ldx   #12
:twelve     jsr   Put
            dex
            bne   :twelve
            inc   StI
            lda   StI
            cmp   #16
            bcc   :ink
            lda   #$54                  ; the border: black
            ldx   #12
:border     jsr   Put
            dex
            bne   :border
            ldx   #32
            jsr   PutZeros
            lda   #239
            sta   opal
            lda   #16512                ; (the screen's file: the header and memory)
            sta   outl
            stz   outl+2
            jmp   Done06

* CpcInk: A = a 12-bit colour. Out: A = the hardware number of the closest CPC
* colour (each channel off, half or full; the first number with it).
CpcInk      sta   t2
            xba
            and   #$000F
            tax
            lda   CpcLvl,x
            and   #$00FF
            sta   t3                    ; red x 9
            asl
            asl
            asl
            clc
            adc   t3
            sta   t3
            lda   t2
            lsr
            lsr
            lsr
            lsr
            and   #$000F
            tax
            lda   CpcLvl,x
            and   #$00FF
            sta   t1                    ; green x 3
            asl
            clc
            adc   t1
            clc
            adc   t3
            sta   t3
            lda   t2
            and   #$000F
            tax
            lda   CpcLvl,x
            and   #$00FF
            clc
            adc   t3
            tax
            lda   CpcHw,x
            and   #$00FF
            rts

* CpcHeader: the AMSDOS header, its name from the file's: up to its first
* dot, in capitals, 8 letters at most, padded with spaces.
CpcHeader   lda   [pathp]               ; after the last ":" or "/"
            inc
            sta   t2                    ; (the last character's place)
            ldy   #2
            sty   t3
:find       cpy   t2
            beq   :chk
            bcs   :at
:chk        lda   [pathp],y
            and   #$00FF
            cmp   #':'
            beq   :sep
            cmp   #'/'
            bne   :nx
:sep        tya
            inc
            sta   t3
:nx         iny
            bra   :find
:at         lda   #0                    ; the user number
            jsr   Put
            stz   CpSum
            ldx   #0
            ldy   t3
:name       cpx   #8
            bcs   :ext
            lda   #' '
            cpy   t2
            beq   :c
            bcc   :c
            bra   :pad
:c          lda   [pathp],y
            and   #$00FF
            cmp   #'.'
            beq   :dot
            cmp   #'a'
            bcc   :up
            cmp   #'z'+1
            bcs   :up
            sec
            sbc   #$20
:up         iny
            bra   :put
:dot        ldy   #$7FFF                ; (only spaces after the dot)
:pad        lda   #' '
:put        pha
            clc
            adc   CpSum
            sta   CpSum
            pla
            jsr   Put
            inx
            bra   :name
:ext        lda   #'S'
            jsr   Put
            lda   #'C'
            jsr   Put
            lda   #'R'
            jsr   Put
            ldx   #6
            jsr   PutZeros
            lda   #2                    ; 18: binary
            jsr   Put
            ldx   #3
            jsr   PutZeros
            lda   #$C0                  ; 22: loaded at $C000
            jsr   Put
            lda   #0
            jsr   Put
            lda   #$4000                ; 24: 16384 bytes
            jsr   PutW
            lda   #$C000                ; 26: started at $C000
            jsr   PutW
            ldx   #36
            jsr   PutZeros
            lda   #$4000                ; 64: the length again (24 bits)
            jsr   PutW
            lda   #0
            jsr   Put
            lda   CpSum                 ; 67: the checksum of bytes 0-66
            clc
            adc   #'S'+'C'+'R'+2+$C0+$40+$C0+$40
            jsr   PutW
            ldx   #59
            jmp   PutZeros

*-------------------------------------------------------------
* MSX2 Screens 7 and 8, as MSX-BASIC's BSAVE writes them: $FE, start 0,
* the end, run 0, then video memory. Screen 7: 512 x 212 pixels, 4 bits
* each (the left one in the high nibble), and the 16 colours at $FA80
* (0RRR0BBB, 00000GGG): the picture's one palette, each channel rounded
* to 8 levels. Screen 8: 256 x 212, a byte a pixel: green (3 bits), red
* (3), blue (2), the colour it shows rounded. The IIgs screen (320 or 640
* x 200, the picture at its top left) is stretched over the MSX2 screen,
* each MSX2 pixel taking the IIgs pixel under its top left corner.
*-------------------------------------------------------------
SaveSC7     jsr   OnePal
            bcc   :one
            lda   #errOnePal
            sec
            rts
:one        jsr   FitsScreen
            bcc   :fits
            rts
:fits       lda   #7+$FAA0
            sta   n0
            stz   n0+2
            jsr   OutNew
            bcc   :head
            rts
:head       lda   #$00FE
            jsr   PutW
            lda   #$9F00
            jsr   PutW
            lda   #$00FA
            jsr   PutW
            lda   #0
            jsr   Put
            jsr   RowsStart
:row        jsr   RowNext
            stz   t3                    ; x
:pair       lda   t3
            jsr   Sc7Pix
            asl
            asl
            asl
            asl
            sta   t1
            lda   t3
            inc
            jsr   Sc7Pix
            ora   t1
            jsr   Put
            lda   t3
            clc
            adc   #2
            sta   t3
            cmp   #512
            bcc   :pair
            inc   MsY
            lda   MsY
            cmp   #212
            bcc   :row
            ldx   #$FA80-$D400          ; up to the palette
            jsr   PutZeros
            stz   StI
:pal        lda   StI
            jsr   Pal0Col
            sta   t2
            xba
            and   #$000F
            tax
            lda   Three,x
            and   #$00FF
            asl
            asl
            asl
            asl
            sta   t1
            lda   t2
            and   #$000F
            tax
            lda   Three,x
            and   #$00FF
            ora   t1
            jsr   Put
            lda   t2
            lsr
            lsr
            lsr
            lsr
            and   #$000F
            tax
            lda   Three,x
            and   #$00FF
            jsr   Put
            inc   StI
            lda   StI
            cmp   #16
            bcc   :pal
            jmp   Done06

* Sc7Pix: A = x (0-511). Out: A = the palette entry there (0 outside the
* picture): IIgs x = x * 640 / 512 or x * 320 / 512.
Sc7Pix      sta   t0
            ldx   p640
            beq   :n
            lsr
            lsr
            clc
            adc   t0
            bra   :sx
:n          asl
            asl
            clc
            adc   t0
            lsr
            lsr
            lsr
:sx         jmp   RowEntry

* RowsStart, RowNext: MSX2 line MsY (0-211) shows IIgs line MsSy = MsY * 200
* / 212, read with LoadLine when it changes (MsIn: 1 if inside the picture).
RowsStart   stz   MsY
            stz   MsSy
            stz   MsNum
            lda   #$FFFF
            sta   MsLast
            rts
RowNext     lda   MsSy
            cmp   ph
            bcs   :out
            cmp   MsLast
            beq   :in
            sta   MsLast
            jsr   LoadLine
            jsr   LineBytes8
:in         lda   #1
            sta   MsIn
            bra   :step
:out        stz   MsIn
:step       lda   MsNum                 ; the next line's
            clc
            adc   #50
:div        cmp   #53
            bcc   :kept
            sbc   #53
            inc   MsSy
            bra   :div
:kept       sta   MsNum
            rts

* RowEntry: A = IIgs x. Out: A = the entry it shows on the line RowNext read
* (0 outside the picture).
RowEntry    ldx   MsIn
            beq   :zero
            cmp   pw
            bcs   :zero
            asl
            tax
            lda   LineE,x
            rts
:zero       lda   #0
            rts

* LineBytes8: LineB = each entry's Screen 8 byte, for the line LoadLine read.
LineBytes8  stz   StE
:e          lda   StE
            jsr   EntryCol
            sta   t2
            lsr
            lsr
            lsr
            lsr
            and   #$000F
            tax
            lda   Three,x
            and   #$0007
            xba
            lsr
            lsr
            lsr
            sta   t1                    ; green << 5
            lda   t2
            xba
            and   #$000F
            tax
            lda   Three,x
            and   #$0007
            asl
            asl
            ora   t1
            sta   t1                    ; red << 2
            lda   t2
            and   #$000F
            tax
            lda   Two,x
            and   #$0003
            ora   t1
            pha
            lda   StE
            asl
            tax
            pla
            sta   LineB,x
            inc   StE
            lda   StE
            cmp   #16
            bcc   :e
            rts

SaveSC8     jsr   FitsScreen
            bcc   :fits
            rts
:fits       lda   #7+54272
            sta   n0
            stz   n0+2
            jsr   OutNew
            bcc   :head
            rts
:head       lda   #$00FE
            jsr   PutW
            lda   #$FF00
            jsr   PutW
            lda   #$00D3
            jsr   PutW
            lda   #0
            jsr   Put
            jsr   RowsStart
:row        jsr   RowNext
            stz   t3
:px         lda   t3                    ; IIgs x = x * 640 / 256 or x * 320 / 256
            ldx   p640
            beq   :n
            lsr
            clc
            adc   t3
            clc
            adc   t3
            bra   :sx
:n          lsr
            lsr
            clc
            adc   t3
:sx         ldx   MsIn
            beq   :zero
            cmp   pw
            bcs   :zero
            asl
            tax
            lda   LineE,x
            asl
            tax
            lda   LineB,x
            bra   :put
:zero       lda   #0
:put        jsr   Put
            inc   t3
            lda   t3
            cmp   #256
            bcc   :px
            inc   MsY
            lda   MsY
            cmp   #212
            bcc   :row
            jmp   Done06

*-------------------------------------------------------------
* MacPaint: a 512-byte header (zeros), then 720 lines of 576 dots, 72
* bytes each, packed with PackBits. The picture as it looks (320 mode
* pixels twice as wide, every line twice) is fitted into the page keeping
* its proportions, at the top left, each dot taking the pixel under it; a
* dot is black where the colour's brightness (5 red + 9 green + 2 blue)
* is below the 4 x 4 ordered dither's threshold (15 t + 8).
*-------------------------------------------------------------
SaveMac     lda   pw                    ; as it looks: dw x dh
            ldx   p640
            bne   :w
            asl
:w          sta   MpDW
            lda   ph
            asl
            sta   MpDH
            lda   MpDW                  ; wider than the page's 576 : 720?
            ldx   #720
            jsr   Mul16
            lda   MLo
            sta   n1
            lda   MHi
            sta   n1+2
            lda   MpDH
            ldx   #576
            jsr   Mul16
            lda   n1+2
            cmp   MHi
            bne   :cmp
            lda   n1
            cmp   MLo
:cmp        bcc   :tall
            lda   #576                  ; the width fills it
            sta   MpOW
            lda   MpDW
            jsr   Divide
            bra   :oh
:tall       lda   #720                  ; the height fills it
            sta   MpOH
            lda   MpDW
            ldx   #720
            jsr   Mul16
            lda   MpDH
            jsr   Divide
            bne   :ow
            inc
:ow         sta   MpOW
            bra   :cols
:oh         bne   :oh1
            inc
:oh1        sta   MpOH
:cols       stz   t3                    ; SxTab: x * pw / ow
:col        lda   t3
            cmp   MpOW
            bcs   :made
            ldx   pw
            jsr   Mul16
            lda   MpOW
            jsr   Divide
            pha
            lda   t3
            asl
            tax
            pla
            sta   SxTab,x
            inc   t3
            bra   :col
:made       lda   #53792                ; (512 + 720 x 74: Merlin reads left to right)
            sta   n0
            stz   n0+2
            jsr   OutNew
            bcc   :head
            rts
:head       ldx   #512
            jsr   PutZeros
            lda   #72
            sta   PkLen
            lda   #$FFFF
            sta   MsLast
            stz   StY
:line       ldx   #0
:clr        stz   PkBuf,x
            inx
            inx
            cpx   #72
            bcc   :clr
            lda   StY
            cmp   MpOH
            bcs   :pack
            ldx   ph                    ; IIgs line y * ph / oh
            jsr   Mul16
            lda   MpOH
            jsr   Divide
            cmp   MsLast
            beq   :dots
            sta   MsLast
            jsr   LoadLine
            jsr   LineBright
:dots       jsr   MacDots
:pack       jsr   PackBits
            inc   StY
            lda   StY
            cmp   #720
            bcc   :line
            jmp   Done06

* LineBright: LineB = each entry's brightness (5 red + 9 green + 2 blue).
LineBright  stz   StE
:e          lda   StE
            jsr   EntryCol
            sta   t2
            xba
            and   #$000F
            sta   t1
            asl
            asl
            clc
            adc   t1
            sta   t1                    ; 5 red
            lda   t2
            lsr
            lsr
            lsr
            lsr
            and   #$000F
            sta   t0
            asl
            asl
            asl
            clc
            adc   t0
            clc
            adc   t1
            sta   t1                    ; 9 green
            lda   t2
            and   #$000F
            asl
            clc
            adc   t1                    ; 2 blue
            pha
            lda   StE
            asl
            tax
            pla
            sta   LineB,x
            inc   StE
            lda   StE
            cmp   #16
            bcc   :e
            rts

* MacDots: PkBuf = line StY's dots (MpOW of them).
MacDots     lda   StY
            and   #$0003
            asl
            asl
            sta   MpRow                 ; (the threshold row)
            stz   t3
:px         lda   t3
            cmp   MpOW
            bcs   :done
            asl
            tax
            lda   SxTab,x
            asl
            tax
            lda   LineE,x
            asl
            tax
            lda   LineB,x
            sta   t2
            lda   t3
            and   #$0003
            ora   MpRow
            tax
            lda   Thr,x
            and   #$00FF
            cmp   t2
            bcc   :next
            beq   :next
            lda   t3                    ; brightness < threshold: black
            and   #$0007
            tax
            lda   BitM,x
            and   #$00FF
            sta   t1
            lda   t3
            lsr
            lsr
            lsr
            tax
            sep   #$20
            mx    %10
            lda   PkBuf,x
            ora   t1
            sta   PkBuf,x
            rep   #$20
            mx    %00
:next       inc   t3
            bra   :px
:done       rts

*-------------------------------------------------------------
* PC Paintbrush (.PCX), version 5: 8 bits a pixel, one plane, each line
* run-length coded, the 256-colour palette at the end ($0C, then red,
* green, blue). A picture with one palette keeps its 16 colours in their
* order; several palettes become a palette of the colours used, in the
* order they first come, up to 256. The pixels as they are.
*-------------------------------------------------------------
SavePCX     stz   PxMulti
            jsr   OnePal
            bcc   :one
            jsr   PcxColours
            bcc   :count
            rts
:one        lda   #16
            sta   NCol
            ldx   #0
:p16        txa
            lsr
            phx
            jsr   Pal0Col
            plx
            and   #$0FFF
            sta   Cmap,x
            inx
            inx
            cpx   #32
            bcc   :p16
:count      lda   pw                    ; bytes a line (even)
            inc
            and   #$FFFE
            sta   PxLine
            asl
            ldx   ph
            jsr   Mul16
            lda   MLo
            clc
            adc   #128+769
            sta   n0
            lda   MHi
            adc   #0
            sta   n0+2
            jsr   OutNew
            bcc   :head
            rts
:head       lda   #$050A                ; manufacturer, version 5
            jsr   PutW
            lda   #$0801                ; run-length coded, 8 bits
            jsr   PutW
            ldx   #4
            jsr   PutZeros
            lda   pw
            dec
            jsr   PutW
            lda   ph
            dec
            jsr   PutW
            lda   #72
            jsr   PutW
            lda   #72
            jsr   PutW
            stz   StI                   ; the first 16 colours
:hc         lda   StI
            jsr   PutCmap
            inc   StI
            lda   StI
            cmp   #16
            bcc   :hc
            lda   #$0100                ; reserved, one plane
            jsr   PutW
            lda   PxLine
            jsr   PutW
            lda   #1                    ; a colour palette
            jsr   PutW
            ldx   #58
            jsr   PutZeros
            stz   StY
:line       lda   StY
            cmp   ph
            bcs   :pal
            jsr   LoadLine
            jsr   PcxLine
            inc   StY
            bra   :line
:pal        lda   #$0C
            jsr   Put
            stz   StI
:c          lda   StI
            jsr   PutCmap
            inc   StI
            lda   StI
            cmp   #256
            bcc   :c
            jmp   Done06

* PutCmap: colour A of Cmap as red, green, blue (0 past NCol).
PutCmap     cmp   NCol
            bcc   :col
            ldx   #3
            jmp   PutZeros
:col        asl
            tax
            lda   Cmap,x
            sta   t2
            xba
            jsr   Put17
            lda   t2
            lsr
            lsr
            lsr
            lsr
            jsr   Put17
            lda   t2
Put17       and   #$000F                ; (n * 17)
            sta   t1
            asl
            asl
            asl
            asl
            clc
            adc   t1
            jmp   Put

* PcxColours: Seen (a word for each 12-bit colour: its index + 1) and Cmap,
* the colours of the picture in the order they first come. Out: carry
* clear, or carry set and A = the error (more than 256).
PcxColours  lda   #1
            sta   PxMulti
            ldx   #0
:clr        stz   Seen,x
            inx
            inx
            cpx   #8192
            bcc   :clr
            stz   NCol
            stz   StY
:line       lda   StY
            cmp   ph
            bcs   :done
            jsr   LoadLine
            stz   t3
:px         lda   t3
            cmp   pw
            bcs   :next
            asl
            tax
            lda   LineE,x
            jsr   EntryCol
            asl
            tax
            lda   Seen,x
            bne   :have
            lda   NCol
            cmp   #256
            bcs   :many
            inc
            sta   NCol
            sta   Seen,x
            txa
            lsr
            pha
            lda   NCol
            dec
            asl
            tax
            pla
            sta   Cmap,x
:have       inc   t3
            bra   :px
:next       inc   StY
            bra   :line
:done       clc
            rts
:many       lda   #errPCX256
            sec
            rts

* PcxLine: the line LoadLine read, its indexes run-length coded: a run of 2
* to 63, or a byte of $C0 or more, as $C0 + n and the byte, any other byte
* as it is.
PcxLine     ldx   #0                    ; LineI: each pixel's index
:ix         txa
            lsr
            cmp   pw
            bcs   :pad
            lda   LineE,x
            ldy   PxMulti
            beq   :got
            phx
            jsr   EntryCol
            asl
            tax
            lda   Seen,x
            dec
            plx
            bra   :got
:pad        lda   #0
:got        sta   LineI,x
            inx
            inx
            txa
            lsr
            cmp   PxLine
            bcc   :ix
            stz   PkI
:loop       lda   PkI
            cmp   PxLine
            bcs   :done
            asl
            tax
            lda   LineI,x
            sta   PkB
            lda   #1
            sta   PkRun
:run        lda   PkI
            clc
            adc   PkRun
            cmp   PxLine
            bcs   :ran
            asl
            tax
            lda   LineI,x
            cmp   PkB
            bne   :ran
            lda   PkRun
            cmp   #63
            bcs   :ran
            inc   PkRun
            bra   :run
:ran        lda   PkRun
            cmp   #2
            bcs   :rep
            lda   PkB
            cmp   #$C0
            bcc   :plain
:rep        lda   PkRun
            ora   #$C0
            jsr   Put
:plain      lda   PkB
            jsr   Put
            lda   PkI
            clc
            adc   PkRun
            sta   PkI
            bra   :loop
:done       rts

*-------------------------------------------------------------
* Portable Pixmap (.PPM, P6): "P6", the width and height, 255, then red,
* green and blue for each pixel: the picture as it looks (as PNG saves
* it: 320 mode pixels twice as wide, every line twice).
*-------------------------------------------------------------
SavePPM     lda   pw                    ; the size as it looks
            ldx   p640
            bne   :w
            asl
:w          sta   PpW
            lda   ph
            asl
            sta   PpH
            lda   #$3650                ; "P6"
            sta   HdrBuf
            lda   #$0A
            sta   HdrBuf+2
            ldx   #3
            lda   PpW
            jsr   Decimal
            lda   #' '
            sta   HdrBuf,x
            inx
            lda   PpH
            jsr   Decimal
            lda   #$0A
            sta   HdrBuf,x
            inx
            lda   #$3532                ; "255"
            sta   HdrBuf,x
            inx
            inx
            lda   #$0A35
            sta   HdrBuf,x
            inx
            inx
            stx   PpHdr
            lda   PpW                   ; the size: header + w x h x 3
            ldx   PpH
            jsr   Mul16
            lda   MLo
            sta   n0
            lda   MHi
            sta   n0+2
            asl   MLo
            rol   MHi
            lda   MLo
            clc
            adc   n0
            sta   n0
            lda   MHi
            adc   n0+2
            sta   n0+2
            lda   n0
            clc
            adc   PpHdr
            sta   n0
            lda   n0+2
            adc   #0
            sta   n0+2
            jsr   OutNew
            bcc   :head
            rts
:head       lda   #HdrBuf
            ldx   PpHdr
            jsr   PutBytes
            lda   PpW                   ; bytes a row
            asl
            clc
            adc   PpW
            sta   PpRow
            stz   StY
:line       lda   StY
            cmp   ph
            bcs   :done
            jsr   LoadLine
            ldy   #0                    ; RowBuf: red, green, blue
            stz   t3
:px         lda   t3
            cmp   pw
            bcs   :out
            asl
            tax
            lda   LineE,x
            phy
            jsr   EntryCol
            ply
            sta   t2
            jsr   Rgb3
            lda   p640
            bne   :one
            jsr   Rgb3
:one        inc   t3
            bra   :px
:out        lda   #RowBuf               ; the row, twice
            ldx   PpRow
            jsr   PutBytes
            lda   #RowBuf
            ldx   PpRow
            jsr   PutBytes
            inc   StY
            bra   :line
:done       jmp   Done06

* Rgb3: colour t2 as 3 bytes at RowBuf,y (n * 17); y moves on.
Rgb3        lda   t2
            xba
            jsr   :ch
            lda   t2
            lsr
            lsr
            lsr
            lsr
            jsr   :ch
            lda   t2
:ch         and   #$000F
            sta   t1
            asl
            asl
            asl
            asl
            clc
            adc   t1
            sep   #$20
            mx    %10
            sta   RowBuf,y
            rep   #$20
            mx    %00
            iny
            rts

* Decimal: A (1-65535) as decimal digits at HdrBuf,x; x moves on.
Decimal     ldy   #0                    ; (the digits, last first, on the stack)
:div        sta   MLo
            stz   MHi
            phx
            phy
            lda   #10
            jsr   Divide
            ply
            plx
            pha                         ; the quotient
            lda   MRem
            clc
            adc   #'0'
            sta   t0
            pla
            pei   t0
            iny
            cmp   #0
            bne   :div
:put        pla
            sep   #$20
            mx    %10
            sta   HdrBuf,x
            rep   #$20
            mx    %00
            inx
            dey
            bne   :put
            rts

*-------------------------------------------------------------
* Tables (made by GS Remap's rules: test/make_more_save.py checks them)
*-------------------------------------------------------------
* The hardware number of each CPC colour, by red, green and blue level (0
* off, 1 half, 2 full: 9 r + 3 g + b), and each 4-bit channel's level.
*-------------------------------------------------------------
* "3200 color" ($C1/$0002) and DreamGrafix ($C0/$8005)
*-------------------------------------------------------------

* Need320: carry clear if the picture is in 320 mode on every line and at most
* one screen; else carry set and A = the error.
Need320     lda   p640
            bne   :no
            lda   #0
            jsr   AllMode
            bcs   :no
            lda   pw
            cmp   #321
            bcs   :no
            lda   ph
            cmp   #201
            bcs   :no
            clc
            rts
:no         lda   #err320Any
            sec
            rts

* Save3200: the 200 lines' pixels, then each line's colour table, last
* colour first (lines past the picture: 0).
Save3200    jsr   Need320
            bcc   :ok
            rts
:ok         lda   #38400
            sta   n0
            stz   n0+2
            jsr   OutNew
            bcc   :rows
            rts
:rows       jsr   PutRows
            stz   StY
:tab        lda   StY
            jsr   PutTable
            inc   StY
            lda   StY
            cmp   #200
            bcc   :tab
            lda   #$00C1
            sta   otype
            lda   #$0002
            sta   oaux
            stz   oaux+2
            clc
            rts

* PutRows: 200 lines of 160 bytes, the picture's pixels (0 past it).
PutRows     stz   StY
:line       lda   StY
            cmp   ph
            bcc   :pic
            ldx   #160
            jsr   PutZeros
            bra   :next
:pic        jsr   LoadLine
            ldx   #0                    ; (pixel x 2)
:byte       jsr   :pix
            asl
            asl
            asl
            asl
            sta   t3
            inx
            inx
            jsr   :pix
            ora   t3
            jsr   Put
            inx
            inx
            cpx   #640
            bcc   :byte
:next       inc   StY
            lda   StY
            cmp   #200
            bcc   :line
            rts
:pix        cpx   LnEnd
            bcs   :zero
            lda   LineV,x
            rts
:zero       lda   #0
            rts

* PutTable: line A's colour table, last colour first (32 zeros past the
* picture).
PutTable    cmp   ph
            bcc   :pic
            ldx   #32
            jmp   PutZeros
:pic        jsr   LineTable
            clc
            adc   #30
            tay
            ldx   #16
:c          lda   [scrp],y
            and   #$0FFF
            jsr   PutW
            dey
            dey
            dex
            bne   :c
            rts

* SaveDG: a 256 color DreamGrafix picture: the $C1 layout (the pixels, 256
* control bytes, 16 colour tables, those no line uses 0) and 512 spare bytes
* (33280 bytes); or, with a palette for every line (L32), a "3200 color"
* one: the pixels, each line's table last colour first, and 512 spare bytes
* (38912 bytes). Packed with LZW after them in the same buffer, then
* DreamGrafix's trailer (the kind, 0 or 1; 200; 320; "DreamWorld").
SaveDG      jsr   Need320
            bcc   :ok
            rts
:ok         lda   #$7C11                ; 38912 + 58368 + 17 = $17C11 (LZW: 12
            sta   n0                    ; bits a byte at most)
            lda   #$0001
            sta   n0+2
            jsr   OutNew
            bcc   :rows
            rts
:rows       jsr   PutRows
            lda   L32
            beq   :c1
            stz   StY                   ; "3200 color": the line tables
:lt         lda   StY
            jsr   PutTable
            inc   StY
            lda   StY
            cmp   #200
            bcc   :lt
            lda   #38912
            sta   LzLen
            jmp   :spare
:c1         lda   #33280
            sta   LzLen
            stz   StY
:scb        lda   StY
            cmp   ph
            bcs   :z
            clc
            adc   cscb
            tay
            lda   [scrp],y
            and   #$00FF
            bra   :put
:z          lda   #0
:put        jsr   Put
            inc   StY
            lda   StY
            cmp   #256
            bcc   :scb
            stz   StI
:pal        jsr   PalUsed
            bcs   :pz
            lda   StI
            asl
            asl
            asl
            asl
            asl
            clc
            adc   cpal
            tay
            ldx   #16
:pc         lda   [scrp],y
            and   #$0FFF
            jsr   PutW
            iny
            iny
            dex
            bne   :pc
            bra   :pn
:pz         ldx   #32
            jsr   PutZeros
:pn         inc   StI
            lda   StI
            cmp   #16
            bcc   :pal
:spare      ldx   #512
            jsr   PutZeros
            lda   outp                  ; the 33280 bytes: LZW's input
            sta   n1
            lda   outp+2
            sta   n1+2
            lda   q0                    ; the file starts after them
            sta   outp
            lda   q0+2
            sta   outp+2
            stz   outl
            stz   outl+2
            jsr   Lzw
            lda   #0                    ; the kind: 0 256 colors, 1 "3200"
            ldx   L32
            beq   :kind
            inc
:kind       jsr   PutW
            lda   #200
            jsr   PutW
            lda   #320
            jsr   PutW
            lda   #10
            jsr   Put
            lda   #TxDW
            ldx   #10
            jsr   PutBytes
            lda   #$00C0
            sta   otype
            lda   #$8005
            sta   oaux
            stz   oaux+2
            clc
            rts

* PalUsed: carry clear if a line of the picture uses colour table StI.
PalUsed     ldx   #0
:l          cpx   ph
            bcs   :no
            txa
            clc
            adc   cscb
            tay
            lda   [scrp],y
            and   #$000F
            cmp   StI
            beq   :yes
            inx
            bra   :l
:yes        clc
            rts
:no         sec
            rts

* Lzw: the LzLen bytes at [n1] to the output, as GS Remap's LZW.encode
* (DreamGrafix's): a clear code ($100) first, 9-bit codes growing to 12 bits
* once the next free code passes the width's top, a clear code when all 4096
* are used, the end code ($101) last; low bit first. The table: Child (each
* code's first longer code), Sib (the next one with the same prefix), Last.
Lzw         jsr   LzReset
            stz   BitLo
            stz   BitHi
            stz   NBits
            lda   #$100
            jsr   Emit
            lda   [n1]
            and   #$00FF
            sta   LzWc
            lda   #1
            sta   LzI
:next       ldy   LzI
            cpy   LzLen
            bcc   :byte
            jmp   :end
:byte       lda   [n1],y
            and   #$00FF
            sta   LzC
            inc   LzI
            lda   LzWc                  ; w + c already a code?
            asl
            tax
            lda   Child,x
:find       beq   :new
            sta   t1
            tax
            lda   Last,x
            and   #$00FF
            cmp   LzC
            beq   :found
            lda   t1
            asl
            tax
            lda   Sib,x
            bra   :find
:found      lda   t1
            sta   LzWc
            bra   :next
:new        lda   LzWc
            jsr   Emit
            lda   LzNext
            cmp   #4096
            bcs   :full
            tax                         ; Last[next] = c
            sep   #$20
            mx    %10
            lda   LzC
            sta   Last,x
            rep   #$20
            mx    %00
            txa
            asl
            tax
            stz   Child,x
            lda   LzWc
            asl
            tay
            lda   Child,y
            sta   Sib,x
            lda   LzNext
            sta   Child,y
            inc   LzNext
            lda   LzW                   ; past the top: one bit wider
            cmp   #12
            bcs   :w
            lda   LzTop
            cmp   LzNext
            bcs   :w
            inc   LzW
            asl   LzTop
:w          lda   LzC
            sta   LzWc
            jmp   :next
:full       lda   #$100
            jsr   Emit
            jsr   LzReset
            bra   :w
:end        lda   LzWc
            jsr   Emit
            lda   #$101
            jsr   Emit
            lda   NBits
            beq   :x
            lda   BitLo
            jsr   Put
:x          rts

LzReset     ldx   #0
:z          stz   Child,x
            inx
            inx
            cpx   #512
            bcc   :z
            lda   #9
            sta   LzW
            lda   #512
            sta   LzTop
            lda   #$102
            sta   LzNext
            rts

* Emit: code A, LzW bits wide, after the bits not yet written (BitLo, BitHi:
* NBits of them); whole bytes to the output.
Emit        sta   t2
            stz   t3
            ldx   NBits
            beq   :or
:sh         asl   t2
            rol   t3
            dex
            bne   :sh
:or         lda   t2
            ora   BitLo
            sta   BitLo
            lda   t3
            ora   BitHi
            sta   BitHi
            lda   NBits
            clc
            adc   LzW
            sta   NBits
:out        lda   NBits
            cmp   #8
            bcc   :done
            lda   BitLo
            jsr   Put
            lda   BitLo                 ; 8 bits on
            xba
            and   #$00FF
            sta   BitLo
            lda   BitHi
            xba
            pha
            and   #$FF00
            ora   BitLo
            sta   BitLo
            pla
            and   #$00FF
            sta   BitHi
            lda   NBits
            sec
            sbc   #8
            sta   NBits
            bra   :out
:done       rts

CpcHw       db    20,4,21,22,6,23,18,2,19,28,24,29,30,0,31,26,25,27,12,5,13,14,7,15,10,3,11
CpcLvl      db    0,0,0,0,1,1,1,1,1,1,1,1,2,2,2,2
* 4-bit channel to the MSX2's 8 levels, (n * 14 + 15) / 30, and to 4, (n * 6 + 15) / 30.
Three       db    0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
Two         db    0,0,0,1,1,1,1,1,2,2,2,2,2,3,3,3
* 4-bit channel to the STE's form: the top three bits, the lowest in bit 3.
ChST        db    0,8,1,9,2,10,3,11,4,12,5,13,6,14,7,15
* CPC mode 0: the bits of the left pixel's value (the right one's: one
* bit further right); mode 1: pixel k (0-3) with value v: 4 k + v.
M0Bits      db    0,128,8,136,32,160,40,168,2,130,10,138,34,162,42,170
M1Bits      db    0,128,8,136,0,64,4,68,0,32,2,34,0,16,1,17
* MacPaint: the 4 x 4 ordered dither's thresholds, 15 t + 8.
Thr         db    8,128,38,158,188,68,218,98,53,173,23,143,233,113,203,83
BitM        db    $80,$40,$20,$10,$08,$04,$02,$01
PMasks      dw    1,2,4,8

*-------------------------------------------------------------
* Info on format texts
*-------------------------------------------------------------
InfoTx      da    FiSvPC1,FiSvPC2,FiSvCPC0,FiSvCPC1,FiSvSC7,FiSvSC8,FiSvMac,FiSvPCX,FiSvPPM
            da    FiSv3200,FiSvDG,FiSvPanel,FiSvDeskBG

FiSvPC1     asc   '93/Atari ST Degas Elite low resolution (.PC1): 320 x 200 in 16 colors, packed '
            asc   'with PackBits a line and a bit plane at a time, as Degas Elite writes it.',0D
            asc   'The picture must be a 320 mode screen with one palette, 320 x 200 at most (a '
            asc   'smaller one sits at the top left). Each color keeps the STE',27,'s 16 levels '
            asc   'a channel; a plain ST shows 8 of them./^#0',00

FiSvPC2     asc   '93/Atari ST Degas Elite medium resolution (.PC2): 640 x 200 in 4 colors, '
            asc   'packed as Degas Elite packs it.',0D,'The picture must be a 640 mode screen '
            asc   'with one palette whose four colors are the same in every column (640 mode, '
            asc   'not 640 dither mode), 640 x 200 at most. Each color keeps the STE',27,'s 16 '
            asc   'levels a channel; a plain ST shows 8 of them./^#0',00

FiSvCPC0    asc   '93/Amstrad CPC Mode 0 (.SCR): 160 x 200 in 16 colors, the CPC',27,'s 16K of '
            asc   'screen memory after an AMSDOS header (16512 bytes), and its colors in an OCP '
            asc   'Art Studio .PAL file beside it (PICTURE.SCR, PICTURE.PAL).',0D,'The picture '
            asc   'must be a 320 mode screen with one palette, 320 x 200 at most; each CPC pixel, '
            asc   'twice as wide, takes the left one of each pair of pixels. Each color becomes '
            asc   'the closest of the CPC',27,'s 27 (each channel off, half or full)./^#0',00

FiSvCPC1    asc   '93/Amstrad CPC Mode 1 (.SCR): 320 x 200 in 4 colors, the CPC',27,'s 16K of '
            asc   'screen memory after an AMSDOS header (16512 bytes), and its colors in an OCP '
            asc   'Art Studio .PAL file beside it (PICTURE.SCR, PICTURE.PAL).',0D,'The picture '
            asc   'must be a 640 mode screen with one palette whose four colors are the same in '
            asc   'every column (640 mode, not 640 dither mode), 640 x 200 at most; each CPC '
            asc   'pixel takes the left one of each pair of pixels. Each color becomes the '
            asc   'closest of the CPC',27,'s 27 (each channel off, half or full)./^#0',00

FiSvSC7     asc   '93/MSX2 Screen 7 (.SC7): 512 x 212 in 16 colors, as MSX-BASIC',27,'s BSAVE '
            asc   'writes it with the palette (64167 bytes).',0D,'The picture must use one '
            asc   'palette (any mode). The IIgs screen is stretched over the whole MSX2 screen, '
            asc   'each MSX2 pixel taking the IIgs pixel under it, and each color is rounded to '
            asc   'the MSX2',27,'s 8 levels a channel./^#0',00

FiSvSC8     asc   '93/MSX2 Screen 8 (.SC8): 256 x 212 in the MSX2',27,'s 256 fixed colors '
            asc   '(green and red in 8 levels, blue in 4), as MSX-BASIC',27,'s BSAVE writes it '
            asc   '(54279 bytes).',0D,'Any picture, in any mode and with any palettes: the IIgs '
            asc   'screen is stretched over the whole MSX2 screen, each MSX2 pixel taking the '
            asc   'color of the IIgs pixel under it, rounded./^#0',00

FiSvMac     asc   '93/MacPaint: the Macintosh',27,'s black & white picture, 576 x 720 dots, '
            asc   'packed (a 512-byte header, then PackBits a line at a time).',0D,'The picture '
            asc   'as it looks (square pixels) is fitted into the page keeping its proportions, at '
            asc   'the top left (a full screen fills 576 x 360), and dithered with a 4 x 4 '
            asc   'pattern by the brightness of each color./^#0',00

FiSvPCX     asc   '93/PC Paintbrush (.PCX): the PC',27,'s paint format, version 5, 8 bits a '
            asc   'pixel and run-length coded, with a 256-color palette at its end.',0D,'The '
            asc   'pixels and colors stay exactly as they are: a picture with one palette keeps '
            asc   'its 16 colors in their order, several palettes become one palette of the '
            asc   'colors used. A picture with more than 256 colors can',27,'t be saved as '
            asc   'PCX./^#0',00

FiSvPPM     asc   '93/Portable Pixmap (.PPM): the plain true color format of Unix tools (P6: a '
            asc   'short text header, then red, green and blue for each pixel).',0D,'Written as '
            asc   'it looks, with square pixels: lines twice and 320 mode pixels twice across (a '
            asc   'full screen gives 640 x 400). Each pixel keeps the color it shows, whatever '
            asc   'its palette./^#0',00

*-------------------------------------------------------------
* Variables
*-------------------------------------------------------------
FiSv3200    asc   '93/"3200 color" picture: ProDOS type $C1 (PIC), aux type $0002, a color '
            asc   'table for each of the 200 lines (38400 bytes: the pixels, then the tables, '
            asc   'each stored last color first), as Brooks pictures are written.',0D
            asc   'The picture must be in 320 mode, 320 x 200 at most; a smaller one goes at the '
            asc   'top left, on black. Each line keeps the colors of its own palette (remapped '
            asc   'with a palette for every line, all 200 of them)./^#0',00
FiSvDG      asc   '93/DreamGrafix: the format of the DreamGrafix paint program, ProDOS type $C0 '
            asc   '(PNT), aux type $8005, LZW compressed, with DreamGrafix',27,'s "DreamWorld" '
            asc   'trailer.',0D
            asc   'The picture must be in 320 mode, 320 x 200 at most, as DreamGrafix paints; a '
            asc   'smaller one goes at the top left, on black. It is saved as a 256 color picture '
            asc   '(16 palettes), or, remapped with a palette for every line, as a "3200 color" '
            asc   'one./^#0',00
FiSvPanel   asc   '93/Print Shop IIgs full panel: a picture as large as a panel of a Print Shop '
            asc   'IIgs page, ProDOS type $F8, aux type $C324: 440 x 364 dots in 8 colors, a plane '
            asc   'for each color used, packed as Print Shop IIgs packs them.',0D,'The picture is '
            asc   'fitted to the panel and dithered in these colors. Print Shop save options '
            asc   'choose the dithering and the size./^#0',00
FiSvDeskBG  asc   '93/Desktop background INIT, standard colors: the picture saved as the desktop '
            asc   'background INIT (a startup file, ProDOS type $B7, for the SYSTEM.SETUP folder), '
            asc   'made for the desktop first: fitted to 640 x 200 and dithered in the standard 640 '
            asc   'mode colors the Finder and other desktop programs use, so their menus, windows '
            asc   'and icons keep their colors.',0D,'Each column has four of them: black, red, green '
            asc   'and white, then black, blue, yellow and white. Desktop save options choose the '
            asc   'dithering and the size; a picture that keeps its proportions is centred on light '
            asc   'blue./^#0',00

LnY         dw    0
LnEnd       dw    0
LinePal     dw    0
Pal0        dw    0
OpY         dw    0
OpAt        dw    0
OpI         dw    0
FrameW      dw    0
PkI         dw    0
PkLit       dw    0
PkFrom      dw    0
PkK         dw    0
PkB         dw    0
PkRun       dw    0
PkLen       dw    0
MA          dw    0
MAh         dw    0
MB          dw    0
MLo         dw    0
MHi         dw    0
MD          dw    0
MQ          dw    0
MRem        dw    0
StMed       dw    0
StPl        dw    0
StP         dw    0
StY         dw    0
StI         dw    0
StE         dw    0
Lim         dw    0
CpMode      dw    0
CpL         dw    0
CpSum       dw    0
MsY         dw    0
MsSy        dw    0
MsNum       dw    0
MsLast      dw    0
MsIn        dw    0
MpDW        dw    0
MpDH        dw    0
MpOW        dw    0
MpOH        dw    0
MpRow       dw    0
PxMulti     dw    0
PxLine      dw    0
NCol        dw    0
PpW         dw    0
PpH         dw    0
PpHdr       dw    0
PpRow       dw    0
LzI         dw    0
LzLen       dw    0
LzC         dw    0
LzWc        dw    0
LzW         dw    0
LzTop       dw    0
LzNext      dw    0
BitLo       dw    0
BitHi       dw    0
NBits       dw    0
TxDW        asc   'DreamWorld'
Child       ds    8192                  ; LZW: each code's first longer code,
Sib         ds    8192                  ; the next code with the same prefix,
Last        ds    4096                  ; and each code's last byte
HdrBuf      ds    24
PkBuf       ds    84
LineB       ds    32
Cmap        ds    512
LineV       ds    1288
LineE       ds    1288
LineI       ds    1288
SxTab       ds    1152
RowBuf      ds    3848
Seen        ds    8192
            put   PanelSave.s
            put   DeskSave.s
