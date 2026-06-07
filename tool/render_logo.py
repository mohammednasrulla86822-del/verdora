"""
Verdore logo raster renderer.

Draws the same sprout mark used in-app (CustomPainter) directly to PNGs at
multiple sizes, plus a square app-icon variant with a soft cream background.

Run:
    python3 tool/render_logo.py

Outputs in assets/logo/:
    verdore_logo_<size>.png            (transparent background)
    verdore_app_icon_1024.png          (cream-bg square, no badge)
    verdore_app_icon_512.png
    verdore_app_icon_256.png
"""

from __future__ import annotations

import math
import os
from PIL import Image, ImageDraw, ImageFilter

# ── Palette (matches the in-app theme) ───────────────────────────────────────
EVERGREEN   = (27, 67, 50)        # #1B4332
TERRACOTTA  = (199, 93, 60)       # #C75D3C
HONEY       = (217, 154, 43)      # #D99A2B
SAGE        = (207, 225, 199)     # #CFE1C7
CREAM       = (251, 248, 242)     # #FBF8F2
WHITE       = (255, 255, 255)


# ── Geometry helpers ─────────────────────────────────────────────────────────

def lerp(a: tuple, b: tuple, t: float) -> tuple:
    """Linear interpolate between two RGB tuples."""
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient_three_stop(t: float) -> tuple:
    """Diagonal ember gradient: evergreen (0) → terracotta (0.55) → honey (1)."""
    if t <= 0.55:
        return lerp(EVERGREEN, TERRACOTTA, t / 0.55)
    return lerp(TERRACOTTA, HONEY, (t - 0.55) / 0.45)


def bezier_points(p0, pc, p1, samples: int = 64) -> list[tuple]:
    """Sample a quadratic Bezier into a polyline."""
    out = []
    for i in range(samples + 1):
        t = i / samples
        x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * pc[0] + t ** 2 * p1[0]
        y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * pc[1] + t ** 2 * p1[1]
        out.append((x, y))
    return out


def leaf_path(tip, base, bulge) -> list[tuple]:
    """
    Teardrop leaf path between `tip` and `base`. `bulge` is the outer curve
    magnitude (positive = curves outward to the right of the tip→base vector).
    """
    mid = ((tip[0] + base[0]) / 2, (tip[1] + base[1]) / 2)
    dx, dy = base[0] - tip[0], base[1] - tip[1]
    length = math.hypot(dx, dy) or 1
    # Perpendicular unit vector.
    px, py = -dy / length, dx / length
    outer = (mid[0] + px * bulge, mid[1] + py * bulge)
    inner = (mid[0] - px * bulge * 0.18, mid[1] - py * bulge * 0.18)
    forward = bezier_points(tip, outer, base, samples=72)
    back = bezier_points(base, inner, tip, samples=72)
    return forward + back[1:]


# ── Layer painters ───────────────────────────────────────────────────────────

def paint_badge(draw: ImageDraw.ImageDraw, size: int) -> None:
    """Soft sage circle. We approximate the linear sage gradient by overlaying
    a diagonal alpha-graded patch — the eye reads it as the same gradient.
    """
    # Solid base (lighter half of the gradient).
    draw.ellipse((0, 0, size, size), fill=SAGE)


def paint_badge_gradient_layer(size: int) -> Image.Image:
    """Diagonal alpha layer that lightens the bottom-right of the badge."""
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    px = layer.load()
    cx, cy, r = size / 2, size / 2, size / 2
    for y in range(size):
        for x in range(size):
            dx, dy = x - cx, y - cy
            if dx * dx + dy * dy <= r * r:
                # 0 at top-left → 1 at bottom-right
                t = ((x / size) + (y / size)) / 2
                # We reduce alpha as we go bottom-right (simulate lighter).
                alpha = int(110 * (1 - t))
                if alpha > 0:
                    px[x, y] = (255, 255, 255, alpha)
    return layer


