# Checks MegaconvertGS's Apple II save formats (test/a2save.sh): each saved file against a
# model of Save.s's rules (model() below), made from the screen saved as $C1 beside it.
# Pictures loaded from Apple II files must also save back as they were.
import os, sys
PICTURES = [  # tag, file on the test disk, load format id, width, height
    ("S32", "MCTEST:S320.C1", "c1", 320, 200),
    ("S64", "MCTEST:S640.C1", "c1", 640, 200),
    ("HGR", "MCAPPLE:HGR.PIC", "hgr", 280, 192),
    ("DHR", "MCAPPLE:DHR.PIC", "dhr", 280, 192),
    ("DHB", "MCAPPLE:DHRBW.PIC", "dhrbw", 560, 192),
    ("HGB", "MCAPPLE:HGRBW.PIC", "hgrbw", 280, 192),
    ("LOR", "MCNEWFMT:LORES", "lores", 280, 192),
    ("DLR", "MCNEWFMT:DLORES", "dlores", 280, 192),
    ("PSG", "MCAPPLE:PSGS.GR", "psgs", 88, 52),
    ("PSB", "MCAPPLE:PSBW.GR", "psbw", 88, 52),
]
# Saved again with the options window's other choices (A2OPT dithering size).
OPTIONS = [(1, 0), (2, 0), (0, 1), (1, 1)]
OPT_PICTURES = ["S32", "S64", "PSG"]
OPT_FORMATS = ["hgr", "hgrbw", "dhr", "dhrbw", "lores", "psbw", "psgs"]
FORMATS = ["hgr", "hgrbw", "dhr", "dhrbw", "lores", "dlores", "hgrp", "hgrbwp", "dhrp", "dhrbwp", "psbw", "psgs"]
# Apple II files of type $08 (test/make_newfmt.py): each opened by itself must give the
# picture it was made from, loaded as that format.
OPENS = [("HGR.PK", "MCAPPLE:HGR.PIC", "hgr"), ("DHR.PK", "MCAPPLE:DHR.PIC", "dhr"),
         ("FOT1", "MCAPPLE:HGR.PIC", "hgr"), ("FOT4", "MCAPPLE:HGR.PIC", "hgrbw"),
         ("FOT2", "MCAPPLE:DHR.PIC", "dhrbw"), ("FOT3", "MCAPPLE:DHRBW.PIC", "dhr")]
# Print Shop graphics saved here, then opened by themselves (by type and size: B & W 576
# bytes at $5800, IIgs $F8/$C323): each must give the picture it was saved from.
REOPEN = [("PSB.PSBW", "MCAPPLE:PSBW.GR", "psbw"), ("PSG.PSGS", "MCAPPLE:PSGS.GR", "psgs")]
# Print Shop IIgs full panels (440 x 364, PanelSave.s): these pictures, with these options
# (dithering, size); each also opened again by itself, in its colours.
PANELS = [("S32", 0, 0), ("S64", 1, 1), ("PSG", 0, 0)]
# saved as it was loaded: (tag, format) -> the original file
SAME = {("DHR", "dhr"): "DHR.PIC", ("DHB", "dhrbw"): "DHRBW.PIC", ("HGB", "hgrbw"): "HGRBW.PIC",
        ("LOR", "lores"): "../newfmt/LORES", ("DLR", "dlores"): "../newfmt/DLORES",
        ("PSG", "psgs"): "PSGS.GR", ("PSB", "psbw"): "PSBW.GR"}
