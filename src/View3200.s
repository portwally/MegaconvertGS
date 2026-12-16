*-------------------------------------------------------------
* View3200.s - View full screen for a picture with a palette for every
* line ("3200 colors"; part of the View segment). The screen shows 16
* colour tables at a time: line y uses table y & 15 (its SCB), and as the
* beam goes down the screen each table is rewritten for the line 16 below
* the one that has just used it, so every line is shown in its own
* colours. The beam is read from the vertical counter ($C02E: $80 + line
* / 2 on lines 0-199).
*
* A table (32 bytes) must go into the slow screen memory in less than a
* line's time (64 us), so each frame runs a program made for the picture
* before the view starts: in the vertical blank, tables 0-15 for lines
* 0-15; then for each line from 16 on (each pair of lines, in the PEA
* program: the counter tells pairs apart only), a wait while the beam is
* more than 15 lines above it (its table is still in use), a skip if the
* beam has already reached it (counted in X), else its 16 colours written
* as immediate values. Two kinds of program are made:
*   PEA: with Super Hi-Res shadowing and auxiliary writes on, a push onto
*        a stack at $9Exx in bank 0 lands in bank 1 and is copied to the
*        colour tables in bank $E1: TCS, then a PEA (5 cycles) a colour.
*   direct: LDA #c, STA $9Exx with the data bank $E1 (8 cycles).
* Each is run for a frame and the one that skips fewer lines is used (in
* MAME, PEA skips none and the direct stores 42 a frame; not yet timed on
* a real IIgs). A skipped line shows the colours of the line 16 above it.
* Interrupts are off meanwhile; a key or a click ends the view.
*-------------------------------------------------------------

* View3200: the picture (already drawn by Full) shown with every line's
* own colours until a key or a click (TestFr not 0: for that many frames).
* Late: the lines skipped (tables that couldn't be written in time).
*   out: carry set if it couldn't (no memory): Full's view stays
View3200    stz   Late
            phk                         ; FrameBack's bank, for the programs
            sep   #$20
            mx    %10
            pla
            sta   BackBank
            rep   #$20
            mx    %00
            lda   #14102-92*3           ; the PEA program (checks for pairs)
            jsr   NewCode
            bcs   :none
            sta   CodeH
            stx   CodeH+2
            lda   vw0
            sta   CodeP
            lda   vw0+2
            sta   CodeP+2
            lda   #0
            jsr   Gen
            lda   #22902                ; the direct one
            jsr   NewCode
            bcc   :two
            PushLongAt CodeH
            Tool  _DisposeHandle
:none       lda   #$FFFE                ; (tests: no memory)
            sta   Late
            sec
            rts
:two        sta   CodeH2
            stx   CodeH2+2
            lda   vw0
            sta   CodeP2
            lda   vw0+2
            sta   CodeP2+2
            lda   #1
            jsr   Gen
            ldy   #scbOffset            ; every line's SCB: its table (y & 15)
            ldx   #0
:scb        txa
            and   #$000F
            sep   #$20
            mx    %10
            sta   [vs],y
            rep   #$20
            mx    %00
            iny
            inx
            cpx   #200
            bcc   :scb
            ldx   #510                  ; bank 1's $9E00-$9FFF kept (the pushes
:keep       ldal  $019E00,x             ; land there)
            sta   Bank1,x
            dex
            dex
            bpl   :keep
            php
            sei
            sep   #$20
            mx    %10
            ldal  $00C035               ; Super Hi-Res shadowing on
            sta   OldShadow
            and   #$F7
            stal  $00C035
            ldal  $00C036               ; fast
            sta   OldSpeed
            ora   #$80
            stal  $00C036
            ldal  $00C010               ; (no key waiting)
            rep   #$20
            mx    %00
            stz   Method                ; a frame each way
            jsr   Blank
            jsr   RunFrame
            stx   SkipPea
            inc   Method
            jsr   Blank
            jsr   RunFrame
            stx   SkipDir
            txa
            xba
            ora   SkipPea
            sta   Took
            cpx   SkipPea
            bcc   :direct
            stz   Method                ; (PEA: as good or better)
:direct     jsr   Frames
            sep   #$20
            mx    %10
            lda   OldSpeed
            stal  $00C036
            lda   OldShadow
            stal  $00C035
            ldal  $00C010
            rep   #$20
            mx    %00
            ldx   #510                  ; bank 1 as it was
