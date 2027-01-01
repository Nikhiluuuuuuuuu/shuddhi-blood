#!/usr/bin/env python3
"""Generate Shuddhi app icons (PNG, Windows ICO, macOS iconset) from vector art.

Usage: python3 scripts/gen_icons.py
Writes:
  assets/icon-256.png, assets/icon-512.png, assets/icon-1024.png
  assets/shuddhi.ico                      (16..256 multi-size)
  packaging/macos/AppIcon.iconset/*.png   (for iconutil -> AppIcon.icns)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

BG_TOP = (16, 23, 35)
BG_BOT = (6, 10, 16)
BORDER = (34, 48, 63)
JADE = (46, 230, 166)
JADE_HI = (95, 242, 190)
JADE_SOFT = (46, 230, 166, 46)


def bezier(p0, p1, p2, n=24):
    pts = []
    for i in range(n + 1):
        t = i / n
        x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0]
        y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]
        pts.append((x, y))
    return pts


def stroke_path(draw, pts, width, fill, close=False):
    """Round-cap/round-join polyline stroke."""
    r = width / 2.0
    if close:
        pts = pts + [pts[0]]
    for i in range(len(pts) - 1):
        draw.line([pts[i], pts[i + 1]], fill=fill, width=width)
    for p in pts:
        draw.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=fill)


def render(size=1024):
    S = size
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    # Vertical gradient tile
    grad = Image.new("RGBA", (S, S))
    gd = ImageDraw.Draw(grad)
    for y in range(S):
        t = y / (S - 1)
        c = tuple(int(BG_TOP[i] * (1 - t) + BG_BOT[i] * t) for i in range(3))
        gd.line([(0, y), (S, y)], fill=c + (255,))
    # Squircle-ish rounded rect mask
    radius = int(S * 0.225)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, S - 1, S - 1], radius=radius, fill=255)
    img.paste(grad, (0, 0), mask)

    d = ImageDraw.Draw(img, "RGBA")
    # Border
    bw = max(2, int(S * 0.012))
    d.rounded_rectangle([bw, bw, S - 1 - bw, S - 1 - bw], radius=radius - bw // 2,
                        outline=BORDER + (255,), width=bw)

    # Art is authored in a 44x44 box, mapped into the tile with padding.
    pad = S * 0.165
    k = (S - 2 * pad) / 44.0

    def P(x, y):
        return (pad + x * k, pad + y * k)

    # Halo ring
    cx, cy = P(22.0, 22.0)
    hr = 20.5 * k
    halo = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], outline=JADE_SOFT, width=max(2, int(S * 0.006)))
    img.alpha_composite(halo)

    line_w = max(4, int(S * 0.046))
    # Shield outline
    pts = []
    pts.append(P(22.0, 6.2))
    pts.append(P(33.8, 10.6))
    pts.append(P(33.8, 20.6))
    pts += bezier(P(33.8, 20.6), P(32.8, 30.6), P(22.0, 37.6))
    pts += bezier(P(22.0, 37.6), P(11.2, 30.6), P(10.2, 20.6))
    pts.append(P(10.2, 10.6))
    pts.append(P(22.0, 6.2))
    # Soft glow under the shield
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    stroke_path(ImageDraw.Draw(glow), pts, line_w, (46, 230, 166, 110))
    glow = glow.filter(ImageFilter.GaussianBlur(S * 0.03))
    img.alpha_composite(glow)
    d = ImageDraw.Draw(img, "RGBA")
    stroke_path(d, pts, line_w, JADE + (255,))

    # Check mark
    cw = max(5, int(S * 0.062))
    chk = [P(16.2, 20.8), P(20.3, 25.0), P(28.0, 15.4)]
    cglow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    stroke_path(ImageDraw.Draw(cglow), chk, cw, (95, 242, 190, 140))
    cglow = cglow.filter(ImageFilter.GaussianBlur(S * 0.022))
    img.alpha_composite(cglow)
    d = ImageDraw.Draw(img, "RGBA")
    stroke_path(d, chk, cw, JADE_HI + (255,))

    # Tiny corner sparkle dots
    for (sx, sy, rr, a) in [(36.5, 33.5, 0.9, 210), (7.5, 32.5, 0.7, 160)]:
        x, y = P(sx, sy)
        r = rr * k
        d.ellipse([x - r, y - r, x + r, y + r], fill=JADE + (a,))
    return img


def save_png(img, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((size, size), Image.LANCZOS).save(path)
    print("wrote", os.path.relpath(path, ROOT), f"{size}x{size}")


def main():
    master = render(1024)
    save_png(master, os.path.join(ROOT, "assets", "icon-256.png"), 256)
    save_png(master, os.path.join(ROOT, "assets", "icon-512.png"), 512)
    save_png(master, os.path.join(ROOT, "assets", "icon-1024.png"), 1024)

    ico = os.path.join(ROOT, "assets", "shuddhi.ico")
    os.makedirs(os.path.dirname(ico), exist_ok=True)
    master.save(ico, format="ICO", sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("wrote assets/shuddhi.ico")
    app_assets = os.path.join(ROOT, "app", "assets")
    os.makedirs(app_assets, exist_ok=True)
    master.save(os.path.join(app_assets, "shuddhi.ico"), format="ICO",
                sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("wrote app/assets/shuddhi.ico")

    iconset = os.path.join(ROOT, "packaging", "macos", "AppIcon.iconset")
    os.makedirs(iconset, exist_ok=True)
    for base in (16, 32, 128, 256, 512):
        save_png(master, os.path.join(iconset, f"icon_{base}x{base}.png"), base)
        save_png(master, os.path.join(iconset, f"icon_{base}x{base}@2x.png"), base * 2)


if __name__ == "__main__":
    main()