if sys.argv[1:] == ["commands"]:
    for tag, disk, fid, w, h in PICTURES:
        print(f"LOAD AS {fid} *:{disk}")
        print(f"SAVE C1 *:MCOUT:{tag}.C")
        for fmt in FORMATS:
            print(f"SAVE AS {fmt} *:MCOUT:{tag}.{fmt.upper()}")
    for d, f in OPTIONS:
        print(f"A2OPT {d} {f}")
        for tag, disk, fid, w, h in PICTURES:
            if tag in OPT_PICTURES:
                print(f"LOAD AS {fid} *:{disk}")
                for fmt in OPT_FORMATS:
                    print(f"SAVE AS {fmt} *:MCOUT:{tag}.{fmt.upper()}{d}{f}")
    for tag, d, f in PANELS:
        disk, fid = next((disk, fid) for t, disk, fid, w, h in PICTURES if t == tag)
        print(f"A2OPT {d} {f}")
        print(f"LOAD AS {fid} *:{disk}")
        print(f"SAVE AS pspanel *:MCOUT:{tag}.PAN{d}{f}")
        print(f"LOAD *:MCOUT:{tag}.PAN{d}{f}")
        print(f"SAVE RGB *:MCOUT:{tag}.PR{d}{f}")
    print("A2OPT 0 0")
    for k, (name, orig, fid) in enumerate(OPENS):
        print(f"LOAD AS {fid} *:{orig}")
        print(f"SAVE C1 *:MCOUT:O{k}A")
        print(f"LOAD *:MCNEWFMT:{name}")
        print(f"SAVE C1 *:MCOUT:O{k}B")
    for k, (name, orig, fid) in enumerate(REOPEN):
        print(f"LOAD AS {fid} *:{orig}")
        print(f"SAVE C1 *:MCOUT:R{k}A")
        print(f"LOAD *:MCOUT:{name}")
        print(f"SAVE C1 *:MCOUT:R{k}B")
    print("SHOW")
    sys.exit()

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
res = os.path.join(root, "build", "test", "results", "MCOUT")
def ours(name):
    for f in os.listdir(res):
        if f.split("#")[0] == name:
            return open(os.path.join(res, f), "rb").read(), f.split("#")[1] if "#" in f else ""
    return None, ""

A2PAL = [0x000, 0xD03, 0x852, 0xF60, 0x070, 0x555, 0x0D0, 0xFF0,
         0x009, 0xD0D, 0xAAA, 0xF98, 0x22F, 0x6AF, 0x0F9, 0xFFF,
         # 16-23: Print Shop IIgs's eight in its own order (yellow 4, magenta 2, cyan 1),
         # as Apple.s shows them: white, blue, red, purple, yellow, green, orange, black
         0xFFF, 0x00F, 0xD00, 0x72C, 0xFF0, 0x0E0, 0xF70, 0x000,
         # 24, 25: the standard 640 colours' red and green, for the desktop
         0xF00, 0x0F0]
# The desktop (desk): each even column black, red, green or white, each odd one black, blue,
# yellow or white (the standard 640 colour table), and each colour's number among its four.
DESK_CANDS = ([23, 24, 25, 16], [23, 17, 20, 16])
DESK_VAL = {16: 3, 17: 1, 20: 2, 23: 0, 24: 1, 25: 2}
HCAND = [0, 15, 9, 6, 12, 3]

def colours(scr, w, h):
    """The 12-bit colour shown at each pixel of the picture (top left of the screen)."""
    rows = []
    for y in range(h):
        scb = scr[0x7D00 + y]
        pal = [scr[0x7E00 + (scb & 15) * 32 + 2 * i] | scr[0x7E00 + (scb & 15) * 32 + 2 * i + 1] << 8 for i in range(16)]
        line = scr[y * 160:(y + 1) * 160]
        if scb & 0x80:
            row = [pal[(8, 12, 0, 4)[x & 3] + (line[x >> 2] >> (6 - 2 * (x & 3)) & 3)] & 0xFFF for x in range(w)]
        else:
            row = [pal[line[x >> 1] >> (0 if x & 1 else 4) & 15] & 0xFFF for x in range(w)]
        rows.append(row)
    return rows

def comps(c):
    return [(c >> 8 & 15) * 17, (c >> 4 & 15) * 17, (c & 15) * 17]

def near(v, cands):
    """The closest of cands to channels v (squared differences / 4, the first of equals)."""
    best = None
    for k, n in enumerate(cands):
        d = sum((abs(x - y) >> 2) ** 2 for x, y in zip(comps(A2PAL[n]), v))
        if best is None or d < best[0]:
            best = (d, k)
    return best[1]

