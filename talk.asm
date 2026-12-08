// Boogie Bandit - the REU edition's mechanic and talk (imported by boogie.asm
// in the REU extras). One overlay, fetched by REU_RUN from REU bank 1 into
// screen B ($c400, free on a bitmap page) like the newspaper, its texts after
// it in the REU, each fetched to OP_BUF when printed:
//   + 0 the mechanic (MECH_STUB, from a paint booth): new paint ($300, as in
//       the standard edition), tune the engine, better tires ($500 each, 3
//       stages each). The stages belong to the car (upg_reset in the stub:
//       a stolen car or bus, an arrest, a new game) and change the driving
//       code's immediates (tc_h1 ... in boogie.asm): engine +1/12 top speed
//       and +1/6 acceleration a stage, tires +1/10 turning and more grip.
//   + 3 the talk (ts_main: WITS AND CHARM picked in the choice cloud at a
//       robbery's start; PEW PEW! is the robbery as always): three rounds, the teller (a bank) or
//       the owner (a card shop) says something, Vinnie picks one of three
//       answers; only one fits, the other two are the answers to other
//       lines (20 lines a place: 6 bank or card shop, 14 for both). Two
//       right: a quiet job (the loot, no wanted star, no guard, a clean
//       car); else the alarm: the loot and one police car more than usual.
// The text uses the bitmap font (screens.asm) and four more glyphs (? , ' :)
// printed through the font pointer of the last glyph (") meanwhile.

.const OV_MECH = 0
.const OV_TALK = 3
.const R_OV2 = 0                    // REU bank 1: the code (part 1, part 2 after it)
.const OT2 = COPSTORE                // part 2 (the talk) runs there
.const R_TXT_BANK = 2               // REU bank 2: the text index (2 bytes a text), the texts
.const OP_BUF = $0200               // MMBUF (the map; free here): the text printed
.const OP_X0 = fontOrder.size()     // glyph codes from here: ? , ' :
.const OP_SWAP = fontOrder.size() - 1
.const OP_NL = $fe                  // in a text: a new line
.const OP_COLS = 38                 // the longest line

// ---------------------------------------------------------------- the texts
.var opTexts = List()
// the talk
.const T_BANK = 0
.eval opTexts.add("THE BANK", "THE CARD SHOP")
.const T_TELLER = 2
.eval opTexts.add("THE TELLER:", "THE OWNER:")
.const T_HELP = 4
.eval opTexts.add("UP, DOWN AND FIRE", "PRESS FIRE")
.const T_FIRE = 5
.const T_VINNIE = 6
.eval opTexts.add("VINNIE:")
.const T_ROUND = 7
.eval opTexts.add("ROUND   OF 3")
.const T_QUIET = 8
.eval opTexts.add("THE CASH SLIDES ACROSS THE COUNTER|WITH A WINK. NOBODY SAW A THING.||A QUIET JOB: NO ALARM, NO POLICE.")
.const T_ALARM = 9
.eval opTexts.add("CLICK! A FOOT FINDS THE SILENT|ALARM. VINNIE GRABS THE CASH ANYWAY.||THE POLICE ARE ON THEIR WAY!")
// the mechanic
.const M_TITLE = 10
.eval opTexts.add("THE MECHANIC")
.const M_ASK = 11
.eval opTexts.add("WHAT'LL IT BE, VINNIE?")
.const M_PAINT = 12
.const OM_DCOL = 2 + 32             // the stage digits' column
.eval opTexts.add("NEW PAINT JOB      $300",
                  "TUNE THE ENGINE    $500   STAGE",
                  "BETTER TIRES       $500   STAGE",
                  "DRIVE ON")
.const M_PAINTED = 16
.eval opTexts.add("A NEW COLOUR. THE POLICE WON'T|KNOW THIS CAR.",
                  "ONE PAINT JOB A VISIT, PAL.|THE PAINT HAS TO DRY.",
                  "TUNED! SHE GOES LIKE A ROCKET NOW.",
                  "NEW TIRES! SHE STICKS TO THE ROAD|LIKE CHEWING GUM.",
                  "THAT'S AS GOOD AS IT GETS.|THE REST IS UP TO THE DRIVER.",
                  "NO CASH, NO WORK, PAL. ROB A BANK|OR SOMETHING.")
