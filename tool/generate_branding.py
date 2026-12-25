from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Callable

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / "assets" / "branding"
CONCEPTS = BRAND / "concepts"

FOREST = "#183B32"
CREAM = "#F3F0E6"
OCHRE = "#B98538"
DARK = "#1C2925"

S = 1024


def rr(draw: ImageDraw.ImageDraw, box, radius, fill):
    draw.rounded_rectangle(tuple(box), radius=radius, fill=fill)


def tile(draw: ImageDraw.ImageDraw, square_background=False):
    if square_background:
        draw.rectangle((0, 0, S, S), fill=FOREST)
    else:
        rr(draw, (32, 32, 992, 992), 224, FOREST)


def concept_a(draw: ImageDraw.ImageDraw, *, small=False, mono=None, tile_on=True, square=False):
    color = mono or CREAM
    if tile_on:
        tile(draw, square_background=square)
    # Bar-first: three ascending ledger bars. The left bar finishes as a compact J.
    rr(draw, (254, 352, 374, 700), 60, color)
    draw.line([(314, 640), (314, 690), (292, 721), (254, 740), (216, 740), (190, 724)],
              fill=color, width=120, joint="curve")
    rr(draw, (454, 284, 574, 744), 60, color)
    rr(draw, (654, 190, 774, 744), 60, color)
    if not small:
        # A restrained bridge lets the middle/right columns suggest N at close range.
        draw.line([(526, 408), (700, 294)], fill=color, width=58)
        rr(draw, (454, 284, 574, 332), 24, OCHRE if mono is None else color)


def concept_b(draw: ImageDraw.ImageDraw, *, small=False, mono=None, tile_on=True, square=False):
    color = mono or CREAM
    if tile_on:
        tile(draw, square_background=square)
    # Monogram-first: a readable J beside an N assembled from two ledger columns.
    draw.line([(318, 290), (318, 650), (302, 704), (264, 738), (218, 742), (184, 718)],
              fill=color, width=116, joint="curve")
    draw.line([(482, 708), (482, 300)], fill=color, width=112)
    draw.line([(746, 708), (746, 210)], fill=color, width=112)
    draw.line([(486, 306), (742, 700)], fill=color, width=96)
    if not small and mono is None:
        rr(draw, (434, 270, 530, 316), 20, OCHRE)


def concept_c(draw: ImageDraw.ImageDraw, *, small=False, mono=None, tile_on=True, square=False):
    color = mono or CREAM
    if tile_on:
        tile(draw, square_background=square)
    # Ledger-column: maximum three-column clarity with only a quiet J terminal.
    rr(draw, (240, 392, 366, 744), 58, color)
    rr(draw, (448, 300, 574, 744), 58, color)
    rr(draw, (656, 208, 782, 744), 58, color)
    draw.line([(302, 684), (302, 724), (260, 756), (210, 756)],
              fill=color, width=92, joint="curve")
    if not small and mono is None:
        rr(draw, (448, 300, 574, 342), 20, OCHRE)



def concept_d(draw: ImageDraw.ImageDraw, *, small=False, mono=None, tile_on=True, square=False):
    color = mono or CREAM
    if tile_on:
        tile(draw, square_background=square)
    # C/B hybrid: Concept C's ledger columns with a restrained N diagonal.
    rr(draw, (240, 392, 366, 744), 58, color)
    rr(draw, (448, 300, 574, 744), 58, color)
    rr(draw, (656, 208, 782, 744), 58, color)
    draw.line([(302, 684), (302, 724), (260, 756), (210, 756)],
              fill=color, width=92, joint="curve")
    if not small:
        draw.line([(511, 342), (719, 674)], fill=color, width=32)
    if not small and mono is None:
        rr(draw, (448, 300, 574, 342), 20, OCHRE)


CONCEPT_FUNCS: dict[str, Callable] = {
    "a-bar-first": concept_a,
    "b-monogram-first": concept_b,
    "c-ledger-column": concept_c,
    "d-balanced-n": concept_d,
}


def render(fn: Callable, size: int, *, small=False, mono=None, tile_on=True, square=False) -> Image.Image:
    scale = 4 if size <= 256 else 2
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    fn(draw, small=small, mono=mono, tile_on=tile_on, square=square)
    target = size * scale
    if target != S:
        canvas = canvas.resize((target, target), Image.Resampling.LANCZOS)
    if scale != 1:
        canvas = canvas.resize((size, size), Image.Resampling.LANCZOS)
    return canvas


