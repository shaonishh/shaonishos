import math
import os
import struct
import sys

from PIL import Image, ImageDraw

# ---- look (tweak these) ---------------------------------------------------
PINK = (214, 64, 120)          # front strand
PINK_BACK = (238, 150, 185)    # back strand
BLACK = (20, 20, 20, 255)      # the arrow
WHITE = (255, 255, 255, 255)   # outlines
ARROW_H = 0.46                 # arrow height, as a fraction of the cursor size
HELIX_FROM = (0.30, 0.60)      # top end of the helix (fraction of cursor size)
HELIX_TO = (0.82, 0.97)        # bottom end of the helix
FRAMES = 24
DELAY_MS = 45
SIZES = [32, 40, 48, 56, 64, 72, 96]
HOT = (0.05, 0.05)             # click point = arrow tip
SS = 8

ARROW = [(0, 0), (0, 16.5), (3.8, 12.7), (6.6, 19.0), (9.1, 17.9), (6.3, 11.8), (11.6, 11.8)]


def line(d, p, q, w, col):
    d.line([p, q], fill=col, width=max(1, int(w)))
    r = w / 2
    for x, y in (p, q):
        d.ellipse([x - r, y - r, x + r, y + r], fill=col)


def draw_arrow(d, S):
    k = S * ARROW_H / 19.0
    tx, ty = S * HOT[0], S * HOT[1]
    pts = [(tx + x * k, ty + y * k) for x, y in ARROW]
    ow = S * 0.045  # outline width (half of it shows outside the arrow)
    for i in range(len(pts)):
        line(d, pts[i], pts[(i + 1) % len(pts)], ow, WHITE)
    d.polygon(pts, fill=BLACK)


def draw_helix(d, S, phase):
    p0 = (S * HELIX_FROM[0], S * HELIX_FROM[1])
    p1 = (S * HELIX_TO[0], S * HELIX_TO[1])
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(dx, dy)
    nx, ny = -dy / L, dx / L
    amp = L * 0.17
    turns = 1.3
    N = 120

    def pt(t, ph):
        a = 2 * math.pi * turns * t + ph
        off = math.sin(a) * amp
        return (p0[0] + dx * t + nx * off, p0[1] + dy * t + ny * off), math.cos(a)

    items = []
    for k in range(N + 1):
        t = k / N
        for ph in (phase, phase + math.pi):
            pos, depth = pt(t, ph)
            items.append((depth, pos))
    rungs = []
    for k in range(6, N, 18):
        t = k / N
        a, _ = pt(t, phase)
        b, _ = pt(t, phase + math.pi)
        rungs.append((a, b))

    def rad(depth):
        return L * 0.044 * (0.85 + 0.25 * (depth + 1) / 2)

    for depth, pos in sorted(items, key=lambda x: x[0]):
        r = rad(depth) + L * 0.016
        d.ellipse([pos[0] - r, pos[1] - r, pos[0] + r, pos[1] + r], fill=WHITE)
    for a, b in rungs:
        line(d, a, b, L * 0.090, WHITE)
    for a, b in rungs:
        line(d, a, b, L * 0.052, (105, 60, 95, 255))
    for depth, pos in sorted(items, key=lambda x: x[0]):
        r = rad(depth)
        col = (PINK if depth >= 0 else PINK_BACK) + (255,)
        d.ellipse([pos[0] - r, pos[1] - r, pos[0] + r, pos[1] + r], fill=col)


def frame(size, phase):
    S = size * SS
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_helix(d, S, phase)
    draw_arrow(d, S)
    return im.resize((size, size), Image.LANCZOS)


def argb_premul(im):
    px = im.load()
    w, h = im.size
    out = bytearray()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            r = r * a // 255
            g = g * a // 255
            b = b * a // 255
            out += struct.pack("<I", (a << 24) | (r << 16) | (g << 8) | b)
    return bytes(out)


def build_cursor(path):
    chunks = []
    for size in SIZES:
        for i in range(FRAMES):
            img = frame(size, 2 * math.pi * i / FRAMES)
            hx = int(round(HOT[0] * size))
            hy = int(round(HOT[1] * size))
            head = struct.pack("<9I", 36, 0xFFFD0002, size, 1, size, size, hx, hy, DELAY_MS)
            chunks.append((size, head + argb_premul(img)))
    ntoc = len(chunks)
    pos = 16 + 12 * ntoc
    toc = b""
    body = b""
    for size, data in chunks:
        toc += struct.pack("<3I", 0xFFFD0002, size, pos + len(body))
        body += data
    with open(path, "wb") as f:
        f.write(b"Xcur" + struct.pack("<3I", 16, 0x10000, ntoc) + toc + body)


# Every cursor shape (X11, CSS and legacy names) points at the one cursor.
NAMES = """
default arrow top_left_arrow left_arrow right_ptr center_ptr draft_large draft_small
pointer pointing_hand hand hand1 hand2 grab grabbing openhand closedhand dnd-none
e29285e634086352946a0e7090d73106 9d800788f1b08800ae810202380a0822
text xterm ibeam vertical-text cell plus cross crosshair tcross
wait watch progress left_ptr_watch half-busy 08e8e1c95fe2fc01f976f1e063a24ccd 3ecb610c1bf2410f44200f48c40d3599
help question_arrow whats_this left_ptr_help context-menu
not-allowed no-drop dnd-no-drop crossed_circle forbidden circle
move fleur all-scroll size_all
copy dnd-copy alias dnd-link link dnd-move dnd-ask
zoom-in zoom-out
col-resize row-resize ew-resize ns-resize nesw-resize nwse-resize
sb_h_double_arrow sb_v_double_arrow h_double_arrow v_double_arrow split_h split_v
size_hor size_ver size_bdiag size_fdiag
n-resize s-resize e-resize w-resize ne-resize nw-resize se-resize sw-resize
top_side bottom_side left_side right_side
top_left_corner top_right_corner bottom_left_corner bottom_right_corner
ul_angle ur_angle ll_angle lr_angle
""".split()


def main(out):
    cdir = os.path.join(out, "cursors")
    os.makedirs(cdir, exist_ok=True)
    build_cursor(os.path.join(cdir, "left_ptr"))
    for name in NAMES:
        if name != "left_ptr":
            os.symlink("left_ptr", os.path.join(cdir, name))
    with open(os.path.join(out, "index.theme"), "w") as f:
        f.write("[Icon Theme]\nName=shaonishos-helix\nComment=Black arrow with an animated pink DNA helix\n")


if __name__ == "__main__":
    main(sys.argv[1])