.const M_ONCE = 17
.const M_TUNED = 18                 // + 1: the tires
.const M_MAX = 20
.const M_BROKE = 21
// reactions: 8 bad, 8 good
.const T_BAD = 22
.eval opTexts.add("...WHAT? THAT MAKES NO SENSE.",
                  "OKAY, NOW YOU'RE JUST WEIRD.",
                  "I'M SORRY, WHAT?",
                  "THE WORST LINE I'VE HEARD ALL WEEK.",
                  "MY FOOT IS VERY CLOSE TO THE BUTTON.",
                  "DID YOUR MAMA TEACH YOU THAT ONE?",
                  "YAWN.",
                  "WRONG ANSWER, MISTER.")
.const T_GOOD = T_BAD + 8
.eval opTexts.add("HEE HEE! OH, STOP IT.",
                  "WELL, AREN'T YOU A SMOOTH ONE.",
                  "HA! FAIR ENOUGH.",
                  "OH MY. GO ON...",
                  "THAT'S... ACTUALLY KIND OF SWEET.",
                  "YOU'RE TROUBLE. I LIKE TROUBLE.",
                  "NOBODY EVER SAYS THAT TO ME!",
                  "OKAY, OKAY. YOU WIN THIS ONE.")
// the lines and their answers: 6 bank, 14 both, 6 card shop
.const T_CH = 38
.const OT_N = 26
.var otLines = List().add(
    "DO YOU HAVE AN APPOINTMENT, SIR?", "I'M MAKING ONE RIGHT NOW. DINNER,|FRIDAY, EIGHT O'CLOCK?",
    "THE VAULT HAS A TIME LOCK.", "GOOD. I'VE GOT ALL THE TIME IN|THE WORLD FOR YOU.",
    "ARE YOU HERE TO OPEN AN ACCOUNT?", "ONLY IF YOU'LL BE MY PERSONAL|BANKER. FOR LIFE.",
    "HOW MUCH WOULD YOU LIKE TO|WITHDRAW TODAY?", "JUST ENOUGH TO TAKE YOU DANCING.|EVERY NIGHT. FOR A YEAR.",
    "THE BANK MANAGER IS WATCHING US.", "THEN LET'S GIVE HIM SOMETHING TO|WRITE IN HIS DIARY.",
    "I NEED TO SEE SOME IDENTIFICATION.", "VINNIE MARCHETTI. BEST DANCER IN|TOWN. ASK ANYONE.",

    "YOU LOOK LIKE THE MAN ON THE|WANTED POSTER.", "THAT'S MY COUSIN. I'M THE|HANDSOME ONE.",
    "WHY ARE YOU WEARING SUNGLASSES|INDOORS?", "YOUR SMILE IS TOO BRIGHT. I DIDN'T|WANT TO GO BLIND.",
    "WE CLOSE IN FIVE MINUTES.", "THEN I'LL TALK FAST. YOU'RE LOVELY.|THERE, I SAID IT.",
    "YOU SMELL OF BURNT RUBBER.", "IT'S MY COLOGNE. EAU DE GETAWAY.",
    "MY MOTHER WARNED ME ABOUT MEN|LIKE YOU.", "MY MAMA WARNED ME ABOUT YOU TOO.|AND YET HERE I AM.",
    "NICE SUIT. IS IT STOLEN?", "BORROWED. FROM A MAN WHO DIDN'T|DESERVE IT.",
    "WHAT'S IN THE BIG EMPTY BAG?", "ROOM FOR ALL THE COMPLIMENTS I|BROUGHT YOU.",
    "ONE MORE STEP AND I CALL SECURITY.", "BRUNO? WE DANCED ALL NIGHT AT THE|DISCO. TELL HIM HI.",
    "YOU HAVE TEN SECONDS TO EXPLAIN|YOURSELF.", "I ONLY NEED FIVE. I'M THAT|CHARMING.",
    "IS THAT GETAWAY CAR OUTSIDE YOURS?", "IT'S A TAXI FOR TWO. WANT A RIDE|LATER?",
    "YOU'RE SWEATING. ARE YOU NERVOUS?", "ALWAYS, NEAR SUCH BEAUTY.",
    "WE DON'T SERVE YOUR KIND HERE.", "GOOD NEWS: THERE IS ONLY ONE OF|MY KIND.",
    "WHY IS YOUR ENGINE STILL RUNNING?", "SO IS MY HEART, EVER SINCE I|WALKED IN.",
    "SIR, YOU CAN'T DANCE IN HERE.", "WATCH ME. THEY DON'T CALL ME|BOOGIE FOR NOTHING.",

    "LOOKING FOR ANY CARD IN|PARTICULAR?", "THE QUEEN OF HEARTS. OH WAIT, I|FOUND HER. HI.",
    "THOSE CARDS ARE NOT FOR TOUCHING.", "THEN I'LL JUST LOOK. AT YOU,|MOSTLY.",
    "ARE YOU A GAMBLING MAN?", "I BET ON YOU THE MOMENT I|WALKED IN.",
    "THIS SHOP DOESN'T TAKE CREDIT.", "NEITHER DO I. YOU DESERVE ALL|THE CREDIT.",
    "HIDING AN ACE UP YOUR SLEEVE?", "NO ACE. JUST MY HEART ON MY|SLEEVE. FOR YOU.",
    "DO YOU EVEN KNOW HOW TO PLAY|POKER?", "SURE. RIGHT NOW I'M ALL IN.")
