// Boogie Bandit - build-time helpers shared by the graphics scripts:
// random numbers, the game's own fonts (no ROM font anywhere) and the
// RLE packer whose 6502 depacker is `unpack` in boogie.asm.

// ---------------------------------------------------------------- random
.var seed = 1977
.function rnd(n) {
    .eval seed = mod(seed * 75 + 74, 65537)
    .return mod(seed, n)
}

// ---------------------------------------------------------------- 4x7 font
// Chunky capitals and digits, 4 pixels wide. Used for the comic bubbles
// (scaled 2x2), the title logo (scaled up and slanted) and the sprite texts.
.var font4 = Hashtable()
.function glyph(c, r0, r1, r2, r3, r4, r5, r6) {
    .eval font4.put(c, List().add(r0, r1, r2, r3, r4, r5, r6))
    .return 0
}
.eval glyph("A", ".##.", "#..#", "#..#", "####", "#..#", "#..#", "#..#")
.eval glyph("B", "###.", "#..#", "#..#", "###.", "#..#", "#..#", "###.")
.eval glyph("C", ".##.", "#..#", "#...", "#...", "#...", "#..#", ".##.")
.eval glyph("D", "###.", "#..#", "#..#", "#..#", "#..#", "#..#", "###.")
.eval glyph("E", "####", "#...", "#...", "###.", "#...", "#...", "####")
.eval glyph("F", "####", "#...", "#...", "###.", "#...", "#...", "#...")
.eval glyph("G", ".##.", "#..#", "#...", "#.##", "#..#", "#..#", ".###")
.eval glyph("H", "#..#", "#..#", "#..#", "####", "#..#", "#..#", "#..#")
.eval glyph("I", "###.", ".#..", ".#..", ".#..", ".#..", ".#..", "###.")
.eval glyph("J", "..##", "...#", "...#", "...#", "#..#", "#..#", ".##.")
.eval glyph("K", "#..#", "#.#.", "##..", "##..", "#.#.", "#..#", "#..#")
.eval glyph("L", "#...", "#...", "#...", "#...", "#...", "#...", "####")
.eval glyph("M", "#..#", "####", "####", "#..#", "#..#", "#..#", "#..#")
.eval glyph("N", "#..#", "##.#", "##.#", "#.##", "#.##", "#..#", "#..#")
.eval glyph("O", ".##.", "#..#", "#..#", "#..#", "#..#", "#..#", ".##.")
.eval glyph("P", "###.", "#..#", "#..#", "###.", "#...", "#...", "#...")
.eval glyph("R", "###.", "#..#", "#..#", "###.", "#.#.", "#..#", "#..#")
.eval glyph("S", ".###", "#...", "#...", ".##.", "...#", "...#", "###.")
.eval glyph("T", "###.", ".#..", ".#..", ".#..", ".#..", ".#..", ".#..")
.eval glyph("U", "#..#", "#..#", "#..#", "#..#", "#..#", "#..#", ".##.")
.eval glyph("W", "#..#", "#..#", "#..#", "#..#", "####", "####", "#..#")
.eval glyph("Y", "#..#", "#..#", ".##.", ".#..", ".#..", ".#..", ".#..")
.eval glyph("Z", "####", "...#", "..#.", ".#..", "#...", "#...", "####")
.eval glyph("!", ".#..", ".#..", ".#..", ".#..", ".#..", "....", ".#..")
.eval glyph("-", "....", "....", "....", "###.", "....", "....", "....")
.eval glyph(" ", "....", "....", "....", "....", "....", "....", "....")
.eval glyph("0", ".##.", "#..#", "#.##", "##.#", "#..#", "#..#", ".##.")
.eval glyph("1", ".#..", "##..", ".#..", ".#..", ".#..", ".#..", "###.")
.eval glyph("7", "####", "...#", "..#.", ".#..", ".#..", ".#..", ".#..")
.eval glyph("9", ".##.", "#..#", "#..#", ".###", "...#", "#..#", ".##.")
.eval glyph("2", ".##.", "#..#", "...#", "..#.", ".#..", "#...", "####")
.eval glyph("3", "###.", "...#", "...#", ".##.", "...#", "...#", "###.")
.eval glyph("4", "#..#", "#..#", "#..#", "####", "...#", "...#", "...#")
.eval glyph("5", "####", "#...", "###.", "...#", "...#", "#..#", ".##.")
.eval glyph("6", ".##.", "#...", "#...", "###.", "#..#", "#..#", ".##.")
.eval glyph("8", ".##.", "#..#", "#..#", ".##.", "#..#", "#..#", ".##.")
.eval glyph("Q", ".##.", "#..#", "#..#", "#..#", "#.##", "#..#", ".###")
.eval glyph("V", "#..#", "#..#", "#..#", "#..#", "#..#", ".##.", ".##.")
.eval glyph("X", "#..#", "#..#", ".##.", ".##.", "#..#", "#..#", "#..#")
.eval glyph(".", "....", "....", "....", "....", "....", "....", ".#..")
.eval glyph("$", ".#..", ".###", "#...", ".##.", "...#", "###.", ".#..")
.eval glyph(@"\"", "#.#.", "#.#.", "#.#.", "....", "....", "....", "....")
.function fontPix(c, x, y) {
    .if (x < 0 || x > 3 || y < 0 || y > 6) .return false
    .return font4.get(c).get(y).charAt(x) == "#"
}

