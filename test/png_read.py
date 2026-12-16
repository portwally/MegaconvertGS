# A small PNG reader (8-bit RGB or RGBA, not interlaced) for MAME's snapshots: read_png(path)
# gives the width, the height and the rows of (r, g, b).
import zlib, struct
def read_png(path):
    d = open(path, "rb").read()
    assert d[:8] == b"\x89PNG\r\n\x1a\n"
    p = 8; idat = b""; w = h = 0
    while p < len(d):
        n, t = struct.unpack(">I4s", d[p:p+8]); body = d[p+8:p+8+n]; p += 12 + n
        if t == b"IHDR": w, h, bd, ct = struct.unpack(">IIBB", body[:10]); assert bd == 8 and ct in (2, 6), (bd, ct); bpp = 3 if ct == 2 else 4
        elif t == b"IDAT": idat += body
    raw = zlib.decompress(idat); stride = w * bpp; out = []; prev = bytearray(stride); i = 0
    for y in range(h):
        f = raw[i]; line = bytearray(raw[i+1:i+1+stride]); i += 1 + stride
        for x in range(stride):
            a = line[x-bpp] if x >= bpp else 0; b = prev[x]; c = prev[x-bpp] if x >= bpp else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        out.append([tuple(line[x*bpp:x*bpp+3]) for x in range(w)]); prev = line
    return w, h, out