.errorif otLines.size() != OT_N * 2, "26 lines and their answers"
.for (var i = 0; i < OT_N; i++) .eval opTexts.add(otLines.get(i * 2))
.const T_RE = T_CH + OT_N
.for (var i = 0; i < OT_N; i++) .eval opTexts.add(otLines.get(i * 2 + 1))
.errorif opTexts.size() != T_RE + OT_N, "the text numbers are wrong: " + opTexts.size()
.errorif opTexts.size() > 128, "at most 128 texts"

// glyph codes: the font's, then ? , ' : (OP_X0 on), OP_NL a new line, $ff the end
.var opExtra = "?,':"
.function opEnc(s) {
    .var out = List()
    .var col = 0
    .for (var i = 0; i < s.size(); i++) {
        .var c = s.charAt(i)
        .if (c == "|") {
            .eval out.add(OP_NL)
            .eval col = 0
        } else {
            .var g = -1
            .for (var k = 0; k < opExtra.size(); k++) .if (opExtra.charAt(k) == c) .eval g = OP_X0 + k
            .if (g < 0) .eval g = glyphOf(c)
            .eval out.add(g)
            .eval col = col + 1
            .errorif col > OP_COLS, "a text line is too long: " + s
        }
    }
    .eval out.add($ff)
    .return out
}
.var opData = List()
.var opAt = List()
.var opMax = 0
.for (var t = 0; t < opTexts.size(); t++) {
    .var e = opEnc(opTexts.get(t))
    .eval opAt.add(opData.size())
    .if (e.size() > opMax) .eval opMax = e.size()
    .for (var i = 0; i < e.size(); i++) .eval opData.add(e.get(i))
}
.errorif opMax > 128, "a text is too long for OP_BUF"
.const OP_LEN = opMax

// the four glyphs: 8 rows of 4 pixels
.var opGly = List()
.function opG(r0, r1, r2, r3, r4, r5, r6, r7) {
    .var rows = List().add(r0, r1, r2, r3, r4, r5, r6, r7)
    .for (var r = 0; r < 8; r++) {
        .var v = 0
        .for (var x = 0; x < 4; x++) .eval v = v * 2 + (rows.get(r).charAt(x) == "#" ? 1 : 0)
        .eval opGly.add(v)
    }
    .return 0
}
.eval opG(".##.", "#..#", "...#", "..#.", ".#..", "....", ".#..", "....")   // ?
.eval opG("....", "....", "....", "....", "....", "....", ".#..", "#...")   // ,
.eval opG(".#..", ".#..", "#...", "....", "....", "....", "....", "....")   // '
.eval opG("....", "....", ".#..", "....", "....", ".#..", "....", "....")   // :