// ---------------------------------------------------------------- 3x5 font
// Tiny HUD font (multicolor sprite pixels).
.var font3 = Hashtable()
.function glyph3(c, r0, r1, r2, r3, r4) {
    .eval font3.put(c, List().add(r0, r1, r2, r3, r4))
    .return 0
}
.eval glyph3("0", "###", "#.#", "#.#", "#.#", "###")
.eval glyph3("1", ".#.", "##.", ".#.", ".#.", "###")
.eval glyph3("2", "###", "..#", "###", "#..", "###")
.eval glyph3("3", "###", "..#", ".##", "..#", "###")
.eval glyph3("4", "#.#", "#.#", "###", "..#", "..#")
.eval glyph3("5", "###", "#..", "###", "..#", "###")
.eval glyph3("6", "###", "#..", "###", "#.#", "###")
.eval glyph3("7", "###", "..#", "..#", ".#.", ".#.")
.eval glyph3("8", "###", "#.#", "###", "#.#", "###")
.eval glyph3("9", "###", "#.#", "###", "..#", "###")
.eval glyph3("F", "###", "#..", "##.", "#..", "#..")
.eval glyph3("P", "##.", "#.#", "##.", "#..", "#..")
.eval glyph3("S", ".##", "#..", ".#.", "..#", "##.")
.eval glyph3("C", ".##", "#..", "#..", "#..", ".##")
.eval glyph3("O", ".#.", "#.#", "#.#", "#.#", ".#.")
.eval glyph3("R", "##.", "#.#", "##.", "#.#", "#.#")
.eval glyph3("E", "###", "#..", "##.", "#..", "###")
.eval glyph3(" ", "...", "...", "...", "...", "...")
.eval glyph3("T", "###", ".#.", ".#.", ".#.", ".#.")
.eval glyph3("I", "###", ".#.", ".#.", ".#.", "###")
.eval glyph3("M", "#.#", "###", "###", "#.#", "#.#")

// ---------------------------------------------------------------- RLE packer
// Control byte c: $00-$7f = c+1 literal bytes follow; $80-$fe = next byte
// repeated c-$7e times (2..128); $ff = end.
.function rlePack(src) {
    .var out = List()
    .var n = src.size()
    .var i = 0
    .while (i < n) {
        .var r = 1
        .while (i + r < n && r < 128 && src.get(i + r) == src.get(i)) .eval r = r + 1
        .if (r >= 3) {
            .eval out.add($80 + r - 2)
            .eval out.add(src.get(i))
            .eval i = i + r
        } else {
            .var j = i
            .var lit = List()
            .var stop = false
            .while (!stop && j < n && lit.size() < 128) {
                .if (j + 2 < n && src.get(j) == src.get(j + 1) && src.get(j) == src.get(j + 2)) {
                    .eval stop = true
                } else {
                    .eval lit.add(src.get(j))
                    .eval j = j + 1
                }
            }
            .eval out.add(lit.size() - 1)
            .for (var k = 0; k < lit.size(); k++) .eval out.add(lit.get(k))
            .eval i = j
        }
    }
    .eval out.add($ff)
    .return out
}

// ---------------------------------------------------------------- LZ
// LZ packer (lz_unpack in boogie.asm, for the REU edition's newspaper): a
// token below $80: t + 1 literal bytes follow; $80-$fe: a match of (t & $7f)
// + 3 bytes, its distance back (2 bytes, lo hi) follows; $ff: the end.
.function lzPack(src) {
    .var out = List()
    .var n = src.size()
    .var heads = Hashtable()
    .var lit = List()
    .var i = 0
    .while (i < n) {
        .var best = 0
        .var bestd = 0
        .if (i + 2 < n) {
            .var key = src.get(i) * 65536 + src.get(i + 1) * 256 + src.get(i + 2)
            .if (heads.containsKey(key)) {
                .var cands = heads.get(key)
                .var c = cands.size() - 1
                .var tries = 0
                .while (c >= 0 && tries < 24) {
                    .var p = cands.get(c)
                    .var l = 3
                    .while (i + l < n && l < 129 && src.get(p + l) == src.get(i + l)) .eval l = l + 1
                    .if (l > best) {
                        .eval best = l
                        .eval bestd = i - p
                    }
                    .eval c = c - 1
                    .eval tries = tries + 1
                }
            }
        }
        .var step = 1
        .if (best >= 4) .eval step = best
        .if (best >= 4) {
            .if (lit.size() > 0) {
                .eval out.add(lit.size() - 1)
                .for (var k = 0; k < lit.size(); k++) .eval out.add(lit.get(k))
                .eval lit = List()
            }
            .eval out.add($80 + best - 3, <bestd, >bestd)
        } else {
            .eval lit.add(src.get(i))
            .if (lit.size() == 128) {
                .eval out.add(127)
                .for (var k = 0; k < 128; k++) .eval out.add(lit.get(k))
                .eval lit = List()
            }
        }
        .for (var s = 0; s < step; s++) {
            .if (i + s + 2 < n) {
                .var k2 = src.get(i + s) * 65536 + src.get(i + s + 1) * 256 + src.get(i + s + 2)
                .if (!heads.containsKey(k2)) .eval heads.put(k2, List())
                .eval heads.get(k2).add(i + s)
            }
        }
        .eval i = i + step
    }
    .if (lit.size() > 0) {
        .eval out.add(lit.size() - 1)
        .for (var k = 0; k < lit.size(); k++) .eval out.add(lit.get(k))
    }
    .eval out.add($ff)
    .return out
}
