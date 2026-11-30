.export start

GTIA = $D000

Cursor_X = $40
Cursor_Y = $41

p0_x_pos = $D000
p0_size = $D008
p0_color = $D012
p1_x_pos = $D001
p1_size = $D009
p1_color = $D013
ball_x_pos = $D004
ball_size = $D00C
GRACTRL = $D01D

M1PL = $D008
HITCLR = $D01E


COLPF2 = $D018

COLOR1 = $02C5
COLOR2 = $02C6 


ANTIC_DMACTL = $D400
ANTIC_PMBASE = $D407
ANTIC_NMIEN = $D40E
ANTIC_WSYNC = $D40A

ANTIC_DLISTL = $D402


VDSLST = $0200
SDLSTL = $0230
SDMCTL = $022F

PortA = $D300
Trig = $D010


title_bitmap:
    .incbin "titlescreen.bin"

.segment "CODE"
start:
    sei
    lda #$00
    sta COLOR2 
    lda #70
    sta COLOR1
    sta playerTwo_y
    sta playerOne_y
    lda #50
    sta playerOne_x
    lda #190
    sta playerTwo_x

    lda #120
    sta ball_x
    lda #130
    sta ball_y

    lda #1
    sta ball_vel_x
    sta ball_vel_y

    ldx #0
    lda #0
clear_top_text:
    sta $7F00,x
    inx
    cpx #80
    bne clear_top_text

    lda #<title_bitmap
    sta $20
    lda #>title_bitmap
    sta $21
    lda #$00
    sta $22
    lda #$80
    sta $23

    ldx #13
    ldy #0
copy_title_pages:
    lda ($20),y
    sta ($22),y
    iny
    bne copy_title_pages
    inc $21
    inc $23
    dex
    bne copy_title_pages

copy_title:
    lda ($20),y
    sta ($22),y
    iny
    cpy #192
    bne copy_title

    lda #$00
    sta GTIA + $1A
    lda #$0E
    sta GTIA + $16
    lda #$36
    sta GTIA + $17
    lda #$00
    sta GTIA + $18

    lda #<DisplayList
    sta SDLSTL
    sta ANTIC_DLISTL
    lda #>DisplayList
    sta SDLSTL+1
    sta ANTIC_DLISTL+1

    lda #$22
    sta SDMCTL
    sta ANTIC_DMACTL

wait_title:
    lda Trig
    bne wait_title

    lda #$00
    sta $22
    lda #$80
    sta $23
    ldx #14
    ldy #0
    lda #0
clear_screen_bitmap:
    sta ($22),y
    iny
    bne clear_screen_bitmap
    inc $23
    dex
    bne clear_screen_bitmap

    lda #$0F
    sta GTIA + $17
    lda #$02
    sta GTIA + $18

    ldx #0
    ldy #0
    lda #0


clear:
    sta $B300,x
    sta $B400,x
    sta $B500,x
    sta $B600,x
    sta $B700,x
    inx 
    bne clear



    lda #<DisplayList
    sta SDLSTL
    lda #>DisplayList
    sta SDLSTL+1

    lda #$B0
    sta ANTIC_PMBASE

    lda #%00000011
    sta GRACTRL

    lda #62
    sta SDMCTL
    sta ANTIC_DMACTL


    lda #<dli
    sta VDSLST
    lda #>dli
    sta VDSLST+1

    lda #0
    sta phase

    lda #%11000000
    sta ANTIC_NMIEN
    cli

    ldx #0
    lda #0
clear_text:
    sta $7F00,x
    inx
    cpx #80
    bne clear_text

copy:
    lda padle,y 
    sta $B400+70,y
    sta $B500+70,y

    lda ball,y 
    sta $B300,y

    iny 
    cpy #16
    bne copy

main:
    lda $14
wait_frame:
    cmp $14
    beq wait_frame

    lda #0
    sta Cursor_X
    sta Cursor_Y
    lda #<playerOneText
    sta $20
    lda #>playerOneText
    sta $21
    jsr PrintStr

    lda #10
    sta Cursor_X
    lda #0
    sta Cursor_Y
    lda #<p1score
    sta $20
    lda #>p1score
    sta $21
    jsr PrintStr


    lda #25
    sta Cursor_X
    lda #0
    sta Cursor_Y
    lda #<playerTwoText
    sta $20
    lda #>playerTwoText
    sta $21
    jsr PrintStr

    lda #35
    sta Cursor_X
    lda #0
    sta Cursor_Y
    lda #<p2score
    sta $20
    lda #>p2score
    sta $21
    jsr PrintStr


    lda #70
    cmp ball_y 
    bcs flipBallY

    lda ball_y
    cmp #240
    bcs flipBallY

    jmp noFlip
flipBallY:

    lda ball_vel_y
    eor #$FF
    clc
    adc #$01
    sta ball_vel_y

noFlip:

    lda M1PL
    CLC
    adc #0
    beq afterCollision
    jmp hitPlayer


afterCollision:

    sta HITCLR

    lda #30
    cmp ball_x
    bcc p2NotScored

    lda p2score
    clc
    adc #1
    sta p2score

    lda #120
    sta ball_x

    lda #130
    sta ball_y