TOLO = [0, 1, 8, 9, 4, 5, 12, 13, 2, 3, 10, 11, 6, 7, 14, 15]
def TEXTOFF(t):
    return (t & 7) * 128 + (t >> 3) * 40

def rowoff(y):
    return (y & 7) * 0x400 + (y >> 3 & 7) * 0x80 + (y >> 6) * 40

BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

def model(rows, w, h, fmt, dith=0, fit=0, p640=False):
    """Save.s's Apple II saver. The picture takes the whole screen (fit 0) or as much as its
    proportions let it, centred (fit 1: its share across w / 320 or 640, down h / 200; the
    shorter side rounded), the rest black. Each place there is the average of the pixels it
    covers (channels 0-255, rounded down; columns i w / Wa up to (i + 1) w / Wa, lines the
    same way, one at least). Then (dith 0) Floyd-Steinberg errors (7, 3, 5 and the rest of
    16ths, rounded down; dropped at the edges and at black borders), or (1) a 4 x 4 Bayer
    offset ((2n - 15) x 5 a channel, x 80 for black & white), or (2) nothing, and the
    closest it can be."""
    places = {"hgr": 140, "hgrbw": 280, "dhr": 140, "dhrbw": 560, "lores": 40, "dlores": 80,
              "psbw": 88, "psgs": 88, "pspanel": 440, "desk": 640}[fmt]
    lo = fmt.endswith("lores")
    ps = fmt.startswith("ps")                               # Print Shop: 88 x 52 on white paper
    panel = fmt == "pspanel"                                # (a full panel: 440 x 364, packed below)
    desk = fmt == "desk"                                    # (the desktop: 640 x 200, then its message)
    H = 48 if lo else 364 if panel else 52 if ps else 200 if desk else 192
    bw = fmt.endswith("bw")
    top = 2550 if bw else 255
    nch = 1 if bw else 3
    Wa, Ha, X0, Y0 = places, H, 0, 0
    if fit:
        A, B = ((19 * w, (46 if p640 else 23) * h) if panel else (13 * w, (44 if p640 else 22) * h) if ps
                else (5 * w, (16 if p640 else 8) * h))
        if B <= A:
            Ha = max((2 * H * B + A) // (2 * A), 1); Y0 = (H - Ha) // 2
        else:
            Wa = max((2 * places * A + B) // (2 * B), 1); X0 = (places - Wa) // 2
    out = bytearray({"hgr": 8192, "hgrbw": 8192, "dhr": 16384, "dhrbw": 16384, "lores": 1024, "dlores": 2048,
                     "psbw": 576, "psgs": 1716, "pspanel": 7 * 20020, "desk": 32000}[fmt])
    err = [[0] * (places + 2) for _ in range(nch)]          # for this line, at place + 1
    for y in range(H):
        yy = y - Y0
        inside = []
        vals = []
        if 0 <= yy < Ha:
            r0, r1 = yy * h // Ha, (yy + 1) * h // Ha
            lines = rows[r0:max(r1, r0 + 1)]
        for i in range(places):
            ii = i - X0
            if 0 <= yy < Ha and 0 <= ii < Wa:
                x0, x1 = ii * w // Wa, (ii + 1) * w // Wa
                px = [comps(line[x]) for line in lines for x in range(x0, max(x1, x0 + 1))]
                vals.append([sum(p[ch] for p in px) // len(px) for ch in range(3)])
                inside.append(True)
            else:
                vals.append([0, 0, 0])
                inside.append(False)
        nxt = [[0] * (places + 2) for _ in range(nch)]
        if fmt == "hgr":                                    # each byte's colour pair
            vote = [0] * 40
            for i, c in enumerate(vals):
                k = HCAND[near(c, HCAND)]
                vote[2 * i // 7] += 1 if k in (12, 3) else -1 if k in (9, 6) else 0
            dotcol = [(12 if d % 2 == 0 else 3) if vote[d // 7] > 0 else (9 if d % 2 == 0 else 6) for d in range(280)]
        dots = []
        carry = [0] * nch
        for i, c in enumerate(vals):
            if not inside[i]:                               # black: no errors in or out
                for ch in range(nch):
                    nxt[ch][i + 1] = 0
                    carry[ch] = 0
                if ps: dots.append(1 if bw else 16)         # (Print Shop: white, no ink)
                elif desk: dots.append(16 | i & 1)          # (the desktop: light blue)
                elif bw: dots.append(0)
                elif lo: dots.append(0)
                elif fmt == "hgr": dots += [0, 0]
                else: dots += [0, 0, 0, 0]
                continue
            pat = 0
            if dith == 1:
                pat = (2 * BAYER[(y & 3) * 4 + (i & 3)] - 15) * (80 if bw else 5)
            base = [3 * c[0] + 6 * c[1] + c[2]] if bw else c
            v = [min(max(x + err[ch][i + 1] + carry[ch] + pat, 0), top) for ch, x in enumerate(base)]
            if bw:
                on = v[0] >= 1275
                p = [2550 if on else 0]
                dots.append(1 if on else 0)
            else:
                cands = ([0, 15, dotcol[2 * i], dotcol[2 * i + 1]] if fmt == "hgr" else
                         DESK_CANDS[i & 1] if desk else list(range(16, 24)) if ps else list(range(16)))
                k = near(v, cands)
                p = comps(A2PAL[cands[k]])
                if lo or ps or desk:
                    dots.append(cands[k])
                elif fmt == "hgr":
                    dots += [(0, 0), (1, 1), (1, 0), (0, 1)][k]
                else:
                    n = cands[k]
                    dots += [n >> 3 & 1, n >> 2 & 1, n >> 1 & 1, n & 1]
            if dith:
                continue
            for ch in range(nch):
                e = v[ch] - p[ch]
                e7, e3, e5 = 7 * e >> 4, 3 * e >> 4, 5 * e >> 4
                carry[ch] = e7
                nxt[ch][i] += e3
                nxt[ch][i + 1] += e5
                nxt[ch][i + 2] += e - e7 - e3 - e5
        for ch in range(nch):                                # (the edges' errors dropped)
            nxt[ch][0] = 0
            nxt[ch][places + 1] = 0
        err = nxt
        if desk:                                            # 640 mode: 4 a byte, the first in bits 7-6
            for i, d in enumerate(dots):
                out[y * 160 + (i >> 2)] |= DESK_VAL[d] << (6 - 2 * (i & 3))
            continue
        if panel:                                           # a plane for each colour code, 55 bytes a row
            for i, d in enumerate(dots):
                if d > 16:
                    out[(d - 17) * 20020 + y * 55 + (i >> 3)] |= 0x80 >> (i & 7)
            continue
        if ps:                                              # Print Shop: 11 bytes a row, top bit first
            for i, d in enumerate(dots):
                at, bit = y * 11 + (i >> 3), 0x80 >> (i & 7)
                ink = (4 if d == 0 else 0) if bw else d - 16
                for plane, b in enumerate((4, 2, 1)):        # yellow, magenta, cyan planes
                    if ink & b:
                        out[plane * 572 + at] |= bit
            continue
        if lo:                                              # the text page: LoRes colour numbers
            for i, n in enumerate(dots):
                c = TOLO[n]
                at = TEXTOFF(y >> 1) + (i >> 1 if fmt == "dlores" else i)
                if fmt == "dlores":
                    if i & 1: at += 1024
                    else: c = (c >> 1 | c << 3) & 15
                out[at] |= c << (4 if y & 1 else 0)
            continue
        for g in range(len(dots) // 7):
            byte = sum(dots[7 * g + i] << i for i in range(7))
            if fmt == "hgr" and vote[g] > 0:
                byte |= 0x80
            if fmt.startswith("hgr"):
                out[rowoff(y) + g] = byte
            else:
                out[rowoff(y) + g // 2 + (8192 if g & 1 else 0)] = byte
    if panel:
        return panel_file(out)
    return bytes(out)

def panel_file(planes):
    """PanelSave.s: a byte with bit k for each colour code k that has dots (none: an empty
    black plane), then those planes as one PackBits stream: runs of 3 or more (over 128:
    $80 and a 16-bit count), else bytes as they are, up to 128, until three alike begin."""
    used = [k for k in range(1, 8) if any(planes[(k - 1) * 20020:k * 20020])] or [7]
    d = b"".join(planes[(k - 1) * 20020:k * 20020] for k in used)
    o, i = bytearray([sum(1 << k for k in used)]), 0
    while i < len(d):
        n = 1
        while i + n < len(d) and n < 0xFFFF and d[i + n] == d[i]: n += 1
        if n >= 3:
            o += bytes((0x80, n & 255, n >> 8, d[i])) if n > 128 else bytes((257 - n, d[i])); i += n
            continue
        j = i
        while j < len(d) and j - i < 128 and not (j + 2 < len(d) and d[j] == d[j + 1] == d[j + 2]): j += 1
        o += bytes((j - i - 1,)) + d[i:j]; i = j
    return bytes(o)

def unpackbytes(d):
    o, i = bytearray(), 0
    while i < len(d):
        f = d[i]; n = (f & 0x3F) + 1; i += 1
        k = f >> 6
        if k == 0: o += d[i:i + n]; i += n
        elif k == 1: o += bytes([d[i]]) * n; i += 1
        elif k == 2: o += d[i:i + 4] * n; i += 4
        else: o += bytes([d[i]]) * (n * 4); i += 1
    return bytes(o)

def visible(data, size):
    """The screen bytes of a HiRes page (or two): the low 7 bits, no screen holes; of a
    text page (or two): all 8 bits, no screen holes."""
    keep = bytearray()
    if size <= 2048:
        for half in range(0, size, 1024):
            for t in range(24):
                keep += data[half + TEXTOFF(t):half + TEXTOFF(t) + 40]
        return bytes(keep)
    for half in range(0, size, 8192):
        for y in range(192):
            keep += bytes(b & 0x7F for b in data[half + rowoff(y):half + rowoff(y) + 40])
    return bytes(keep)

ok = True
for tag, disk, fid, w, h in PICTURES:
    scr, _ = ours(f"{tag}.C")
    if scr is None or len(scr) != 32768:
        print(f"{tag}: no $C1 screen saved"); ok = False; continue
    rows = colours(scr, w, h)
    for fmt in FORMATS:
        name = f"{tag}.{fmt.upper()}"
        got, typ = ours(name)
        packed = fmt.endswith("p")
        want = model(rows, w, h, fmt[:-1] if packed else fmt)
        if packed and got is not None:
            got = unpackbytes(got)
        if got is None:
            print(f"{name:12} not saved"); ok = False; continue
        res_ = "OK" if got == want else "DIFFERENT"
        if got != want:
            ok = False
            diff = [i for i in range(len(want)) if i >= len(got) or got[i] != want[i]]
            res_ += f" ({len(got)} bytes, {len(diff)} differ, first at {diff[0] if diff else '-'})"
        want_aux = ("060400" if fmt.endswith("lores") else "065800" if fmt == "psbw" else "F8C323" if fmt == "psgs" else
                    ("084000" if fmt.startswith("hgr") else "084001") if packed else "062000")
        if not typ.upper().startswith(want_aux):
            res_ += f" (type {typ}, not ${want_aux[:2]}/${want_aux[2:]})"; ok = False
        extra = ""
        if (tag, fmt) in SAME:
            orig = open(os.path.normpath(os.path.join(root, "build", "fixtures", "apple", SAME[(tag, fmt)])), "rb").read()
            if fmt.startswith("ps"):                        # (the picture's bytes; 4 spare after B & W)
                n = 572 if fmt == "psbw" else 1716
                same = orig[:n] == got[:n] and len(got) == len(want)
            else:
                same = visible(orig, len(want)) == visible(got, len(want))
            extra = "  saved as loaded" if same else "  NOT as loaded"
            ok &= same
        print(f"{name:12} {typ:10} {res_}{extra}")
for d, f in OPTIONS:
    for tag, disk, fid, w, h in PICTURES:
        if tag not in OPT_PICTURES:
            continue
        scr, _ = ours(f"{tag}.C")
        rows = colours(scr, w, h)
        for fmt in OPT_FORMATS:
            name = f"{tag}.{fmt.upper()}{d}{f}"
            got, typ = ours(name)
            want = model(rows, w, h, fmt, d, f, bool(scr[0x7D00] & 0x80))
            good = got == want
            ok &= good
            print(f"{name:14} {'OK' if good else 'DIFFERENT' if got else 'not saved'}")
PANEL_RGB = [(255, 255, 255), (0, 0, 255), (221, 0, 0), (119, 34, 204), (255, 255, 0), (0, 238, 0), (255, 119, 0), (0, 0, 0)]
def panel_rgb(f):                                           # (as PSPanel.s loads it)
    codes = [k for k in range(1, 8) if f[0] >> k & 1]
    d, i = bytearray(), 1
    while i < len(f):
        n = f[i]; i += 1
        if n < 128: d += f[i:i + n + 1]; i += n + 1
        elif n > 128: d += f[i:i + 1] * (257 - n); i += 1
        else: d += f[i + 2:i + 3] * (f[i] | f[i + 1] << 8); i += 3
    rgb = bytearray()
    for y in range(364):
        for x in range(440):
            c = 0
            for n, k in enumerate(codes):
                if d[n * 20020 + y * 55 + (x >> 3)] >> (7 - (x & 7)) & 1: c |= k
            rgb += bytes(PANEL_RGB[c])
    return bytes(rgb)
for tag, d, f in PANELS:
    w, h = next((w, h) for t, disk, fid, w, h in PICTURES if t == tag)
    scr, _ = ours(f"{tag}.C")
    rows = colours(scr, w, h)
    want = model(rows, w, h, "pspanel", d, f, bool(scr[0x7D00] & 0x80))
    got, typ = ours(f"{tag}.PAN{d}{f}")
    good = got == want and typ.upper().startswith("F8C324")
    ok &= good
    print(f"{tag}.PAN{d}{f:<6} {typ or '':10} {'OK' if good else 'DIFFERENT' if got else 'not saved'}")
    back, _ = ours(f"{tag}.PR{d}{f}")
    good = back is not None and back == panel_rgb(want)
    ok &= good
    print(f"{tag}.PAN{d}{f:<6} opened again in its colours {'OK' if good else 'DIFFERENT'}")
log = open(os.path.join(root, "build", "test", "results", "MC.LOG#040000"), "rb").read().decode().split("\r")
for k, (name, orig, fid) in enumerate(OPENS):
    a, _ = ours(f"O{k}A")
    b, _ = ours(f"O{k}B")
    how = next((l.split(": ", 1)[1] for l in log if l.startswith(f"LOAD *:MCNEWFMT:{name}:")), "?")
    good = a is not None and a == b
    ok &= good
    print(f"{name:12} opened by itself {'as ' + fid + ' OK' if good else 'DIFFERENT'}  ({how})")
for k, (name, orig, fid) in enumerate(REOPEN):
    a, _ = ours(f"R{k}A")
    b, _ = ours(f"R{k}B")
    how = next((l.split(": ", 1)[1] for l in log if l.startswith(f"LOAD *:MCOUT:{name}:")), "?")
    good = a is not None and a == b
    ok &= good
    print(f"{name:12} saved, opened by itself {'as ' + fid + ' OK' if good else 'DIFFERENT'}  ({how})")
print("all OK" if ok else "FAILED")
sys.exit(0 if ok else 1)
