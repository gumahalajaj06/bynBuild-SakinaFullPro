# Procedurally draws the SAKINAH brand icon (no external assets).
import math
from PIL import Image, ImageDraw, ImageFilter

S = 2048  # supersample, downscaled to 1024 at the end
GOLD = (212, 175, 55)
GOLD_L = (245, 226, 150)
GOLD_D = (150, 115, 25)


def radial_bg(size):
    img = Image.new("RGB", (size, size))
    px = img.load()
    cx = cy = size / 2
    maxd = math.hypot(cx, cy)
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - cx, y - cy * 0.85) / maxd
            t = min(1, d * 1.25)
            r = int(16 + (4 - 16) * t)
            g = int(122 + (45 - 122) * t)
            b = int(98 + (36 - 98) * t)
            px[x, y] = (r, g, b)
    return img


def star_pattern(size, alpha=38):
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx = cy = size / 2
    for k, rad in enumerate([0.46, 0.38, 0.30]):
        r = size * rad
        for rot in (0, math.pi / 4):
            pts = [(cx + r * math.cos(rot + math.pi / 4 + i * math.pi / 2),
                    cy + r * math.sin(rot + math.pi / 4 + i * math.pi / 2)) for i in range(4)]
            d.polygon(pts, outline=GOLD + (alpha,), width=max(3, size // 400))
    return layer


def draw_emblem(size):
    """Crescent + open book, gold on transparent."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cx = size / 2
    # crescent
    mask = Image.new("L", (size, size), 0)
    md = ImageDraw.Draw(mask)
    R = size * 0.27
    ccx, ccy = cx, size * 0.36
    md.ellipse([ccx - R, ccy - R, ccx + R, ccy + R], fill=255)
    off = R * 0.42
    md.ellipse([ccx - R + off * 1.25, ccy - R - off * 0.1, ccx + R + off * 1.25, ccy + R - off * 0.1], fill=0)
    grad = Image.new("RGBA", (size, size))
    gp = grad.load()
    for y in range(size):
        t = y / size
        c = tuple(int(GOLD_L[i] * (1 - t) + GOLD_D[i] * t * 1.2) if True else 0 for i in range(3))
        c = tuple(min(255, v) for v in c)
        for x in range(size):
            gp[x, y] = c + (255,)
    layer.paste(grad, (0, 0), mask)
    # book
    d = ImageDraw.Draw(layer)
    top = size * 0.60
    bot = size * 0.78
    w = size * 0.30
    left = [(cx, top + size * 0.02), (cx - w, top - size * 0.02), (cx - w, bot - size * 0.02), (cx, bot + size * 0.02)]
    right = [(cx, top + size * 0.02), (cx + w, top - size * 0.02), (cx + w, bot - size * 0.02), (cx, bot + size * 0.02)]
    d.polygon(left, fill=GOLD_L + (255,), outline=GOLD_D + (255,))
    d.polygon(right, fill=GOLD + (255,), outline=GOLD_D + (255,))
    for i in range(1, 5):
        f = i / 5
        y0 = top + (bot - top) * f * 0.8
        d.line([(cx - w * 0.85, y0 - size * 0.02), (cx - w * 0.12, y0 + size * 0.015)], fill=GOLD_D + (200,), width=max(3, size // 300))
        d.line([(cx + w * 0.85, y0 - size * 0.02), (cx + w * 0.12, y0 + size * 0.015)], fill=GOLD_D + (200,), width=max(3, size // 300))
    d.line([(cx, top + size * 0.02), (cx, bot + size * 0.02)], fill=GOLD_D + (255,), width=max(4, size // 250))
    # small star above the crescent opening
    sx, sy, sr = cx + R * 0.55, ccy - R * 0.1, size * 0.035
    pts = []
    for i in range(10):
        r = sr if i % 2 == 0 else sr * 0.45
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((sx + r * math.cos(a), sy + r * math.sin(a)))
    d.polygon(pts, fill=GOLD_L + (255,))
    glow = layer.filter(ImageFilter.GaussianBlur(size * 0.012))
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.alpha_composite(glow)
    out.alpha_composite(layer)
    return out


def main():
    bg = radial_bg(512).resize((S, S), Image.LANCZOS).convert("RGBA")
    bg.alpha_composite(star_pattern(S))
    emblem = draw_emblem(S)
    icon = bg.copy()
    icon.alpha_composite(emblem)
    icon.resize((1024, 1024), Image.LANCZOS).convert("RGB").save("assets/branding/icons/app_icon.png")

    # adaptive foreground: emblem scaled into the 66% safe zone on transparent canvas
    fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    scaled = emblem.resize((int(S * 0.70), int(S * 0.70)), Image.LANCZOS)
    fg.alpha_composite(scaled, ((S - scaled.width) // 2, (S - scaled.height) // 2))
    fg.resize((1024, 1024), Image.LANCZOS).save("assets/branding/icons/icon_foreground.png")

    # transparent logo
    emblem.resize((1024, 1024), Image.LANCZOS).save("assets/branding/icons/logo_transparent.png")
    print("icons ok")


main()