p2NotScored:

    lda #210
    cmp ball_x
    bcs p1NotScored

    lda p1score
    clc
    adc #1
    sta p1score

    lda #120
    sta ball_x

    lda #130
    sta ball_y

p1NotScored:

    lda #0
    sta dli_count

    lda playerOne_x
    sta p0_x_pos

    lda playerTwo_x
    sta p1_x_pos

    lda ball_x
    clc
    adc ball_vel_x
    sta ball_x
    sta ball_x_pos

    lda ball_y
    clc
    adc ball_vel_y
    sta ball_y






handle_inputOne:
    pha
    clc

    lda PortA+$0
    and #%00001111
    cmp #%00001110
    beq upOne
    cmp #%00001101
    beq downOne

handle_inputTwo:

    lda PortA+$0
    and #%11110000
    cmp #%11100000
    beq upTwo
    cmp #%11010000
    beq downTwo   
    jmp changePlayerY


upOne:
    lda playerOne_y
    cmp #70
    bcc changePlayerY
    sec
    sbc #3
    sta playerOne_y
    jmp handle_inputTwo

downOne:
    lda playerOne_y
    cmp #230
    bcs changePlayerY
    clc
    adc #3
    sta playerOne_y
    jmp handle_inputTwo

upTwo:
    lda playerTwo_y
    cmp #70
    bcc changePlayerY
    sec
    sbc #3
    sta playerTwo_y
    jmp changePlayerY

downTwo:
    lda playerTwo_y
    cmp #230
    bcs changePlayerY
    clc
    adc #3
    sta playerTwo_y
    jmp changePlayerY


changePlayerY:
    txa ; x
    pha
    tya ; y
    pha
        ldx #0
        lda #0
        playerclear:
            sta $B300,x
            sta $B400,x
            sta $B500,x
            sta $B600,x
            inx 
            bne playerclear
        ldx #0
        ldy playerOne_y
        playerOnecopy:
            lda padle,x
            sta $B400,y
            inx
            iny
            cpx #20
            bne playerOnecopy
        ldy playerTwo_y
        ldx #0
        playerTwocopy:
            lda padle,x
            sta $B500,y
            inx
            iny
            cpx #20
            bne playerTwocopy
            ldx #0
        ldy ball_y
        ldx #0
        ballCopy:
            lda ball,x
            sta $B300,y
            inx
            iny
            cpx #2
            bne ballCopy
            ldx #0
    pla
    tay 
    pla
    tax
pla ; acc
jmp main


hitPlayer:
    pha
        lda ball_vel_x
        eor #$FF
        clc
        adc #$01
        sta ball_vel_x
    pla
    jmp afterCollision

dli:
    pha
        txa
        pha
            ldx phase
            lda p0_color

            lda colors
            sta p0_color
            sta p1_color


            lda sizes,x
            sta p0_size
            sta p1_size
            sta ball_size

            sta ANTIC_WSYNC

            inx
            cpx #4
            bne next_phase
            ldx #0

next_phase:
            stx phase
        pla
        tax
    pla
    rti





PrintChar:
    sta $24
    txa
    pha 
        lda #0
        sta $23

        lda Cursor_Y
        asl
        rol $23
        asl
        rol $23
        asl
        rol $23
        sta $22

        lda $23
        sta $25

        lda $22
        asl
        rol $23
        asl
        rol $23

        clc
        adc Cursor_X
        adc $22
        sta $22

        lda $23
        adc $25

        ora #$7F
        sta $23
        lda $24
        cmp #96
        bcs PrintCharOK
        sec
        sbc #$20
PrintCharOK:
        ldx #0
        sta ($22,x)

        inc Cursor_X
        lda Cursor_X

        cmp #40
        bne PrintChar_NotNextLine
        jsr NewLine

PrintChar_NotNextLine:
    pla 
    tax
    rts

NewLine:
    lda #0
    sta Cursor_X
    inc Cursor_Y
    rts

PrintStr:
    ldy #0
PrintStr_again:
    lda ($20),y

    cmp #255
    beq PrintStr_Done

    jsr PrintChar
    iny
    jmp PrintStr_again
PrintStr_Done:
    rts






colors:
    .byte 255, 56, 168, 70

sizes:
    .byte 0, 0, 0, 0

phase:
    .byte 0

playerOne_x:
    .byte 0

playerOne_y:
    .byte 0

playerTwo_x:
    .byte 0

playerTwo_y:
    .byte 0 

dli_count:
    .byte 0


ball_x:
    .byte 0
ball_y:
    .byte 0

ball_vel_x:
    .byte 0
ball_vel_y:
    .byte 0

TitleDisplayList:
    .byte $70, $70, $70
    .byte $4D
    .word title_bitmap
    .res 87, $0D
    .byte $41
    .word TitleDisplayList

DisplayList:
    .byte $70,$70,$F0

    .byte $42
    .word $7F00
    .byte $82

    .byte $4D
    .word $8000
    .res 87, $8D

    .byte $41
    .word DisplayList

padle:
    .byte 3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
    .byte 3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
ball:
    .byte 1,1

p1score:
    .byte "0",255

p2score:
    .byte "0",255

playerOneText:
    .byte "Player 1 ", 255

playerTwoText:
    .byte "Player 2 ", 255