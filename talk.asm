// Boogie Bandit - the REU edition's mechanic and talk (imported by boogie.asm
// in the REU extras).
//
// The mechanic (MECH_STUB, from a paint booth): a page of its own (the
// bitmap font, screens.asm), fetched by REU_RUN from REU bank 1 into screen B
// ($c400, free on a bitmap page) like the newspaper: new paint ($300, as in
// the standard edition), tune the engine, better tires ($500 each, 3 stages
// each). The stages belong to the car (upg_reset: a stolen car or bus, an
// arrest, a new game) and change the driving code's immediates (tc_h1 ... in
// boogie.asm): engine +1/12 top speed and +1/6 acceleration a stage, tires
// +1/10 turning and more grip.
//
// The talk (WITS AND CHARM picked in the choice cloud at a robbery's start;
// PEW PEW! is the robbery as always): a box over the city (the game stands
// still meanwhile) in a sharp 8 x 8 font, one letter a character (hires
// characters: colour RAM below 8), borrowed like the thoughts' (character
// codes not on the screen; the charset saved in the REU meanwhile). Its code
// runs over COPSTORE like the thoughts (tp_main swaps it in). Three rounds:
// the teller (a bank) or the owner (a card shop) says something, Vinnie
// picks one of three answers; only one fits, the other two are the answers
// to other lines (20 lines a place: 6 bank or card shop, 14 for both). Two
// right: a quiet job (the loot, no wanted star, no guard, a clean car); else
// the alarm: the loot and one police car more than usual.
//
// The texts are in REU bank 2: the talk's index (2 bytes a text) at 0, the
// mechanic's after it, then the texts; each is fetched to MMBUF when printed.

.const OV_MECH = 0
.const R_OV2 = 0                    // REU bank 1: the mechanic, the talk, its font
.const R_TXT_BANK = 2               // REU bank 2: the texts
.const OP_BUF = $0200               // MMBUF (the map's; free here): the text printed
.const OP_X0 = fontOrder.size()     // the mechanic's glyph codes from here: ? , ' :
.const OP_SWAP = fontOrder.size() - 1
.const TK_RUN = SPRLO + (SP_MAN - 32) * 64    // the talk runs there (sprites 35-52)
.const TK_MAX = (SP_PRESS - SP_MAN) * 64
.const R_MSAVE = $c000                // ... saved in REU bank 1 meanwhile
.label vTK_RUN = TK_RUN
.label vTK_MAX = TK_MAX
.label vR_MSAVE = R_MSAVE
.const OP_NL = $fe                  // in a text: a new line
.const OP_COLS = 38                 // the mechanic's longest line

// ---------------------------------------------------------------- the talk's texts
.var tkTexts = List()
.const K_TELLER = 0                 // + 0 a bank, + 1 a card shop
.eval tkTexts.add("THE TELLER:", "THE OWNER:")
.const K_ROUND = 2                  // + the round
.eval tkTexts.add("ROUND 1 OF 3", "ROUND 2 OF 3", "ROUND 3 OF 3")
.const K_VINNIE = 5
.eval tkTexts.add("VINNIE:")
.const K_HELP = 6
.eval tkTexts.add("UP, DOWN AND FIRE")
.const K_FIRE = 7
.eval tkTexts.add("PRESS FIRE")
.const K_QUIET = 8
.eval tkTexts.add("THE CASH SLIDES ACROSS THE COUNTER WITH A WINK. NOBODY SAW A THING.")
.const K_ALARM = 9
.eval tkTexts.add("CLICK! A FOOT HITS THE ALARM. VINNIE GRABS THE CASH ANYWAY.")
.const K_OUT2 = 10                  // + 0 quiet, + 1 the alarm: the line under it
.eval tkTexts.add("A QUIET JOB: NO ALARM, NO POLICE.", "THE POLICE ARE ON THEIR WAY!")
// reactions: 8 bad, 8 good
.const K_BAD = 12
.eval tkTexts.add("SMOOTH. LIKE SANDPAPER.",
                  "OKAY, NOW YOU'RE JUST WEIRD.",
                  "EXCUSE ME?",
                  "THE WORST LINE I'VE HEARD ALL WEEK.",
                  "MY FOOT IS VERY CLOSE TO THE BUTTON.",
                  "CUTE. NOT.",
                  "YAWN.",
                  "WRONG ANSWER, MISTER.")
.const K_GOOD = K_BAD + 8
.eval tkTexts.add("HEE HEE! OH, STOP IT.",
                  "WELL, AREN'T YOU A SMOOTH ONE.",
                  "HA! FAIR ENOUGH.",
                  "OH MY. GO ON...",
                  "THAT'S... ACTUALLY KIND OF SWEET.",
                  "YOU'RE TROUBLE. I LIKE TROUBLE.",
                  "NOBODY EVER SAYS THAT TO ME!",
                  "OKAY, OKAY. YOU WIN THIS ONE.")