def fill_polygon_gradient(canvas: Image.Image, polygon: list[tuple],
                          bbox: tuple) -> None:
    """
    Fill the polygon on `canvas` using the ember 3-stop gradient.
    Gradient direction = bottom-left → top-right of the polygon bbox.
    """
    x0, y0, x1, y1 = bbox
    w = max(1, x1 - x0)
    h = max(1, y1 - y0)

    # Render the gradient into a tile, then mask by the polygon.
    grad = Image.new('RGBA', (int(w), int(h)))
    gpx = grad.load()
    for j in range(int(h)):
        for i in range(int(w)):
            # bottom-left (0) to top-right (1)
            t = (i / w) * 0.6 + (1 - j / h) * 0.4
            t = max(0.0, min(1.0, t))
            c = gradient_three_stop(t)
            gpx[i, j] = (*c, 255)

    mask = Image.new('L', canvas.size, 0)
    mdraw = ImageDraw.Draw(mask)
    mdraw.polygon(polygon, fill=255)

    # Paste the gradient at the polygon's bounding box, masked.
    tmp = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
    tmp.paste(grad, (int(x0), int(y0)))
    canvas.paste(tmp, (0, 0), mask)


def _vein_layer(size: int, p_start: tuple, p_end: tuple, alpha: float,
                width_px: float, shape_polygon: list[tuple]) -> Image.Image:
    """Draw a vein clipped to the leaf shape it belongs to.

    PIL doesn't clip a stroke to an arbitrary polygon natively, so we draw
    the stroke to a full-size RGBA tile, then mask it by the leaf polygon.
    """
    vein = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    vdraw = ImageDraw.Draw(vein)
    vdraw.line(
        [p_start, p_end],
        fill=(255, 255, 255, int(255 * alpha)),
        width=max(1, int(width_px)),
    )
    mask = Image.new('L', (size, size), 0)
    mdraw = ImageDraw.Draw(mask)
    mdraw.polygon(shape_polygon, fill=255)
    vein.putalpha(Image.eval(mask, lambda v: v).point(
        lambda v: v if v else 0))  # keep mask alpha
    # `putalpha` replaced the vein alpha with the mask; combine instead.
    # Easier: redo via composite.
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    vein2 = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(vein2).line(
        [p_start, p_end],
        fill=(255, 255, 255, int(255 * alpha)),
        width=max(1, int(width_px)),
    )
    out.paste(vein2, (0, 0), mask)
    return out


