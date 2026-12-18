*-------------------------------------------------------------
* DeskSave.s - the desktop background INIT in the standard 640 colours
* (part of the SaveMore segment). Save.s makes the picture's 640 x 200
* places (its Apple II save engine, kind 12: each even column black,
* red, green or white, each odd one black, blue, yellow or white, as the
* standard 640 mode colour table shows them) and hands each finished row
* to DeskRow, which keeps it as 640 mode pixels in the desktop message
* (4 + 2 bytes of $DD, $0001, then 200 lines of 160 bytes, as DeskMsg
* makes it). DeskEnd gives the message to SaveDesk (fp); DeskFree lets it
* go.
*-------------------------------------------------------------

* DeskRow: A = the row, X = its 640 places (bytes: colours 16-25, as
* Save.s numbers them) in the caller's bank. Row 0 makes the message.
DeskRow     ent
            phb                         ; (the caller's bank, at 1,s)
            phk
            plb
            sta   DrY
            stx   DrDots
            lda   1,s
            and   #$00FF
            sta   DrDots+2
            pei   n1+2                  ; (kept for the caller)
            pei   n1
            pei   n0+2
            pei   n0
            lda   DrY
            bne   :have
            jsr   DeskBegin
:have       lda   DBufH
            ora   DBufH+2
            beq   :out                  ; (no room: DeskEnd says so)
            lda   DrDots
            sta   n0
            lda   DrDots+2
            sta   n0+2
            lda   DrY                   ; the line: 8 + 160 y on
            asl
            asl
            clc
            adc   DrY
            asl
            asl
            asl
            asl
            asl
            clc
            adc   #8
            clc
            adc   DBase
            sta   n1
            lda   DBase+2
            adc   #0
            sta   n1+2
            ldy   #0                    ; Y: the place
            stz   DrK                   ; the byte
:byte       stz   DrB                   ; four places, the first in bits 7-6
            ldx   #4
:pix        lda   [n0],y
            and   #$00FF
            phx
            tax
            lda   DkVal-16,x            ; (its number in its column's four)
            plx
            and   #$0003
            asl   DrB
            asl   DrB
            ora   DrB
            sta   DrB
            iny
            dex
            bne   :pix
            phy
            ldy   DrK
            sep   #$20
            mx    %10
            lda   DrB
            sta   [n1],y
            rep   #$20
            mx    %00
            ply
            inc   DrK
            cpy   #640
            bcc   :byte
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

* DeskBegin: the message's room (DBufH 0 and DErr the error if there is
* none), its first 8 bytes made.
DeskBegin   stz   DErr
            pha                         ; result: handle
            pha
            PushLong 32008
            lda   uid
            pha
            pea   $C018                 ; (locked, fixed, in one bank)
            PushLong 0
            Tool  _NewHandle
            tax
            pla
            sta   DBufH
            pla
            sta   DBufH+2
            bcc   :got
            stx   DErr
            stz   DBufH
            stz   DBufH+2
            rts
:got        lda   DBufH
            sta   n1
            lda   DBufH+2
            sta   n1+2
            lda   [n1]
            sta   DBase
            tax
            ldy   #2
            lda   [n1],y
            sta   DBase+2
            sta   n1+2
            stx   n1
            lda   #$DDDD                ; (as SuperConvert leaves them)
            sta   [n1]
            ldy   #2
            sta   [n1],y
            ldy   #4
            sta   [n1],y
            ldy   #6                    ; a picture follows
            lda   #1
            sta   [n1],y
            rts

* DeskEnd: fp = the message (the 2-byte buffer Save.s made is let go).
* Out: carry clear, or carry set and A = error.
DeskEnd     ent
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
:noOut      lda   DBufH
            ora   DBufH+2
            bne   :have
            lda   DErr
            bne   :err
            lda   #errCorrupt
:err        sec
            plb
            rtl
:have       lda   DBase
            sta   fp
            lda   DBase+2
            sta   fp+2
            clc
            plb
            rtl

* DeskFree: the message let go.
DeskFree    ent
            phb
            phk
            plb
            lda   DBufH
            ora   DBufH+2
            beq   :none
            PushLongAt DBufH
            Tool  _DisposeHandle
            stz   DBufH
            stz   DBufH+2
:none       plb
            rtl

* By colour (16-25): its number in its column's four (even columns: black,
* red, green, white; odd ones: black, blue, yellow, white).
DkVal       db    3,1,0,0,2,0,0,0,1,2
DBufH       adrl  0
DBase       adrl  0
DErr        dw    0
DrY         dw    0
DrDots      adrl  0
DrK         dw    0
DrB         dw    0