:back       lda   Bank1,x
            stal  $019E00,x
            dex
            dex
            bpl   :back
            plp
:up         pha                         ; (a click: the button up again, so the
            pea   0                     ; desktop doesn't get it)
            Tool  _Button
            pla
            bne   :up
            PushLongAt CodeH
            Tool  _DisposeHandle
            PushLongAt CodeH2
            Tool  _DisposeHandle
            pha                         ; (the key or click ended the view)
            pea   $FFFF
            pea   0
            Tool  _FlushEvents
            pla
            clc
            rts

* NewCode: a block of A bytes for a program. Out: A/X its handle, vw0 its
* address; carry set if no memory.
NewCode     pha
            pha
            pea   0
            pha
            lda   uid
            pha
            pea   $C018                 ; (locked, fixed, within a bank)
            PushLong 0
            Tool  _NewHandle
            bcc   :got
            pla
            pla
            sec
            rts
:got        pla
            sta   vw2
            pla
            sta   vw2+2
            ldy   #2
            lda   [vw2],y
            sta   vw0+2
            lda   [vw2]
            sta   vw0
            lda   vw2
            ldx   vw2+2
            clc
            rts

* Frames: each frame, in the vertical blank, whether to stop; then the
* program.
Frames      jsr   Blank
            lda   TestFr                ; enough frames, a key or a click?
            beq   :user
            dec   TestFr
            bne   :run
            rts
:user       sep   #$20
            mx    %10
            ldal  $00C000
            bmi   :stop
            ldal  $00C027               ; (the mouse's data there: its button)
            bpl   :noMouse
            ldal  $00C024
            pha
            ldal  $00C024
            and   1,s
            sta   1,s
            pla
            bpl   :stop                 ; (bit 7 clear: the button is down)
:noMouse    rep   #$20
            mx    %00
:run        jsr   RunFrame
            txa
            clc
            adc   Late
            sta   Late
            bra   Frames
:stop       rep   #$20
            mx    %00
            rts

* Blank: waits for the vertical blank (the counter past line 199).
Blank       sep   #$20
            mx    %10
:w          ldal  $00C02E
            cmp   #$E4
            bcc   :w
            rep   #$20
            mx    %00
            rts

* RunFrame: Method's program, run (entered by RTL: bank, then its address
* - 1, the byte before it). Out: X = the lines it skipped.
RunFrame    tsc
            sta   OldS
            ldx   Method
            bne   :dir
            sep   #$20
            mx    %10
            lda   CodeP+2
            pha
            rep   #$20
            mx    %00
            lda   CodeP
            pha
            ldx   #0
            sep   #$20
            mx    %10
            stal  $00C005               ; auxiliary writes on
            rep   #$20
            mx    %00
            rtl
:dir        sep   #$20
            mx    %10
            lda   CodeP2+2
            pha
            rep   #$20
            mx    %00
            lda   CodeP2
            pha
            ldx   #0
            pea   $E1E1                 ; data bank $E1
            plb
            plb
            rtl
FrameBack   sep   #$20                  ; (the programs end here)
            mx    %10
            stal  $00C004               ; auxiliary writes off
            rep   #$20
            mx    %00
            lda   >OldS                 ; (the stack back before any push: S is
            tcs                         ; still at the colour tables)
            phk
            plb
            rts

* Gen: the program of kind A (0 PEA, 1 direct) into the block at vw0 (after
* its first byte).
Gen         sta   GenM
            ldy   #1
            stz   GenL                  ; lines 0-15: in the blank
:pre        jsr   Body
            inc   GenL
            lda   GenL
            cmp   #16
            bcc   :pre
            ldx   #0                    ; the wait for line 0
:w          lda   WaitCode,x
            jsr   Emit1
            inx
            cpx   #17
            bcc   :w
:line       lda   GenM                  ; PEA: a check for each pair of lines
            bne   :check                ; (the counter tells pairs apart only),
            lda   GenL                  ; the odd one just written
            lsr
            bcc   :check
            jsr   Body
            bra   :next
:check      lda   #$2EAF                ; LDAL $00C02E
            jsr   Emit2
            lda   #$00C0
            jsr   Emit2
            lda   #$FF29                ; AND #$00FF
            jsr   Emit2
            lda   #$C900                ; CMP #early
            jsr   Emit2
            lda   GenL                  ; (the beam at line L - 15 or below:
            sec                         ; $80 + (L - 14) / 2)
            sbc   #14
            lsr
            clc
            adc   #$80
            jsr   Emit2
            lda   #$F490                ; BCC (back to the LDAL)
            jsr   Emit2
            lda   #$C9                  ; CMP #late
            jsr   Emit1
            lda   GenL                  ; (the beam at line L: $80 + L / 2)
            lsr
            clc
            adc   #$80
            jsr   Emit2
            lda   GenM
            bne   :one
            lda   #$0490                ; PEA: BCC (in time: past INX, INX,
            jsr   Emit2                 ; BRA)
            lda   #$E8E8                ; INX, INX, BRA (past the pair's tables)
            jsr   Emit2
            lda   #$80
            jsr   Emit1
            lda   #104
            bra   :len