// ---------------------------------------------------------------- the code
ov2_src:
.pseudopc NEWS_OV {
ov2:
    jmp om_main                     // + 0 (OV_MECH)
    jmp ot_main                     // + 3 (OV_TALK)

// a black bitmap page (as the city map)
op_page:
    lda #0
    sta in_game
    sta $d015
    jsr sound_off
    lda #$0b
    sta $d011
    jsr page_blank
    jmp bm_show

// back to the streets (COPSTORE and the font as they were)
op_exit:
    lda op_swap
    beq !+
    lda #$91
    ldy #6
    jsr op_xfer
!:
    lda #<(fnt_data + OP_SWAP * 8)
    sta fnt_lo + OP_SWAP
    lda #>(fnt_data + OP_SWAP * 8)
    sta fnt_hi + OP_SWAP
    lda #0
    sta key_map
    jmp sm_exit

// jsr op_in, then text, column, row, colour (1-3): print it, carry on after
op_in:
    pla
    sta zsrc
    pla
    sta zsrc + 1
    ldy #4
    lda (zsrc),y
    sta bm_col
    dey
    lda (zsrc),y
    sta op_r
    dey
    lda (zsrc),y
    sta op_c0
    dey
    lda (zsrc),y
    sta op_t
    lda zsrc
    clc
    adc #4
    tax
    lda zsrc + 1
    adc #0
    pha
    txa
    pha
    lda op_t
    ldx op_c0
    ldy op_r
// text a from column x, row y in colour bm_col
op_say:
    stx op_c0
    stx op_c
    sty op_r
    asl                             // its address (the index: 2 bytes a text)
    tax
    ldy #0
    lda #<op_ptr
    sta op_dst
    lda #>op_ptr
    sta op_dst + 1
    lda #2
    jsr op_dma
    lda #<OP_BUF                    // the text
    sta op_dst
    lda #>OP_BUF
    sta op_dst + 1
    ldx op_ptr
    ldy op_ptr + 1
    lda #OP_LEN
    jsr op_dma
    ldx #0
op_loop:
    stx op_i
    lda OP_BUF,x
    cmp #$ff
    beq op_rts
    cmp #OP_NL
    bne !+
    lda op_c0
    sta op_c
    inc op_r
    bne op_next                     // (always)
!:  cmp #OP_X0
    bcc op_gl
    sbc #OP_X0                      // ? , ': through the last glyph's pointer
    asl
    asl
    asl
    adc #<op_gly
    sta fnt_lo + OP_SWAP
    lda #>op_gly
    sta fnt_hi + OP_SWAP
    lda #OP_SWAP
op_gl:
    ldx op_c
    ldy op_r
    jsr bm_glyph
    inc op_c
op_next:
    ldx op_i
    inx
    bne op_loop
op_rts:
    rts

// REU bank 2 address y/x (the texts), a bytes -> op_dst
op_dma:
    php
    sei
    stx $df04
    sty $df05
    sta $df07
    lda #0
    sta $df08
    lda #R_TXT_BANK
    sta $df06
    lda op_dst
    sta $df02
    lda op_dst + 1
    sta $df03
    lda #$91
    sta $df01
    plp
    rts

// digit a at column x, row y (colour bm_col)
op_dig:
    clc
    adc #G_DIGIT
    jmp bm_glyph

// the screen colours of row y: a (high nibble: colour 1, low: colour 2)
op_rowc:
    tax
    lda srow_lo,y
    sta zp1
    lda srow_hi,y
    ora #>SCR_A
    sta zp1 + 1
    txa
    ldy #39
!:  sta (zp1),y
    dey
    bpl !-
    rts

// clear x text rows from row a
op_clr:
    sta op_y
    stx op_n
!:  lda op_y
    jsr mm_clear_row
    inc op_y
    dec op_n
    bne !-
    rts

// "PRESS FIRE" and wait for it
op_fire:
    jsr op_in
    .byte T_FIRE, 15, 23, 2
!:  jsr wait_frame
    jsr read_input
    lda joy_new
    and #$10
    beq !-
    rts

// pick one of a options (rows op_row0 + 3 i, two rows each; the chosen one
// white, the others grey; from op_sel, 0 when the overlay comes) with up,
// down and fire; x = the choice
op_menu:
    sta op_cnt
mn_draw:
    lda op_row0
    sta op_y
    ldx #0
mn_row:
    stx op_n
    lda #$c8
    cpx op_sel
    bne !+
    lda #$18
!:  sta op_t
    ldy op_y
    jsr op_rowc
    ldy op_y
    iny
    lda op_t
    jsr op_rowc
    lda op_y
    clc
    adc #3
    sta op_y
    ldx op_n
    inx
    cpx op_cnt
    bne mn_row
mn_wait:
    jsr wait_frame
    jsr read_input
    lda joy_new
    lsr
    bcc mn_down
    lda op_sel                      // up
    beq mn_wait
    dec op_sel
    jmp mn_draw
mn_down:
    lsr
    bcc mn_fire
    ldx op_sel
    inx
    cpx op_cnt
    bcs mn_wait
    stx op_sel
    bcc mn_draw                     // (always)
mn_fire:
    and #$04                        // (fire, shifted twice)
    beq mn_wait
    ldx op_sel
    rts

// ---------------------------------------------------------------- the mechanic
om_main:
    lda #1                          // (no new_paint after it)
    sta ts_res
    lda #0
    sta om_painted
    jsr op_page
    jsr op_in
    .byte M_TITLE, 1, 1, 2
    jsr op_in
    .byte M_ASK, 1, 3, 3
    jsr op_in
    .byte M_PAINT, 2, 7, 1
    jsr op_in
    .byte M_PAINT + 1, 2, 10, 1
    jsr op_in
    .byte M_PAINT + 2, 2, 13, 1
    jsr op_in
    .byte M_PAINT + 3, 2, 16, 1
    jsr op_in
    .byte T_HELP, 1, 23, 2
    lda #7
    sta op_row0
om_loop:
    lda #1                          // the stages
    sta bm_col
    lda upg_eng
    ldx #OM_DCOL
    ldy #10
    jsr op_dig
    lda upg_tire
    ldx #OM_DCOL
    ldy #13
    jsr op_dig
    lda #4
    jsr op_menu
    cpx #3
    bne !+
    jmp op_exit                     // drive on
!:  stx op_t
    lda #19                         // the answer's rows
    ldx #2
    jsr op_clr
    lda #3
    sta bm_col
    ldx op_t
    bne om_up
    lda om_painted                  // a paint job: once a visit
    bne om_once
    inc om_painted
    jsr new_paint
    lda #M_PAINTED
    bne om_say                      // (always)
om_once:
    lda #M_ONCE
    bne om_say
om_up:
    dex                             // 0 the engine, 1 the tires
    stx op_n
    lda upg_eng,x
    cmp #3
    lda #M_MAX
    bcs om_say
    jsr om_pay
    lda #M_BROKE
    bcs om_say
    ldx op_n
    inc upg_eng,x
    jsr om_apply
    lda #SFX_CHING
    jsr sfx_play
    lda op_n
    clc
    adc #M_TUNED
om_say:
    ldx #1
    ldy #19
    jsr op_say
    jmp om_loop

// $500: from the loot in the car, else from the score; carry set: too little
om_pay:
    lda carry_h
    bne om_loot
    lda carry_l
    cmp #$05
    bcc om_score
om_loot:
    sed
    sec
    lda carry_l
    sbc #$05
    sta carry_l
    lda carry_h
    sbc #0
    sta carry_h
    cld
    clc
    rts
om_score:
    lda score + 2
    bne !+
    lda score + 1
    cmp #$05
    bcc om_no
!:  sed
    sec
    lda score + 1
    sbc #$05
    sta score + 1
    lda score + 2
    sbc #0
    sta score + 2
    cld
    lda #1
    sta score_dirty
    clc
    rts
om_no:
    sec
    rts

// the driving code for the stages
om_apply:
    ldx upg_eng
    lda oa_lo,x
    sta max_lo
    lda oa_acc,x
    sta acc_imm + 1
    ldx upg_tire
    lda oa_th,x
    sta tc_h1 + 1
    lda oa_tl,x
    sta tc_l1 + 1
    lda oa_grip,x
    sta grip_imm + 1
    rts
oa_lo:      .byte $00, $40, $80, $c0    // top speed 3, 3.25, 3.5, 3.75
oa_acc:     .byte ACCEL, ACCEL + 1, ACCEL + 2, ACCEL + 3
oa_th:      .byte 2, 2, 3, 3            // turning at most 2.5, 2.75, 3, 3.25
oa_tl:      .byte $80, $c0, $00, $40
oa_grip:    .byte 3, 4, 4, 5            // grip at speed
.errorif (MAXSPD & $ff) != 0 || (MAXSPD >> 8) != 3, "oa_lo expects MAXSPD = $0300"
.errorif ACCEL != 6, "upg_reset and oa_acc expect ACCEL 6"

// ---------------------------------------------------------------- the talk
// (its code is part 2, at OT2 over COPSTORE: that goes to R_SWAP meanwhile,
// op_exit fetches it back before the city returns)
ot_main:
    lda #$90
    ldy #6
    jsr op_xfer                     // COPSTORE away
    lda #$91
    ldy #13
    jsr op_xfer                     // part 2 in
    inc op_swap
    jmp ot_main2

// REU command a with the registers od_tab[y - 6 .. y]
op_xfer:
    php
    sei
    pha
    ldx #6
!:  lda od_tab,y
    sta $df02,x
    dey
    dex
    bpl !-
    pla
    sta $df01
    plp
    rts
od_tab:     .word COPSTORE, R_SWAP      // y = 6
            .byte 0
            .word $300
            .word OT2, ov3_src - ov2_src    // y = 13
            .byte 1
            .word ov3_end - ov3

op_gly:     .fill opGly.size(), opGly.get(i)
.errorif (op_gly >> 8) != ((op_gly + opGly.size() - 1) >> 8), "op_gly must not cross a page"
op_dst:     .word 0
op_ptr:     .word 0
op_c0:      .byte 0
op_c:       .byte 0
op_r:       .byte 0
op_i:       .byte 0
op_t:       .byte 0
op_n:       .byte 0
op_y:       .byte 0
op_sel:     .byte 0
op_cnt:     .byte 0
op_row0:    .byte 0
om_painted: .byte 0
op_swap:    .byte 0
ov2_end:
}
.errorif ov2_end > NEWS_OV + R_OVLEN, "the mechanic/talk overlay is too long: $" + toHexString(ov2_end)
// part 2: the talk
ov3_src:
.pseudopc OT2 {
ov3:
ot_main2:
    jsr op_page
    ldx #0                          // a bank or a card shop
    lda target
    cmp #16
    bcc !+
    inx
!:  stx ot_ven
    txa                             // its lines: 0-19 or 6-25
    asl
    sta op_t
    asl
    adc op_t
    sta ot_off
    lda #2
    sta bm_col
    lda #T_BANK
    jsr ot_place
    lda #10
    sta op_row0
    inc ts_res                      // (the robbery is done here)
    lda #0
    sta ot_good
    sta ot_round
ot_loop:
    lda #3
    ldx #21
    jsr op_clr
    jsr op_in
    .byte T_ROUND, 27, 1, 2
    lda ot_round
    clc
    adc #1
    ldx #27 + 6
    ldy #1
    jsr op_dig
    lda #T_TELLER
    ldy #3
    jsr ot_place2
ot_pick:                            // a line not heard in this talk yet
    jsr ot_r20
    ldx ot_round
!:  dex
    bmi !+
    cmp ot_used,x
    beq ot_pick
    bne !-
!:  ldx ot_round
    sta ot_used,x
    sta ot_ch
    ldx #3
    stx bm_col
    clc
    adc ot_off
    adc #T_CH
    ldx #1
    ldy #5
    jsr op_say
    jsr op_in
    .byte T_VINNIE, 1, 8, 2
    lda #$ff                        // the answers: the right one at random,
    sta ot_ans                      // two others
    sta ot_ans + 1
    sta ot_ans + 2
!:  jsr rng_next
    and #3
    cmp #3
    bcs !-
    sta ot_pos
    tax
    lda ot_ch
    sta ot_ans,x
    ldx #2
ot_fill:
    lda ot_ans,x
    bpl ot_next
!:  stx op_n
    jsr ot_r20
    ldx op_n
    cmp ot_ans
    beq !-
    cmp ot_ans + 1
    beq !-
    cmp ot_ans + 2
    beq !-
    sta ot_ans,x
ot_next:
    dex
    bpl ot_fill
    lda #1
    sta bm_col
    lda #10
    sta op_y
    ldx #0
ot_print:
    stx op_n
    lda ot_ans,x
    clc
    adc ot_off
    adc #T_RE
    ldx #2
    ldy op_y
    jsr op_say
    lda op_y
    clc
    adc #3
    sta op_y
    ldx op_n
    inx
    cpx #3
    bne ot_print
    jsr op_in
    .byte T_HELP, 1, 23, 2
    lda #0
    sta op_sel
    lda #3
    jsr op_menu
    stx op_n
    lda #3
    ldx #21
    jsr op_clr
    lda #3
    sta bm_col
    jsr rng_next                    // what the teller thinks of it
    and #7
    ldx op_n
    cpx ot_pos
    bne !+
    inc ot_good
    ora #T_GOOD - T_BAD
!:  clc
    adc #T_BAD
    ldx #1
    ldy #5
    jsr op_say
    jsr op_fire
    inc ot_round
    lda ot_round
    cmp #3
    beq !+
    jmp ot_loop
!:  lda #3                          // how it went
    ldx #21
    jsr op_clr
    lda #3
    sta bm_col
    lda ot_good
    cmp #2
    lda #T_QUIET
    bcs !+
    lda #T_ALARM
!:  ldx #1
    ldy #5
    jsr op_say
    jsr op_fire
    lda wanted                      // the robbery's end (end_rob: the loot,
    sta ot_w                        // the next job, the police, the guard)
    lda ot_good
    cmp #2
    bcs ot_quiet
    lda wanted                      // the alarm: one police car more
    cmp #3
    bcs !+
    inc wanted
!:  jsr ot_end
    lda ot_w                        // (the stars as after any robbery)
    cmp #3
    bcs !+
    adc #1
!:  sta wanted
    jmp op_exit
ot_quiet:
    jsr ot_end                      // a quiet job: no new star, no police,
    lda ot_w                        // no guard, nobody saw the car
    sta wanted
    jsr cops_off
    jsr clean_car
    jmp op_exit
ot_end:
    lda #0                          // (no bubble to clear: the screen is the
    sta bub_on                      // bitmap's, this code in screen B)
    jmp end_rob

// text a + the place (bank/card shop) at column 1, row 1 (ot_place) or y
ot_place:
    ldy #1
ot_place2:
    clc
    adc ot_ven
    ldx #1
    jmp op_say

// a random line of the place's 20 (0-19)
ot_r20:
    jsr rng_next
    and #31
    cmp #20
    bcs ot_r20
    rts

ot_ven:     .byte 0
ot_off:     .byte 0
ot_good:    .byte 0
ot_round:   .byte 0
ot_used:    .byte 0, 0, 0
ot_ch:      .byte 0
ot_ans:     .byte 0, 0, 0
ot_pos:     .byte 0
ot_w:       .byte 0
ov3_end:
}
.errorif ov3_end > OT2 + $300, "the talk (part 2) is too long: $" + toHexString(ov3_end)
.print "Mechanic/talk overlay: $" + toHexString(NEWS_OV) + "-$" + toHexString(ov2_end - 1) + ", the talk $" + toHexString(OT2) + "-$" + toHexString(ov3_end - 1) + ", texts " + opData.size() + " bytes"
ov2_file_end:
// REU bank 2: the index (the texts' addresses there), the texts
ov2_txt_src:
.var opIdx = List()
.for (var t = 0; t < opAt.size(); t++) .eval opIdx.add(<(opAt.size() * 2 + opAt.get(t)), >(opAt.size() * 2 + opAt.get(t)))
.fill opIdx.size(), opIdx.get(i)
.fill opData.size(), opData.get(i)
ov2_txt_end:
