"""Generates the app icon and splash logos from the brand palette.

The glyph is Material Icons' "campaign" megaphone (Apache-2.0), taken from
the Flutter SDK, so the artwork is original and needs no third-party assets.

    python3 tool/generate_branding.py <path-to-MaterialIcons-Regular.otf>
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

CYAN = (8, 145, 178)  # #0891B2, brand
CYAN_STRONG = (14, 116, 144)  # #0E7490
MIST = (230, 246, 250)  # #E6F6FA
WHITE = (255, 255, 255)
MEGAPHONE = ""
OUT = Path(__file__).resolve().parent.parent / "assets" / "branding"


def gradient(size: int) -> Image.Image:
    """Diagonal cyan gradient, brand top-left to the deeper tone bottom-right."""
    base = Image.new("RGB", (size, size), CYAN)
    pixels = base.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * (size - 1))
            pixels[x, y] = tuple(
                round(a + (b - a) * t) for a, b in zip(CYAN, CYAN_STRONG)
            )
    return base


def glyph(font_path: str, size: int, box: int, color) -> Image.Image:
    """The megaphone centred on a transparent square of side [box]."""
    font = ImageFont.truetype(font_path, size)
    layer = Image.new("RGBA", (box, box), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    left, top, right, bottom = draw.textbbox((0, 0), MEGAPHONE, font=font)
    position = ((box - (right - left)) / 2 - left, (box - (bottom - top)) / 2 - top)
    draw.text(position, MEGAPHONE, font=font, fill=color)
    return layer


def app_icon(font_path: str, size: int = 1024) -> Image.Image:
    icon = gradient(size).convert("RGBA")
    # Soft halo behind the glyph for depth.
    halo = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    radius = size * 0.34
    ImageDraw.Draw(halo).ellipse(
        (size / 2 - radius, size / 2 - radius, size / 2 + radius, size / 2 + radius),
        fill=(*MIST, 34),
    )
    icon.alpha_composite(halo.filter(ImageFilter.GaussianBlur(size * 0.04)))
    icon.alpha_composite(glyph(font_path, int(size * 0.5), size, WHITE))
    return icon


def rounded(image: Image.Image, radius_ratio: float = 0.225) -> Image.Image:
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, *image.size), radius=int(image.width * radius_ratio), fill=255
    )
    result = image.copy()
    result.putalpha(mask)
    return result


def main(font_path: str) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    icon = app_icon(font_path)
    # iOS rejects icons with transparency.
    icon.convert("RGB").save(OUT / "app_icon.png")

    # Android adaptive foreground: glyph inside the 66% safe zone.
    glyph(font_path, int(1024 * 0.42), 1024, WHITE).save(
        OUT / "app_icon_foreground.png"
    )

    # Splash: rounded icon. Android 12 masks to a circle, so keep it inside
    # the inner two-thirds of a 1152 canvas.
    splash = rounded(icon).resize((384, 384), Image.LANCZOS)
    splash.save(OUT / "splash_logo.png")
    android12 = Image.new("RGBA", (1152, 1152), (0, 0, 0, 0))
    android12.alpha_composite(
        glyph(font_path, int(1152 * 0.36), 1152, CYAN)
    )
    android12.save(OUT / "splash_android12.png")


if __name__ == "__main__":
    main(sys.argv[1])