:one        lda   #$0390                ; direct: BCC (in time: past INX, BRA)
            jsr   Emit2
            lda   #$80E8                ; INX, BRA (past the table)
            jsr   Emit2
            lda   #96
:len        jsr   Emit1
            jsr   Body
:next       inc   GenL
            lda   GenL
            cmp   #200
            bcs   :end
            jmp   :line
:end        lda   #$5C                  ; JML FrameBack
            jsr   Emit1
            lda   #FrameBack
            jsr   Emit2
            lda   BackBank
            jmp   Emit1

* Body: line GenL's table (below the picture: its last line's colours).
Body        lda   GenL
            cmp   Lines
            bcc   :src
            lda   Lines
            dec
:src        asl
            asl
            asl
            asl
            asl
            clc
            adc   #ltOffset
            sta   GenSrc                ; (its first colour)
            lda   GenL                  ; its screen table, $9E00 + (L & 15) x 32
            and   #$000F
            asl
            asl
            asl
            asl
            asl
            clc
            adc   #$9E00
            sta   GenDst
            lda   GenM
            bne   :direct
            lda   #$A9                  ; LDA #(the table's last byte), TCS
            jsr   Emit1
            lda   GenDst
            clc
            adc   #31
            jsr   Emit2
            lda   #$1B
            jsr   Emit1
            lda   GenSrc                ; PEA c, the last colour first
            clc
            adc   #30
            sta   GenSrc
            ldx   #16
:pea        lda   #$F4
            jsr   Emit1
            jsr   Colour
            jsr   Emit2
            dec   GenSrc
            dec   GenSrc
            dex
            bne   :pea
            rts
:direct     ldx   #16                   ; LDA #c, STA $9Exx
:sta        lda   #$A9
            jsr   Emit1
            jsr   Colour
            jsr   Emit2
            lda   #$8D
            jsr   Emit1
            lda   GenDst
            jsr   Emit2
            inc   GenSrc
            inc   GenSrc
            inc   GenDst
            inc   GenDst
            dex
            bne   :sta
            rts

* Colour: A = the picture's word at GenSrc. Keeps X and Y.
Colour      phy
            ldy   GenSrc
            lda   [vp],y
            ply
            rts

* Emit1, Emit2: A's low byte, A's word into the program at [vw0],Y.
Emit1       sep   #$20
            mx    %10
            sta   [vw0],y
            rep   #$20
            mx    %00
            iny
            rts
Emit2       sta   [vw0],y
            iny
            iny
            rts

* The wait for line 0: the counter from $80 to $E3.
WaitCode    hex   AF2EC000              ; LDAL $00C02E
            hex   29FF00                ; AND #$00FF
            hex   C98000                ; CMP #$80
            hex   90F4                  ; BCC (back)
            hex   C9E400                ; CMP #$E4
            hex   B0EF                  ; BCS (back)

TestFr      dw    0                     ; frames to show (tests), 0: until a key
Late        dw    0
Took        dw    0                     ; (tests: lines skipped in a frame, PEA
SkipPea     dw    0                     ;  in the low byte, direct in the high)
SkipDir     dw    0
Method      dw    0                     ; 0: PEA, 1: direct stores
CodeH       adrl  0
CodeP       adrl  0
CodeH2      adrl  0
CodeP2      adrl  0
BackBank    dw    0
GenM        dw    0
GenL        dw    0
GenSrc      dw    0
GenDst      dw    0
OldS        dw    0
OldShadow   dw    0
OldSpeed    dw    0
Bank1       ds    512
