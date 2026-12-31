#!/usr/bin/env python3
"""Generate reproducible UPSC Quiz Master Android launcher icon assets."""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "assets" / "branding"
OUTPUT.mkdir(parents=True, exist_ok=True)

SIZE = 1024
NAVY = (20, 43, 74, 255)
GOLD = (244, 184, 74, 255)
WHITE = (255, 255, 255, 255)
INK = (20, 43, 74, 255)


def draw_foreground() -> Image.Image:
    image = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    # Rising sun: a simple visual cue for learning and progress.
    draw.ellipse((382, 145, 642, 405), fill=GOLD)

    # Open book pages, kept inside the adaptive-icon safe zone.
    draw.polygon(
        [(164, 420), (472, 488), (472, 816), (164, 742)],
        fill=WHITE,
    )
    draw.polygon(
        [(552, 488), (860, 420), (860, 742), (552, 816)],
        fill=WHITE,
    )

    # Page edges and the centre fold.
    draw.line((512, 490, 512, 822), fill=GOLD, width=18)
    for y in (560, 630, 700):
        draw.line((222, y, 420, y + 43), fill=INK, width=13)
        draw.line((604, y + 43, 802, y), fill=INK, width=13)

    # A small, clean base line anchors the book.
    draw.line((145, 850, 879, 850), fill=GOLD, width=18)
    return image


foreground = draw_foreground()
background = Image.new("RGBA", (SIZE, SIZE), NAVY)
background.alpha_composite(foreground)

foreground.save(OUTPUT / "app_icon_foreground.png", optimize=True)
background.convert("RGB").save(OUTPUT / "app_icon.png", optimize=True)
print(f"Generated launcher assets in {OUTPUT}")
