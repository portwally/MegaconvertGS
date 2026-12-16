# Checks test/view3200.sh: the VIEW3200 log lines, then MAME's snapshots against the
# "3200 color" files saved from the same pictures (pixels, each line's table last colour
# first), decoded here.
import os, sys, re, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from png_read import read_png
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
res = os.path.join(root, "build", "test", "results")
log = open(os.path.join(res, "MC.LOG#040000"), "rb").read().decode().split("\r")
views = [l for l in log if l.startswith("VIEW3200")]
ok = True
def report(label, problems):
    global ok
    print(f"{label:58s} {'OK' if not problems else 'FAIL: ' + '; '.join(problems)}")
    ok &= not problems
for k, (name, want) in enumerate([("photo, 320 x 200", "0000"), ("BIG, 266 x 150", "0000"), ("a $C1 picture", "FFFF")]):
    m = re.search(r"late \$([0-9A-F]{4}), skipped in a frame \(direct, PEA\) \$([0-9A-F]{2})([0-9A-F]{2})", views[k]) if k < len(views) else None
    problems = []
    if not m: problems.append(f"no result ({views[k] if k < len(views) else 'not run'})")
    else:
        if m.group(1) != want: problems.append(f"late ${m.group(1)}, not ${want}")
        if want == "0000" and int(m.group(3), 16) > int(m.group(2), 16):
            problems.append(f"PEA skipped more than the direct stores (${m.group(3)}, ${m.group(2)})")
    report(f"VIEW3200 {name}: lines late {want == '0000' and '0' or '(not that kind)'}", problems)

def decode(path, w, h):
    d = open(path, "rb").read()
    rows = []
    for y in range(h):
        table = [d[32000 + y * 32 + (15 - c) * 2] | d[32001 + y * 32 + (15 - c) * 2] << 8 for c in range(16)]
        row = []
        for x in range(w):
            v = d[y * 160 + x // 2] >> (0 if x & 1 else 4) & 15
            c = table[v]
            row.append(((c >> 8 & 15) * 17, (c >> 4 & 15) * 17, (c & 15) * 17))
        rows.append(row)
    return rows
def result(name):
    for f in os.listdir(os.path.join(res, "MCOUT")):
        if f.split("#")[0] == name + ".C": return os.path.join(res, "MCOUT", f)
shots = sorted(glob.glob(os.path.join(root, "build", "test", "mame", "apple2gs", "*.png")))
frames = [read_png(s) for s in shots]
for name, label, w, h in [("V1", "photo", 320, 200), ("V3", "BIG (the picture's 266 x 150)", 266, 150)]:
    path = result(name)
    if not path:
        report(f"MAME shows the {label} in every line's colours", ["no 3200 file saved"]); continue
    want = decode(path, w, h)
    found = None
    for s, (sw, sh, img) in zip(shots, frames):
        for oy in range(0, sh - 199):
            for ox in range(0, sw - 639, 2):
                if all(img[oy + y][ox + 2 * x] == want[y][x] for y in range(0, h, 37) for x in range(0, w, 29)) and \
                   all(img[oy + y][ox + 2 * x] == want[y][x] for y in range(h) for x in range(w)):
                    found = os.path.basename(s); break
            if found: break
        if found: break
    report(f"MAME shows the {label} in every line's colours" + (f" ({found})" if found else ""),
           [] if found else ["no snapshot matches"])
sys.exit(0 if ok else 1)