def draw_logo(size: int, with_badge: bool = True,
              content_scale: float = 1.0) -> Image.Image:
    """Render the Verdore mark to a transparent RGBA image at `size` px.

    [content_scale] scales the leaves/stem/cradle within the canvas — values
    > 1 push the content outward (used by the app-icon variant to fill more
    of the square).
    """
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Design space is 200x200. Optionally bias the content larger.
    S = size / 200

    def s(v):
        # Scale relative to design centre (100, 100).
        return (v - 100) * content_scale * S + size / 2

    if with_badge:
        paint_badge(draw, size)
        img.alpha_composite(paint_badge_gradient_layer(size))
        draw = ImageDraw.Draw(img)

    # ── Seed-cradle (evergreen arc at bottom) ────────────────────────────────
    cradle_bbox = (s(64), s(128), s(136), s(152))
    draw.chord(cradle_bbox, 0, 180, fill=EVERGREEN)

    # ── Central stem ─────────────────────────────────────────────────────────
    stem_w = max(2, int(S * 8 * content_scale))
    draw.line(
        [(s(100), s(132)), (s(100), s(90))],
        fill=EVERGREEN, width=stem_w,
    )
    r = max(1, int(stem_w / 2))
    draw.ellipse((s(100) - r, s(90) - r, s(100) + r, s(90) + r), fill=EVERGREEN)
    draw.ellipse((s(100) - r, s(132) - r, s(100) + r, s(132) + r), fill=EVERGREEN)

    # ── Left leaf (solid evergreen) ──────────────────────────────────────────
    left_leaf = leaf_path(
        tip=(s(40), s(60)),
        base=(s(99), s(96)),
        bulge=S * 22 * content_scale,
    )
    draw.polygon(left_leaf, fill=EVERGREEN)
    img.alpha_composite(_vein_layer(
        size, (s(40), s(60)), (s(99), s(96)),
        alpha=0.22, width_px=S * 2.2 * content_scale, shape_polygon=left_leaf,
    ))
    draw = ImageDraw.Draw(img)

    # ── Right leaf (ember gradient) ──────────────────────────────────────────
    right_leaf = leaf_path(
        tip=(s(156), s(48)),
        base=(s(101), s(92)),
        bulge=S * 22 * content_scale,
    )
    xs = [p[0] for p in right_leaf]
    ys = [p[1] for p in right_leaf]
    bbox = (min(xs), min(ys), max(xs), max(ys))
    fill_polygon_gradient(img, right_leaf, bbox)
    img.alpha_composite(_vein_layer(
        size, (s(156), s(48)), (s(101), s(92)),
        alpha=0.36, width_px=S * 2.2 * content_scale, shape_polygon=right_leaf,
    ))
    draw = ImageDraw.Draw(img)

    # ── Ember dot (the spark) ────────────────────────────────────────────────
    dot_r = max(1, S * 5.5 * content_scale)
    draw.ellipse(
        (s(156) - dot_r, s(48) - dot_r, s(156) + dot_r, s(48) + dot_r),
        fill=HONEY,
    )

    # Subtle inner edge to add depth to the badge.
    if with_badge:
        shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        sdraw = ImageDraw.Draw(shadow)
        sdraw.ellipse((1, 1, size - 1, size - 1), outline=(0, 0, 0, 22),
                      width=max(1, int(S * 1.6)))
        shadow = shadow.filter(ImageFilter.GaussianBlur(max(1.0, S * 1.2)))
        img.alpha_composite(shadow)

    return img


def draw_app_icon(size: int) -> Image.Image:
    """Square app icon: cream background, soft sage halo, mark scaled up to fill."""
    icon = Image.new('RGBA', (size, size), CREAM + (255,))

    # Soft sage halo behind the mark — gives it an iOS-friendly silhouette.
    halo = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    hdraw = ImageDraw.Draw(halo)
    halo_r = int(size * 0.34)
    cx = cy = size // 2
    hdraw.ellipse((cx - halo_r, cy - halo_r, cx + halo_r, cy + halo_r),
                  fill=SAGE + (170,))
    halo = halo.filter(ImageFilter.GaussianBlur(size * 0.025))
    icon.alpha_composite(halo)

    # Mark fills 88% of the canvas with content_scale > 1 so leaves push out.
    mark_size = int(size * 0.88)
    pad = (size - mark_size) // 2
    mark = draw_logo(mark_size, with_badge=False, content_scale=1.45)
    icon.paste(mark, (pad, pad), mark)
    return icon


# ── Driver ───────────────────────────────────────────────────────────────────

def main():
    here = os.path.dirname(os.path.abspath(__file__))
    out_dir = os.path.normpath(os.path.join(here, '..', 'assets', 'logo'))
    os.makedirs(out_dir, exist_ok=True)

    # Transparent badge marks at multiple sizes.
    sizes_transparent = [32, 64, 128, 192, 256, 512, 1024]
    for s in sizes_transparent:
        out = os.path.join(out_dir, f'verdore_logo_{s}.png')
        draw_logo(s, with_badge=True).save(out, optimize=True)
        print(f'  ✓ {out}')

    # Square app-icon variants (cream background, no inner badge).
    for s in [256, 512, 1024]:
        out = os.path.join(out_dir, f'verdore_app_icon_{s}.png')
        draw_app_icon(s).save(out, optimize=True)
        print(f'  ✓ {out}')

    # A web favicon (32) without the badge for tiny clarity.
    favicon = draw_logo(32, with_badge=False)
    fav_out = os.path.join(out_dir, 'verdore_favicon_32.png')
    favicon.save(fav_out, optimize=True)
    print(f'  ✓ {fav_out}')


if __name__ == '__main__':
    main()
