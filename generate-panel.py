
from pathlib import Path
import xml.etree.ElementTree as ET
import shutil

ROOT = Path(__file__).resolve().parent
THEME = ROOT / "plasma-style" / "CachyOSPremium"
BACKUP = ROOT / "original-assets" / "panels"

# ==========================================
# PREMIUM DESIGN CONFIGURATION
# ==========================================

RADIUS = 14
BACKGROUND = "#12192B"
BORDER = "#A99DDD"
BORDER_OPACITY = 0.35
BORDER_WIDTH = 1

SHADOW_SIZE = 8
SHADOW_OPACITY = 0.20
MARGIN = 4
CENTER_SIZE = 32

VARIANTS = {
    "widgets": 0.85,
    "translucent/widgets": 0.80,
    "opaque/widgets": 1.00,
    "solid/widgets": 1.00,
}

SVG = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG)


def add(parent, tag, **attrs):
    return ET.SubElement(
        parent,
        f"{{{SVG}}}{tag}",
        {
            k.replace("_", "-"): str(v)
            for k, v in attrs.items()
        }
    )


def rect(parent, x, y, w, h, **attrs):
    return add(
        parent, "rect",
        x=x, y=y,
        width=w, height=h,
        **attrs
    )


def path(parent, d, **attrs):
    return add(parent, "path", d=d, **attrs)


def group(parent, name, x, y):
    return add(
        parent, "g",
        id=name,
        transform=f"translate({x},{y})"
    )


def frame(root, prefix, ox, oy, radius,
          color, opacity, border=False):

    r = radius
    c = CENTER_SIZE
    p = prefix

    # Center
    g = group(root, p + "center", ox+r, oy+r)
    rect(g, 0, 0, c, c,
         fill=color, fill_opacity=opacity)

    # Straight edges
    edges = {
        "top": (ox+r, oy, c, r),
        "bottom": (ox+r, oy+r+c, c, r),
        "left": (ox, oy+r, r, c),
        "right": (ox+r+c, oy+r, r, c),
    }

    for name, (x, y, w, h) in edges.items():
        g = group(root, p+name, x, y)

        rect(g, 0, 0, w, h,
             fill=color, fill_opacity=opacity)

        if border:
            b = BORDER_WIDTH

            positions = {
                "top": (0, 0, w, b),
                "bottom": (0, h-b, w, b),
                "left": (0, 0, b, h),
                "right": (w-b, 0, b, h),
            }

            rect(
                g, *positions[name],
                fill=BORDER,
                fill_opacity=BORDER_OPACITY
            )

    # Rounded corners
    corners = {
        "topleft": (
            ox, oy,
            f"M 0 {r} A {r} {r} 0 0 1 {r} 0",
            f"L {r} {r} Z"
        ),
        "topright": (
            ox+r+c, oy,
            f"M 0 0 A {r} {r} 0 0 1 {r} {r}",
            f"L 0 {r} Z"
        ),
        "bottomleft": (
            ox, oy+r+c,
            f"M 0 0 A {r} {r} 0 0 0 {r} {r}",
            f"L {r} 0 Z"
        ),
        "bottomright": (
            ox+r+c, oy+r+c,
            f"M {r} 0 A {r} {r} 0 0 1 0 {r}",
            "L 0 0 Z"
        ),
    }

    for name, (x, y, arc, close) in corners.items():
        g = group(root, p+name, x, y)

        path(
            g, f"{arc} {close}",
            fill=color,
            fill_opacity=opacity
        )

        if border:
            path(
                g, arc,
                fill="none",
                stroke=BORDER,
                stroke_width=BORDER_WIDTH,
                stroke_opacity=BORDER_OPACITY
            )


def margins(root, prefix="", size=MARGIN):

    for side in ("top", "bottom", "left", "right"):
        horizontal = side in ("top", "bottom")

        rect(
            root, 0, 0,
            1 if horizontal else size,
            size if horizontal else 1,
            id=f"{prefix}hint-{side}-margin",
            fill="#ff00ff"
        )


def generate(opacity):

    root = ET.Element(
        f"{{{SVG}}}svg",
        {
            "width": "320",
            "height": "120",
            "viewBox": "0 0 320 120",
            "version": "1.1",
        }
    )

    defs = add(root, "defs")

    gradient = add(
        defs, "radialGradient",
        id="soft-shadow"
    )

    add(gradient, "stop", offset="0%",
        stop_color="#000000",
        stop_opacity=SHADOW_OPACITY)

    add(gradient, "stop", offset="100%",
        stop_color="#000000",
        stop_opacity="0")

    # Visible panel
    frame(
        root, "", 10, 10,
        RADIUS, BACKGROUND,
        opacity, border=True
    )

    # Blur mask
    frame(
        root, "mask-", 100, 10,
        RADIUS, "#000000", 1
    )

    # Soft shadow frame
    frame(
        root, "shadow-", 200, 10,
        RADIUS + SHADOW_SIZE,
        "url(#soft-shadow)", 1
    )

    margins(root)
    margins(root, "mask-")
    margins(root, "shadow-", SHADOW_SIZE)
    margins(root, "thick-")

    # Opaque center fallback
    rect(
        root, 10, 100,
        CENTER_SIZE, 16,
        id="thick-center",
        fill=BACKGROUND
    )

    return ET.ElementTree(root)


for directory, opacity in VARIANTS.items():

    relative = Path(directory) / "panel-background.svg"
    target = THEME / relative
    backup = BACKUP / relative

    if not target.is_file():
        raise FileNotFoundError(target)

    backup.parent.mkdir(
        parents=True, exist_ok=True
    )

    if not backup.exists():
        shutil.copy2(target, backup)

    tree = generate(opacity)
    ET.indent(tree, space="    ")

    tree.write(
        target,
        encoding="utf-8",
        xml_declaration=True
    )

    print(f"Generated: {relative}")

print()
print("CachyOS Premium panels generated.")
print(f"Corner radius: {RADIUS}px")
print(f"Original resources: {BACKUP}")