// the lines and their answers: 6 bank, 14 both, 6 card shop
.const K_CH = K_GOOD + 8
.const OT_N = 26
.var otLines = List().add(
    "DO YOU HAVE AN APPOINTMENT, SIR?", "I'M MAKING ONE RIGHT NOW. DINNER, FRIDAY, EIGHT O'CLOCK?",
    "THE VAULT HAS A TIME LOCK.", "GOOD. I'VE GOT ALL THE TIME IN THE WORLD FOR YOU.",
    "ARE YOU HERE TO OPEN AN ACCOUNT?", "ONLY IF YOU'LL BE MY PERSONAL BANKER. FOR LIFE.",
    "HOW MUCH WOULD YOU LIKE TO WITHDRAW TODAY?", "JUST ENOUGH TO TAKE YOU DANCING. EVERY NIGHT. FOR A YEAR.",
    "THE BANK MANAGER IS WATCHING US.", "THEN LET'S GIVE HIM SOMETHING TO WRITE IN HIS DIARY.",
    "I NEED TO SEE SOME IDENTIFICATION.", "VINNIE MARCHETTI. BEST DANCER IN TOWN. ASK ANYONE.",

    "YOU LOOK LIKE THE MAN ON THE WANTED POSTER.", "THAT'S MY COUSIN. I'M THE HANDSOME ONE.",
    "WHY ARE YOU WEARING SUNGLASSES INDOORS?", "YOUR SMILE IS TOO BRIGHT. I DIDN'T WANT TO GO BLIND.",
    "WE CLOSE IN FIVE MINUTES.", "THEN I'LL TALK FAST. YOU'RE LOVELY. THERE, I SAID IT.",
    "YOU SMELL OF BURNT RUBBER.", "IT'S MY COLOGNE. EAU DE GETAWAY.",
    "MY MOTHER WARNED ME ABOUT MEN LIKE YOU.", "MY MAMA WARNED ME ABOUT YOU TOO. AND YET HERE I AM.",
    "NICE SUIT. IS IT STOLEN?", "BORROWED. FROM A MAN WHO DIDN'T DESERVE IT.",
    "WHAT'S IN THE BIG EMPTY BAG?", "ROOM FOR ALL THE COMPLIMENTS I BROUGHT YOU.",
    "ONE MORE STEP AND I CALL SECURITY.", "BRUNO? WE DANCED ALL NIGHT AT THE DISCO. TELL HIM HI.",
    "YOU HAVE TEN SECONDS TO EXPLAIN YOURSELF.", "I ONLY NEED FIVE. I'M THAT CHARMING.",
    "IS THAT GETAWAY CAR OUTSIDE YOURS?", "IT'S A TAXI FOR TWO. WANT A RIDE LATER?",
    "YOU'RE SWEATING. ARE YOU NERVOUS?", "ALWAYS, NEAR SUCH BEAUTY.",
    "WE DON'T SERVE YOUR KIND HERE.", "GOOD NEWS: THERE IS ONLY ONE OF MY KIND.",
    "WHY IS YOUR ENGINE STILL RUNNING?", "SO IS MY HEART, EVER SINCE I WALKED IN.",
    "SIR, YOU CAN'T DANCE IN HERE.", "WATCH ME. THEY DON'T CALL ME BOOGIE FOR NOTHING.",

    "LOOKING FOR ANY CARD IN PARTICULAR?", "THE QUEEN OF HEARTS. OH WAIT, I FOUND HER. HI.",
    "THOSE CARDS ARE NOT FOR TOUCHING.", "THEN I'LL JUST LOOK. AT YOU, MOSTLY.",
    "ARE YOU A GAMBLING MAN?", "I BET ON YOU THE MOMENT I WALKED IN.",
    "THIS SHOP DOESN'T TAKE CREDIT.", "NEITHER DO I. YOU DESERVE ALL THE CREDIT.",
    "HIDING AN ACE UP YOUR SLEEVE?", "NO ACE. JUST MY HEART ON MY SLEEVE. FOR YOU.",
    "DO YOU EVEN KNOW HOW TO PLAY POKER?", "SURE. RIGHT NOW I'M ALL IN.")
.errorif otLines.size() != OT_N * 2, "26 lines and their answers"
.for (var i = 0; i < OT_N; i++) .eval tkTexts.add(otLines.get(i * 2))
.const K_RE = K_CH + OT_N
.for (var i = 0; i < OT_N; i++) .eval tkTexts.add(otLines.get(i * 2 + 1))
// at another bank's or card shop's door (visit, boogie.asm): Vinnie's
// silly question and the answer (8 each, at random)
.const K_LAME = K_RE + OT_N
.eval tkTexts.add("CAN I BORROW YOUR BATHROOM?",
                  "DO YOU SELL GOLDFISH?",
                  "IS THIS THE WAY TO THE DISCO?",
                  "GOT CHANGE FOR A NICKEL?",
                  "DO YOU HAVE THIS SUIT IN PURPLE?",
                  "WHEN DOES THE NEXT BUS COME?",
                  "CAN I USE YOUR PHONE? IT'S MY MAMA.",
                  "ARE YOU HIRING DANCERS?")
.const K_REPLY = K_LAME + 8
.eval tkTexts.add("NO.",
                  "ARE YOU SERIOUS?",
                  "PLEASE LEAVE, SIR.",
                  "TRY ACROSS THE STREET.",
                  "DO I LOOK LIKE A PET SHOP?",
                  "...NEXT!",
                  "I'M CALLING MY MANAGER.",
                  "WE'RE CLOSED. FOR YOU, ANYWAY.")
// (2.18.0) Vinnie fumbling the charm: the two wrong answers of a round, any
// two of these (the right one is the answer to the line)
.const K_FUMB = K_REPLY + 8
.eval tkTexts.add("NICE WEATHER, HUH?",
                  "JUST GIVE ME THE MONEY.",
                  "YOU REMIND ME OF MY MAMA.",
                  "SORRY, I WASN'T LISTENING.",
                  "IS THAT A GOLD TOOTH?",
                  "THE BAG? IT'S FOR GROCERIES.",
                  "HURRY UP, I'M DOUBLE PARKED.",
                  "I'VE MET NICER PEOPLE IN JAIL.",
                  "HUBBA HUBBA! AWOOGA!",
                  "WANNA SEE ME DANCE? NO? OKAY.",
                  "I COUNTED TO TEN. HAND IT OVER.",
                  "SURE, WHATEVER, TOOTS.",
                  "IS THAT YOUR NOSE OR A DOORKNOB?",
                  "ME? A ROBBER? I'M TOO PRETTY.",
                  "YOU LOOK TIRED. ROUGH NIGHT?",
                  "DUH.")
.errorif (K_FUMB & 15) != 0 || K_FUMB + 16 > 128, "the fumbles: ora #K_FUMB, below 128"
.errorif tkTexts.size() != K_FUMB + 16, "the talk's text numbers are wrong: " + tkTexts.size()
// (labels: the visit code in the program uses them before this is imported)
.label vK_VINNIE = K_VINNIE
.label vK_TELLER = K_TELLER
.label vK_LAME = K_LAME
.label vK_REPLY = K_REPLY

// ---------------------------------------------------------------- the talk's font
// 8 x 8 hires letters (one a character; the box's inside is the asphalt,
// $d021, the letters in their colour RAM colour), and the box's edge in
// multicolor (black, white). Glyph numbers: 0-8 the edge (TL T TR, L blank R,
// BL B BR: a row of the box is glyphs s, s + 1 (x 36), s + 2), then the
// pointer and the letters the texts use.
.var tkGly = List()
.function tkMc(r0, r1, r2, r3, r4, r5, r6, r7) {    // . asphalt, b black, y white
    .var rows = List().add(r0, r1, r2, r3, r4, r5, r6, r7)
    .for (var r = 0; r < 8; r++) {
        .var v = 0
        .for (var p = 0; p < 4; p++) {
            .var c = rows.get(r).charAt(p)
            .eval v = v * 4 + (c == "b" ? 2 : c == "y" ? 3 : 0)
        }
        .eval tkGly.add(v)
    }
    .return 0
}
.eval tkMc("bbbb", "byyy", "by..", "by..", "by..", "by..", "by..", "by..")    // 0 top left
.eval tkMc("bbbb", "yyyy", "....", "....", "....", "....", "....", "....")    // 1 top
.eval tkMc("bbbb", "yyyb", "..yb", "..yb", "..yb", "..yb", "..yb", "..yb")    // 2 top right
.eval tkMc("by..", "by..", "by..", "by..", "by..", "by..", "by..", "by..")    // 3 left
.eval tkMc("....", "....", "....", "....", "....", "....", "....", "....")    // 4 blank (a space)
.eval tkMc("..yb", "..yb", "..yb", "..yb", "..yb", "..yb", "..yb", "..yb")    // 5 right
.eval tkMc("by..", "by..", "by..", "by..", "by..", "by..", "byyy", "bbbb")    // 6 bottom left
.eval tkMc("....", "....", "....", "....", "....", "....", "yyyy", "bbbb")    // 7 bottom
.eval tkMc("..yb", "..yb", "..yb", "..yb", "..yb", "..yb", "yyyb", "bbbb")    // 8 bottom right
.const KG_TL = 0
.const KG_L = 3
.const KG_SP = 4
.const KG_BL = 6
.const KG_PTR = 9
.var tkFont = Hashtable()
.function kf(c, r0, r1, r2, r3, r4, r5, r6) { .eval tkFont.put(c, List().add(r0, r1, r2, r3, r4, r5, r6)) }
.eval kf(">", ".##....", "..##...", "...##..", "....##.", "...##..", "..##...", ".##....")
.eval kf("A", "..###..", ".##.##.", "##...##", "##...##", "#######", "##...##", "##...##")
.eval kf("B", "######.", "##...##", "##...##", "######.", "##...##", "##...##", "######.")
.eval kf("C", ".#####.", "##...##", "##.....", "##.....", "##.....", "##...##", ".#####.")
.eval kf("D", "#####..", "##..##.", "##...##", "##...##", "##...##", "##..##.", "#####..")
.eval kf("E", "#######", "##.....", "##.....", "######.", "##.....", "##.....", "#######")
.eval kf("F", "#######", "##.....", "##.....", "######.", "##.....", "##.....", "##.....")
.eval kf("G", ".#####.", "##...##", "##.....", "##.####", "##...##", "##...##", ".#####.")
.eval kf("H", "##...##", "##...##", "##...##", "#######", "##...##", "##...##", "##...##")
.eval kf("I", ".####..", "..##...", "..##...", "..##...", "..##...", "..##...", ".####..")
.eval kf("J", "....###", ".....##", ".....##", ".....##", "##...##", "##...##", ".#####.")
.eval kf("K", "##...##", "##..##.", "##.##..", "####...", "##.##..", "##..##.", "##...##")
.eval kf("L", "##.....", "##.....", "##.....", "##.....", "##.....", "##.....", "#######")
.eval kf("M", "##...##", "###.###", "#######", "##.#.##", "##...##", "##...##", "##...##")
.eval kf("N", "##...##", "###..##", "####.##", "##.####", "##..###", "##...##", "##...##")
.eval kf("O", ".#####.", "##...##", "##...##", "##...##", "##...##", "##...##", ".#####.")
.eval kf("P", "######.", "##...##", "##...##", "######.", "##.....", "##.....", "##.....")
.eval kf("Q", ".#####.", "##...##", "##...##", "##...##", "##.#.##", "##..##.", ".###.##")
.eval kf("R", "######.", "##...##", "##...##", "######.", "##.##..", "##..##.", "##...##")
.eval kf("S", ".#####.", "##...##", "##.....", ".#####.", ".....##", "##...##", ".#####.")
.eval kf("T", "######.", "..##...", "..##...", "..##...", "..##...", "..##...", "..##...")
.eval kf("U", "##...##", "##...##", "##...##", "##...##", "##...##", "##...##", ".#####.")
.eval kf("V", "##...##", "##...##", "##...##", "##...##", ".##.##.", "..###..", "...#...")
.eval kf("W", "##...##", "##...##", "##...##", "##.#.##", "#######", "###.###", "##...##")
.eval kf("X", "##...##", ".##.##.", "..###..", "...#...", "..###..", ".##.##.", "##...##")
.eval kf("Y", "##..##.", "##..##.", "##..##.", ".####..", "..##...", "..##...", "..##...")
.eval kf("Z", "#######", ".....##", "....##.", "...##..", "..##...", ".##....", "#######")
.eval kf("0", ".#####.", "##...##", "##..###", "##.#.##", "###..##", "##...##", ".#####.")
.eval kf("1", "...##..", "..###..", "...##..", "...##..", "...##..", "...##..", ".######")
.eval kf("2", ".#####.", "##...##", ".....##", "..####.", ".##....", "##.....", "#######")
.eval kf("3", ".#####.", "##...##", ".....##", "..####.", ".....##", "##...##", ".#####.")
.eval kf(".", ".......", ".......", ".......", ".......", ".......", "..##...", "..##...")
.eval kf(",", ".......", ".......", ".......", ".......", "..##...", "..##...", ".##....")
.eval kf(@"'", "..##...", "..##...", ".##....", ".......", ".......", ".......", ".......")
.eval kf("?", ".#####.", "##...##", ".....##", "...###.", "...##..", ".......", "...##..")
.eval kf("!", "..##...", "..##...", "..##...", "..##...", "..##...", ".......", "..##...")
.eval kf(":", ".......", "..##...", "..##...", ".......", "..##...", "..##...", ".......")
.eval kf("-", ".......", ".......", ".......", ".#####.", ".......", ".......", ".......")
// the letters used, in order of first use (after the pointer)
.var tkLetters = ">"
.for (var t = 0; t < tkTexts.size(); t++) {
    .var s = tkTexts.get(t)
    .for (var i = 0; i < s.size(); i++) {
        .var c = s.charAt(i)
        .if (c != " " && c != "|") {
            .errorif !tkFont.containsKey(c), "no talk glyph for " + c
            .var found = false
            .for (var g = 0; g < tkLetters.size(); g++) .if (tkLetters.charAt(g) == c) .eval found = true
            .if (!found) .eval tkLetters = tkLetters + c
        }
    }
}
.for (var g = 0; g < tkLetters.size(); g++) {
    .var rows = tkFont.get(tkLetters.charAt(g))
    .for (var y = 0; y < 8; y++) {
        .var v = 0
        .for (var x = 0; x < 8; x++) .eval v = v * 2 + ((y < 7 && x < 7 && rows.get(y).charAt(x) == "#") ? 1 : 0)
        .eval tkGly.add(v)
    }
}
.const TK_NB = 9 + tkLetters.size()
.errorif tkGly.size() != TK_NB * 8, "the talk's glyphs are wrong"
.function tkGlyph(c) {
    .if (c == " ") .return KG_SP
    .for (var g = 0; g < tkLetters.size(); g++) .if (tkLetters.charAt(g) == c) .return 9 + g
    .error "no talk glyph for " + c
}
// a text in glyph numbers, words wrapped at w columns ("|" a new line),
// OP_NL a new line, $ff the end; at most `lines` lines
.function tkEnc(s, w, lines) {
    .var out = List()
    .var parts = List()
    .var cur = ""
    .for (var i = 0; i < s.size(); i++) {
        .var c = s.charAt(i)
        .if (c == "|") {
            .eval parts.add(cur)
            .eval cur = ""
        } else .eval cur = cur + c
    }
    .eval parts.add(cur)
    .var n = 0
    .for (var p = 0; p < parts.size(); p++) {
        .var words = List()
        .var wd = ""
        .var src = parts.get(p)
        .for (var i = 0; i < src.size(); i++) {
            .if (src.charAt(i) == " ") {
                .eval words.add(wd)
                .eval wd = ""
            } else .eval wd = wd + src.charAt(i)
        }
        .eval words.add(wd)
        .var line = ""
        .for (var k = 0; k < words.size(); k++) {
            .var wk = words.get(k)
            .if (line.size() > 0 && line.size() + 1 + wk.size() > w) {
                .if (n > 0) .eval out.add(OP_NL)
                .for (var i = 0; i < line.size(); i++) .eval out.add(tkGlyph(line.charAt(i)))
                .eval n = n + 1
                .eval line = wk
            } else .eval line = line.size() > 0 ? line + " " + wk : wk
        }
        .if (n > 0) .eval out.add(OP_NL)
        .for (var i = 0; i < line.size(); i++) .eval out.add(tkGlyph(line.charAt(i)))
        .eval n = n + 1
    }
    .errorif n > lines, "a talk text has more than " + lines + " lines: " + s
    .eval out.add($ff)
    .return out
}