def svg_tile(symbol: str, *, square=False, background=FOREST) -> str:
    bg = (
        f'<rect width="1024" height="1024" fill="{background}"/>'
        if square
        else f'<rect x="32" y="32" width="960" height="960" rx="224" fill="{background}"/>'
    )
    return svg_doc(bg + symbol)


def svg_doc(body: str, width=1024, height=1024, viewbox=None) -> str:
    vb = viewbox or f"0 0 {width} {height}"
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="{vb}" role="img" aria-label="JustNumbers Ledger Mark">'
        f"{body}</svg>\n"
    )


def a_symbol(color=CREAM, accent=True, bridge=True) -> str:
    parts = [
        f'<rect x="254" y="352" width="120" height="348" rx="60" fill="{color}"/>',
        f'<path d="M314 640v50c0 28-18 50-42 58-31 11-62 4-82-24" fill="none" '
        f'stroke="{color}" stroke-width="120" stroke-linecap="round" stroke-linejoin="round"/>',
        f'<rect x="454" y="284" width="120" height="460" rx="60" fill="{color}"/>',
        f'<rect x="654" y="190" width="120" height="554" rx="60" fill="{color}"/>',
    ]
    if bridge:
        parts.append(
            f'<path d="M526 408 700 294" fill="none" stroke="{color}" '
            'stroke-width="58" stroke-linecap="round"/>'
        )
    if accent:
        parts.append(f'<rect x="454" y="284" width="120" height="48" rx="24" fill="{OCHRE}"/>')
    return "".join(parts)


def b_symbol(color=CREAM, accent=True) -> str:
    parts = [
        f'<path d="M318 290v360c0 60-44 94-100 92-17-1-29-8-34-24" fill="none" '
        f'stroke="{color}" stroke-width="116" stroke-linecap="round" stroke-linejoin="round"/>',
        f'<path d="M482 708V300m264 408V210M486 306l256 394" fill="none" '
        f'stroke="{color}" stroke-width="112" stroke-linecap="round" stroke-linejoin="round"/>',
    ]
    if accent:
        parts.append(f'<rect x="434" y="270" width="96" height="46" rx="20" fill="{OCHRE}"/>')
    return "".join(parts)


def c_symbol(color=CREAM, accent=True) -> str:
    parts = [
        f'<rect x="240" y="392" width="126" height="352" rx="58" fill="{color}"/>',
        f'<rect x="448" y="300" width="126" height="444" rx="58" fill="{color}"/>',
        f'<rect x="656" y="208" width="126" height="536" rx="58" fill="{color}"/>',
        f'<path d="M302 684v40c-18 24-50 32-92 32" fill="none" stroke="{color}" '
        'stroke-width="92" stroke-linecap="round" stroke-linejoin="round"/>',
    ]
    if accent:
        parts.append(f'<rect x="448" y="300" width="126" height="42" rx="20" fill="{OCHRE}"/>')
    return "".join(parts)



def d_symbol(color=CREAM, accent=True, bridge=True) -> str:
    parts = [
        f'<rect x="240" y="392" width="126" height="352" rx="58" fill="{color}"/>',
        f'<rect x="448" y="300" width="126" height="444" rx="58" fill="{color}"/>',
        f'<rect x="656" y="208" width="126" height="536" rx="58" fill="{color}"/>',
        f'<path d="M302 684v40c-18 24-50 32-92 32" fill="none" stroke="{color}" '
        'stroke-width="92" stroke-linecap="round" stroke-linejoin="round"/>',
    ]
    if bridge:
        parts.append(
            f'<path d="M511 342 719 674" fill="none" stroke="{color}" '
            'stroke-width="32" stroke-linecap="round"/>'
        )
    if accent:
        parts.append(f'<rect x="448" y="300" width="126" height="42" rx="20" fill="{OCHRE}"/>')
    return "".join(parts)


SVG_SYMBOLS = {
    "a-bar-first": a_symbol,
    "b-monogram-first": b_symbol,
    "c-ledger-column": c_symbol,
    "d-balanced-n": d_symbol,
}


def write(path: Path, value: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(value, encoding="utf-8", newline="\n")


def concepts():
    CONCEPTS.mkdir(parents=True, exist_ok=True)
    for name, fn in CONCEPT_FUNCS.items():
        write(CONCEPTS / f"concept-{name}.svg", svg_tile(SVG_SYMBOLS[name]()))
        for size in (256, 32, 16):
            render(fn, size, small=size <= 32).save(CONCEPTS / f"concept-{name}-{size}.png", optimize=True)

    sheet = Image.new("RGB", (1640, 820), "#EEE9DE")
    draw = ImageDraw.Draw(sheet)
    try:
        regular = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 24)
        bold = ImageFont.truetype("C:/Windows/Fonts/seguisb.ttf", 28)
        small_font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 18)
    except OSError:
        regular = bold = small_font = ImageFont.load_default()
    draw.text((40, 24), "JustNumbers Ledger Mark — concept comparison", fill=DARK, font=bold)
    labels = {
        "a-bar-first": "A · Bar-first JN",
        "b-monogram-first": "B · Monogram-first JN",
        "c-ledger-column": "C · Ledger-column",
        "d-balanced-n": "D · Balanced N hybrid",
    }
    for col, (name, fn) in enumerate(CONCEPT_FUNCS.items()):
        x = 40 + col * 400
        draw.text((x, 82), labels[name], fill=DARK, font=regular)
        img = render(fn, 256)
        sheet.paste(img, (x, 125), img)
        draw.text((x, 394), "256 px", fill="#59645F", font=small_font)
        for row, size in enumerate((32, 16)):
            raw = render(fn, size, small=True)
            zoom = raw.resize((size * 6, size * 6), Image.Resampling.NEAREST)
            y = 435 + row * 235
            sheet.paste(zoom, (x, y), zoom)
            draw.text((x + size * 6 + 14, y + 34), f"{size} px · pixel preview", fill="#59645F", font=small_font)
    sheet.save(CONCEPTS / "concept-comparison.png", optimize=True)


def wordmark_svg(*, dark_background=False, light_background=False) -> str:
    if dark_background:
        mark = d_symbol(CREAM, accent=False, bridge=True)
        text = CREAM
        tile_part = ""
    elif light_background:
        mark = d_symbol(DARK, accent=False, bridge=True)
        text = DARK
        tile_part = ""
    else:
        mark = d_symbol(CREAM, accent=True, bridge=True)
        text = DARK
        tile_part = f'<rect x="8" y="8" width="164" height="164" rx="38" fill="{FOREST}"/>'
    body = (
        tile_part
        + f'<g transform="translate(12 12) scale(.15)">{mark}</g>'
        + f'<text x="196" y="112" fill="{text}" font-family="Segoe UI, Arial, sans-serif" '
          'font-size="60" letter-spacing="-1">'
          '<tspan font-weight="600">Just</tspan><tspan font-weight="700">Numbers</tspan></text>'
    )
    return svg_doc(body, width=600, height=180, viewbox="0 0 600 180")


def production_svgs():
    write(BRAND / "justnumbers-mark.svg", svg_tile(d_symbol()))
    write(BRAND / "justnumbers-mark-small.svg", svg_tile(d_symbol(accent=False, bridge=False)))
    write(BRAND / "justnumbers-mark-flat.svg", svg_doc(d_symbol(FOREST, accent=False, bridge=True)))
    write(BRAND / "justnumbers-mark-monochrome-dark.svg", svg_doc(d_symbol(DARK, accent=False, bridge=True)))
    write(BRAND / "justnumbers-mark-monochrome-light.svg", svg_doc(d_symbol(CREAM, accent=False, bridge=True)))
    write(BRAND / "justnumbers-wordmark-horizontal.svg", wordmark_svg())
    write(BRAND / "justnumbers-wordmark-dark-background.svg", wordmark_svg(dark_background=True))
    write(BRAND / "justnumbers-wordmark-light-background.svg", wordmark_svg(light_background=True))


def production_pngs():
    output = BRAND / "png"
    output.mkdir(parents=True, exist_ok=True)
    for size in (1024, 512, 256, 128, 64, 48, 32, 24, 16):
        render(concept_d, size, small=size <= 32).save(
            output / f"justnumbers-{size}.png", optimize=True
        )
    render(concept_d, 1024).save(output / "justnumbers-1024-transparent.png", optimize=True)
    ios_source = render(concept_d, 1024, square=True).convert("RGB")
    ios_dir = BRAND / "platform" / "ios"
    ios_dir.mkdir(parents=True, exist_ok=True)
    ios_source.save(ios_dir / "justnumbers-ios-1024.png", optimize=True)


