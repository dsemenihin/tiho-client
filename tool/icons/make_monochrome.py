#!/usr/bin/env python3
"""Монохромный (тематический) слой иконки Android 13+.

Берёт исходник 1024x1024 и строит белый силуэт кита с брызгами на прозрачном
фоне: «синева» пикселя (B - (R+G)/2) у моря высокая, у кита и белых участков —
низкая. Верхняя полоса серого неба отрезается. Результат — PNG 108 dp для
каждой плотности экрана в res/mipmap-*/ic_launcher_monochrome.png.
"""
import sys
from pathlib import Path

from PIL import Image, ImageFilter

# Размеры монохромного слоя (108 dp) по плотностям экрана.
SIZES = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
# Порог «синевы» (0..255): пиксели синее этого — море (прозрачные).
BLUENESS_THRESHOLD = 25


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(
            "Использование: make_monochrome.py <исходник 1024x1024> <каталог res>"
        )
    src, res = Path(sys.argv[1]), Path(sys.argv[2])

    im = Image.open(src).convert("RGB")
    if im.size != (1024, 1024):
        raise SystemExit(f"Ожидается квадрат 1024x1024, получено {im.size}")

    # Квадрат без верхней полосы серого неба (y 190..1024), центр по X.
    im = im.crop((95, 190, 929, 1024))
    w, h = im.size
    px = im.load()
    mask = Image.new("L", (w, h), 0)
    mp = mask.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            mp[x, y] = 255 if (b - (r + g) / 2.0) < BLUENESS_THRESHOLD else 0

    # Чуть ужимаем маску и размываем — силуэт получается гладким.
    mask = mask.filter(ImageFilter.MinFilter(3)).filter(
        ImageFilter.GaussianBlur(1.2)
    )
    mono = Image.new("RGBA", (w, h), (255, 255, 255, 0))
    mono.putalpha(mask)

    for density, size in SIZES.items():
        out_dir = res / f"mipmap-{density}"
        out_dir.mkdir(parents=True, exist_ok=True)
        mono.resize((size, size), Image.LANCZOS).save(
            out_dir / "ic_launcher_monochrome.png", optimize=True
        )
    print("Монохромный слой сгенерирован.")


if __name__ == "__main__":
    main()