// ---------------------------------------------------------------- the mechanic's texts
.var opTexts = List()
.const M_TITLE = 0
.eval opTexts.add("THE MECHANIC")
.const M_ASK = 1
.eval opTexts.add("WHAT'LL IT BE, VINNIE?")
.const M_PAINT = 2
.const OM_DCOL = 2 + 32             // the stage digits' column
.eval opTexts.add("NEW PAINT JOB      $300",
                  "TUNE THE ENGINE    $500   STAGE",
                  "BETTER TIRES       $500   STAGE",
                  "DRIVE ON")
.const M_PAINTED = 6
.eval opTexts.add("A NEW COLOUR. THE POLICE WON'T|KNOW THIS CAR.",
                  "ONE PAINT JOB A VISIT, PAL.|THE PAINT HAS TO DRY.",
                  "TUNED! SHE GOES LIKE A ROCKET NOW.",
                  "NEW TIRES! SHE STICKS TO THE ROAD|LIKE CHEWING GUM.",
                  "THAT'S AS GOOD AS IT GETS.|THE REST IS UP TO THE DRIVER.",
                  "NO CASH, NO WORK, PAL. ROB A BANK|OR SOMETHING.")
.const M_ONCE = 7
.const M_TUNED = 8                  // + 1: the tires
.const M_MAX = 10
.const M_BROKE = 11
.const M_HELP = 12
.eval opTexts.add("UP, DOWN AND FIRE")
.errorif opTexts.size() != M_HELP + 1, "the mechanic's text numbers are wrong"

// the mechanic's glyph codes: the bitmap font's, then ? , ' : (OP_X0 on)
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

// REU bank 2: the talk's index (K_*), the mechanic's index (M_*), the texts
.const TK_W = 38                    // the talk box: columns TK_X ... + 37
.const TK_X = 1
.const TK_C = TK_X + 2              // its text column (36 wide)
.const TK_A = TK_C + 2              // the answers' (34 wide, the pointer before them)
.const TK_Y = 4                     // rows TK_Y ... + 16
.const TK_H = 17
.label vTK_C = TK_C
.label vTK_Y = TK_Y
.const OP_IDX = tkTexts.size() * 2  // the mechanic's index in bank 2
.var opData = List()
.var opAt = List()
.var opMax = 0
.for (var t = 0; t < tkTexts.size() + opTexts.size(); t++) {
    .var e = List()
    .if (t < tkTexts.size()) {
        .var s = tkTexts.get(t)
        .if ((t >= K_RE && t < K_LAME) || t >= K_FUMB) .eval e = tkEnc(s, TK_W - 4 - 2, 2)
        else .if (t >= K_CH) .eval e = tkEnc(s, TK_W - 2 - 2, 2)
        else .eval e = tkEnc(s, TK_W - 2 - 2, 2)
    } else .eval e = opEnc(opTexts.get(t - tkTexts.size()))
    .eval opAt.add(opData.size())
    .if (e.size() > opMax) .eval opMax = e.size()
    .for (var i = 0; i < e.size(); i++) .eval opData.add(e.get(i))
}
.errorif opMax > 128, "a text is too long for OP_BUF"
.var tkMax = 0
.for (var t = 0; t < tkTexts.size(); t++) .eval tkMax = max(tkMax, opAt.get(t + 1) - opAt.get(t))
.const TK_LEN = tkMax               // the longest talk text (OP_BUF, tk_codes after it)
.const tk_codes = OP_BUF + $80 - TK_NB
.errorif TK_LEN > $80 - TK_NB, "a talk text is too long for OP_BUF: " + TK_LEN
.errorif OP_IDX + opTexts.size() * 2 > 256, "the text indexes must be in page 0 of bank 2"
.const OP_LEN = opMax

// the mechanic's four extra glyphs: 8 rows of 4 pixels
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

// ---------------------------------------------------------------- the mechanic's code
ov2_src:
.pseudopc NEWS_OV {
ov2:
    jmp om_main                     // + 0 (OV_MECH)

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

// back to the streets (the font as it was)
op_exit:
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
    adc #OP_IDX                     // (carry clear: a < 128)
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
    .byte M_HELP, 1, 23, 2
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
ov2_end:
}
.errorif ov2_end > NEWS_OV + R_OVLEN, "the mechanic's overlay is too long: $" + toHexString(ov2_end)