def windows_ico():
    sizes = (16, 20, 24, 32, 48, 64, 128, 256)
    frames = [render(concept_d, size, small=size <= 32) for size in sizes]
    targets = [
        ROOT / "windows" / "runner" / "resources" / "app_icon.ico",
        BRAND / "platform" / "windows" / "justnumbers.ico",
    ]
    for target in targets:
        target.parent.mkdir(parents=True, exist_ok=True)
        frames[-1].save(
            target,
            format="ICO",
            append_images=frames[:-1],
            sizes=[(size, size) for size in sizes],
        )


def android_assets():
    res = ROOT / "android" / "app" / "src" / "main" / "res"
    legacy = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in legacy.items():
        target = res / folder
        target.mkdir(parents=True, exist_ok=True)
        render(concept_d, size, small=size <= 32).save(target / "ic_launcher.png", optimize=True)

    drawable = res / "drawable"
    drawable.mkdir(parents=True, exist_ok=True)
    foreground = render(concept_d, 432, mono=CREAM, tile_on=False)
    foreground.save(drawable / "ic_launcher_foreground.png", optimize=True)
    values = res / "values"
    write(
        values / "colors.xml",
        '<?xml version="1.0" encoding="utf-8"?>\n'
        f'<resources><color name="ic_launcher_background">{FOREST}</color></resources>\n',
    )
    adaptive = res / "mipmap-anydpi-v26"
    adaptive.mkdir(parents=True, exist_ok=True)
    xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">'
        '<background android:drawable="@color/ic_launcher_background"/>'
        '<foreground android:drawable="@drawable/ic_launcher_foreground"/>'
        '</adaptive-icon>\n'
    )
    write(adaptive / "ic_launcher.xml", xml)
    write(adaptive / "ic_launcher_round.xml", xml)

    platform = BRAND / "platform" / "android"
    platform.mkdir(parents=True, exist_ok=True)
    foreground.save(platform / "justnumbers-adaptive-foreground.png", optimize=True)
    write(
        platform / "justnumbers-adaptive-background.svg",
        svg_doc(f'<rect width="1024" height="1024" fill="{FOREST}"/>'),
    )


def ios_assets():
    appicons = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    manifest = json.loads((appicons / "Contents.json").read_text(encoding="utf-8"))
    for item in manifest["images"]:
        filename = item.get("filename")
        if not filename:
            continue
        points = float(item["size"].split("x")[0])
        scale = int(item["scale"].rstrip("x"))
        pixels = round(points * scale)
        render(concept_d, pixels, small=pixels <= 32, square=True).convert("RGB").save(
            appicons / filename, optimize=True
        )


def launch_assets():
    res = ROOT / "android" / "app" / "src" / "main" / "res"
    launch_mark = render(concept_d, 192, mono=CREAM, tile_on=False)
    launch_mark.save(res / "drawable" / "launch_mark.png", optimize=True)
    xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<layer-list xmlns:android="http://schemas.android.com/apk/res/android">'
        '<item android:drawable="@color/ic_launcher_background"/>'
        '<item><bitmap android:gravity="center" android:src="@drawable/launch_mark"/></item>'
        '</layer-list>\n'
    )
    write(res / "drawable" / "launch_background.xml", xml)
    write(res / "drawable-v21" / "launch_background.xml", xml)

    launch_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    for suffix, scale in (("", 1), ("@2x", 2), ("@3x", 3)):
        canvas = Image.new("RGBA", (168 * scale, 185 * scale), (0, 0, 0, 0))
        mark = render(concept_d, 112 * scale, mono=CREAM, tile_on=False)
        canvas.alpha_composite(
            mark,
            ((canvas.width - mark.width) // 2, (canvas.height - mark.height) // 2),
        )
        canvas.save(launch_dir / f"LaunchImage{suffix}.png", optimize=True)

def production():
    production_svgs()
    production_pngs()
    windows_ico()
    android_assets()
    ios_assets()
    launch_assets()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--concepts", action="store_true")
    parser.add_argument("--production", action="store_true")
    args = parser.parse_args()
    if args.concepts:
        concepts()
    if args.production:
        production()
    if not args.concepts and not args.production:
        parser.error("Choose --concepts or --production")


if __name__ == "__main__":
    main()