// ---------------------------------------------------------------- the talk's code
// tp_main saves Vinnie's walking sprites and the marker's (hidden meanwhile)
// and fetches this in their place (TK_RUN, from bank 1), then calls tk_main: carry clear if there was no room for the box (then Pew
// Pew), else the robbery is done (end_rob)
tk_src:
.pseudopc TK_RUN {
tk_main:
    lda lv_en                       // the sprites go meanwhile (the IRQ keeps
    sta tk_en                       // lv_en: no new frame)
    lda #0
    sta lv_en
    jsr tk_borrow
    bcc !+
    jmp tk_spr                      // (carry clear: no room)
!:  ldx #0                          // a bank or a card shop
    lda target
    cmp #16
    bcc !+
    inx
!:  stx ot_ven
    txa                             // its lines: 0-19 or 6-25
    asl
    sta ot_off
    asl
    adc ot_off
    sta ot_off
    lda #0
    sta ot_good
    sta ot_round
tk_loop:
    jsr tk_head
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
    clc
    adc ot_off
    adc #K_CH
    jsr tk_line2                    // the line (black, rows 2-3)
    lda #K_VINNIE
    ldx #TK_C
    ldy #TK_Y + 5
    jsr tk_white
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
    clc
    adc ot_off
    adc #K_RE
    sta ot_ans,x
    ldx #2
ot_fill:
    lda ot_ans,x
    bpl ot_next
!:  stx tk_i
    jsr rng_next                    // a fumble
    and #15
    ora #K_FUMB
    ldx tk_i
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
    ldx #0
ot_print:
    stx tk_n
    lda tk_arow,x
    tay
    lda ot_ans,x
    ldx #TK_A
    jsr tk_say                      // (black)
    ldx tk_n
    inx
    cpx #3
    bne ot_print
    lda #K_HELP
    ldx #TK_C
    ldy #TK_Y + 15
    jsr tk_white
    jsr tk_menu
    stx tk_n
    jsr tk_head
    jsr rng_next                    // what the teller thinks of it
    and #7
    ldx tk_n
    cpx ot_pos
    bne !+
    inc ot_good
    ora #K_GOOD - K_BAD
!:  clc
    adc #K_BAD
    jsr tk_line2
    jsr tk_fire
    inc ot_round
    lda ot_round
    cmp #3
    beq !+
    jmp tk_loop
!:  dec ot_round                     // how it went (the header of round 3)
    jsr tk_head
    lda ot_good
    cmp #2
    lda #K_QUIET
    bcs !+
    lda #K_ALARM
!:  jsr tk_line2
    lda ot_good                     // the line under it
    cmp #2
    lda #K_OUT2
    adc #0
    eor #1
    ldx #TK_C
    ldy #TK_Y + 5
    jsr tk_white
    jsr tk_fire
    jsr tk_close
    lda wanted                      // the robbery's end (end_rob: the loot,
    sta ot_w                        // the next job, the police, the guard)
    lda ot_good
    cmp #2
    bcs ot_quiet
    lda wanted                      // the alarm: one police car more
    cmp #3
    bcs !+
    inc wanted
!:  jsr end_rob
    lda ot_w                        // (the stars as after any robbery)
    cmp #3
    bcs !+
    adc #1
!:  sta wanted
    sec
    rts
ot_quiet:
    jsr end_rob                     // a quiet job: no new star, no police,
    lda ot_w                        // no guard, nobody saw the car
    sta wanted
    jsr cops_off
    jsr clean_car
    sec
    rts

// a random line of the place's 20 (0-19)
ot_r20:
    jsr rng_next
    and #31
    cmp #20
    bcs ot_r20
    rts

// a clean box with its header: THE TELLER: / THE OWNER: and the round
tk_head:
    jsr tk_box
    lda #K_TELLER
    clc
    adc ot_ven
    ldx #TK_C
    ldy #TK_Y + 1
    jsr tk_white
    lda #K_ROUND
    clc
    adc ot_round
    ldx #TK_X + TK_W - 2 - 12
    ldy #TK_Y + 1
    bne tk_white                    // (always)
// a clean box
tk_box:
    lda #TK_Y
    sta tk_r
    ldx #KG_TL
!:  jsr tk_row
    inc tk_r
    ldx #KG_L
    lda tk_r
    cmp #TK_Y + TK_H - 1
    bcc !-
    ldx #KG_BL
    jmp tk_row
// text a at column x, row y: white (tk_white), black (tk_say)
tk_white:
    pha
    lda #1
    bne !+
tk_say:
    pha
    lda #0
!:  sta tk_col
    stx tk_c0
    sty tk_r
    pla
    asl                             // the index in bank 2 (2 bytes a text)
    tax
    ldy #0
    lda #2
    jsr tk_txt
    ldx OP_BUF                      // the text
    ldy OP_BUF + 1
    lda #TK_LEN
    jsr tk_txt
    ldx #0
tk_nl:
    stx tk_i
    lda tk_r
    inc tk_r
    ldx tk_c0
    jsr tk_addr
    ldy #0
    ldx tk_i
tk_ch:
    lda OP_BUF,x
    inx
    cmp #OP_NL
    beq tk_nl
    bcs tk_rts                      // ($ff: the end)
    stx tk_i
    tax
    lda tk_codes,x
    sta (zp1),y
    lda tk_col
    sta (zp0),y
    iny
    ldx tk_i
    bne tk_ch                       // (always)
tk_rts:
    rts
// the line in rows 2-3 (black)
tk_line2:
    ldx #TK_C
    ldy #TK_Y + 2
    bne tk_say                      // (always)

// row tk_r of the box: glyphs x (the left edge), x + 1 (x 36), x + 2
tk_row:
    stx tk_n
    lda tk_r
    ldx #TK_X
    jsr tk_addr
    ldx tk_n
    lda tk_codes + 1,x
    sta tk_t
    lda #$08 | 1                    // the edge: multicolor, white
    cpx #KG_L
    bne !+
    lda #0                          // inside: hires
!:  sta tk_col
    ldy #TK_W - 2
!:  lda tk_t
    sta (zp1),y
    lda tk_col
    sta (zp0),y
    dey
    bne !-
    lda tk_codes,x
    sta (zp1),y
    lda tk_codes + 2,x
    ldy #TK_W - 1
    sta (zp1),y
    lda #$08 | 1
    sta (zp0),y
    ldy #0
    sta (zp0),y
    rts

// zp1/zp0 = screen/colour RAM at row a, column x
tk_addr:
    tay
    txa
    clc
    adc srow_lo,y
    sta zp1
    sta zp0
    lda srow_hi,y
    adc #0
    tax
    ora front_hi
    sta zp1 + 1
    txa
    ora #$d8
    sta zp0 + 1
    rts

// "PRESS FIRE" and wait for it
tk_fire:
    lda #K_FIRE
    ldx #TK_C
    ldy #TK_Y + 15
    jsr tk_white
!:  jsr wait_frame
    jsr read_input
    lda joy_new
    and #$10
    beq !-
    rts

// pick one of the three answers (up, down, fire): x; the chosen one white
// with the pointer, the others black
tk_menu:
    lda #0
    sta tk_sel
tm_draw:
    ldx #0
tm_row:
    stx tk_n
    lda tk_arow,x
    sta tk_r
    ldy #KG_SP
    lda #0
    cpx tk_sel
    bne !+
    ldy #KG_PTR
    lda #1
!:  sta tk_col
    lda tk_codes,y
    sta tk_t
    lda tk_r
    ldx #TK_C
    jsr tk_addr
    ldy #0
    lda tk_t
    sta (zp1),y
    jsr tm_col
    inc tk_r
    lda tk_r
    ldx #TK_C
    jsr tk_addr
    jsr tm_col
    ldx tk_n
    inx
    cpx #3
    bne tm_row
tm_wait:
    jsr wait_frame
    jsr read_input
    lda joy_new
    lsr
    bcc tm_down
    lda tk_sel                      // up
    beq tm_wait
    dec tk_sel
    jmp tm_draw
tm_down:
    lsr
    bcc tm_fire
    ldx tk_sel
    cpx #2
    bcs tm_wait
    inc tk_sel
    bcc tm_draw                     // (always)
tm_fire:
    and #$04                        // (fire, shifted twice)
    beq tm_wait
    ldx tk_sel
    rts
// colour RAM from zp0 on, 36 cells: tk_col
tm_col:
    lda tk_col
    ldy #TK_W - 3
!:  sta (zp0),y
    dey
    bpl !-
    rts

// the box goes (the city back as after a bubble), the charset and the
// sprites come back
tk_close:
    lda #TK_X
    sta bub_x
    lda #TK_W
    sta bub_w
    lda #TK_Y
    sta bub_y
!:  lda #1
    sta bub_on
    jsr clear_bubble
    lda bub_y
    clc
    adc #4
    sta bub_y
    cmp #TK_Y + 20
    bcc !-
    lda #$91
    ldy #13
    jsr tk_cmd                      // the charset back
tk_spr:
    lda tk_en
    sta lv_en
    rts

// TK_NB character codes that are not on the shown screen (tk_codes; carry
// clear), the charset saved in the REU and the glyphs put in; carry set: too
// few (as th_borrow)
tk_borrow:
    lda #$90                        // the first page of the hidden screen (not
    jsr tk_hid                      // shown; the camera stands still) into the
    lda #0                          // REU: it is the table meanwhile (zp0)
    tay
!:  sta (zp0),y
    iny
    bne !-
    lda front_hi
    sta kb_s0 + 2
    clc
    adc #1
    sta kb_s1 + 2
    adc #1
    sta kb_s2 + 2
    adc #1
    sta kb_s3 + 2
    lda #1
    ldx #0
kb_scan:
kb_s0:
    ldy $c000,x
    sta (zp0),y
kb_s1:
    ldy $c100,x
    sta (zp0),y
kb_s2:
    ldy $c200,x
    sta (zp0),y
kb_s3:
    ldy $c300,x
    sta (zp0),y
    inx
    bne kb_scan
    ldx #0
    ldy #1                          // (not character 0)
!:  lda (zp0),y
    bne kb_next
    tya
    sta tk_codes,x
    inx
    cpx #TK_NB
    beq kb_ok
kb_next:
    iny
    bne !-
    lda #$91                        // the page back
    jsr tk_hid
    sec
    rts
kb_ok:
    lda #$91                        // the page back
    jsr tk_hid
    lda #$90                        // the charset into the REU
    ldy #13
    jsr tk_cmd
    lda #<(kgly_src - ov2_src)                    // the glyphs in (from bank 1), 8 bytes each
    sta tk_regs + 2
    lda #>(kgly_src - ov2_src)
    sta tk_regs + 3
    lda #1
    sta tk_regs + 4
    lda #8
    sta tk_regs + 5
    lda #0
    sta tk_regs + 6
    sta tk_n
!:  ldx tk_n
    lda tk_codes,x
    ldy #>CHARSET / 8
    sty tk_regs + 1
    asl
    rol tk_regs + 1
    asl
    rol tk_regs + 1
    asl
    rol tk_regs + 1
    sta tk_regs
    lda #$91
    jsr tk_dma
    lda tk_regs + 2
    clc
    adc #8
    sta tk_regs + 2
    bcc !+
    inc tk_regs + 3
!:  inc tk_n
    lda tk_n
    cmp #TK_NB
    bne !--
    clc
    rts
// a = REU command: the hidden screen's first page <-> R_HID (zp0 points at it)
tk_hid:
    ldy #6
    jsr tk_set
    pha
    lda #0
    sta zp0
    lda front_hi
    eor #>(SCR_A ^ SCR_B)
    sta tk_regs + 1
    sta zp0 + 1
    pla
    jmp tk_dma
// REU bank 2 address y/x, a bytes -> OP_BUF
tk_txt:
    stx tk_regs + 2
    sty tk_regs + 3
    sta tk_regs + 5
    lda #R_TXT_BANK
    sta tk_regs + 4
    lda #0
    sta tk_regs + 6
    lda #<OP_BUF
    sta tk_regs
    lda #>OP_BUF
    sta tk_regs + 1
    lda #$91
    bne tk_dma                      // (always)
// REU command a with tk_tab[y - 6 .. y]
tk_cmd:
    jsr tk_set
// REU command a ($90 stash, $91 fetch) with tk_regs; it waits for a write to
// $ff00 (bit 4 clear), done with the I/O area banked out, so the charset
// under it is reached too (as th_dma)
tk_dma:
    php
    sei
    and #$ef
    tay
    ldx #6
!:  lda tk_regs,x
    sta $df02,x
    dex
    bpl !-
    sty $df01
    lda #$34
    sta $01
    lda $ff00
    sta $ff00                       // (the transfer)
    lda #$35
    sta $01
    plp
    rts
// tk_regs = tk_tab[y - 6 .. y] (a is kept)
tk_set:
    ldx #6
!:  pha
    lda tk_tab,y
    sta tk_regs,x
    pla
    dey
    dex
    bpl !-
    rts

tk_tab:     .word 0, R_HID              // y = 6: a page of the hidden screen
            .byte 0
            .word $100
            .word CHARSET, R_CSAVE      // y = 13: the charset
            .byte 0
            .word $800
tk_arow:    .byte TK_Y + 6, TK_Y + 9, TK_Y + 12     // the answers' rows
tk_regs:    .fill 7, 0
tk_en:      .byte 0
tk_c0:      .byte 0
tk_r:       .byte 0
tk_i:       .byte 0
tk_n:       .byte 0
tk_t:       .byte 0
tk_col:     .byte 0
tk_sel:     .byte 0
ot_ven:     .byte 0
ot_off:     .byte 0
ot_good:    .byte 0
ot_round:   .byte 0
ot_used:    .byte 0, 0, 0
ot_ch:      .byte 0
ot_ans:     .byte 0, 0, 0
ot_pos:     .byte 0
ot_w:       .byte 0
tk_end:
}
.errorif tk_end > TK_RUN + TK_MAX, "the talk is too long: $" + toHexString(tk_end)
.const R_TK = tk_src - ov2_src
.label vR_TK = R_TK
kgly_src:
.fill tkGly.size(), tkGly.get(i)
.const R_KGLY = kgly_src - ov2_src
.print "Mechanic: $" + toHexString(NEWS_OV) + "-$" + toHexString(ov2_end - 1) + ", the talk $" + toHexString(TK_RUN) + "-$" + toHexString(tk_end - 1) + " (" + TK_NB + " characters), texts " + opData.size() + " bytes"
ov2_file_end:
// REU bank 2: the indexes (the texts' addresses there), the texts; LZ-packed
// (reu_init unpacks them to the bitmap's place and stashes them)
.var opIdx = List()
.for (var t = 0; t < opAt.size(); t++) .eval opIdx.add(<(opAt.size() * 2 + opAt.get(t)), >(opAt.size() * 2 + opAt.get(t)))
.for (var i = 0; i < opData.size(); i++) .eval opIdx.add(opData.get(i))
.const TXT_LEN = opIdx.size()
.var txAll = List().addAll(opIdx).addAll(thxAll).addAll(tuneB2).addAll(tuneB1)   // + the thoughts, the chopper, the two tunes (bank 0)
.errorif txAll.size() > 8000, "the texts and tunes do not fit in the bitmap's place"
.var txPacked = lzPack(txAll)
tx_lz:      .fill txPacked.size(), txPacked.get(i)
