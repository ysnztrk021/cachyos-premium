
from pathlib import Path
import xml.etree.ElementTree as ET
import shutil
import re

ROOT = Path(__file__).resolve().parent
THEME = ROOT / "plasma-style" / "CachyOSPremium"
BACKUP = ROOT / "original-assets" / "tasks"

SVG = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG)

# Design configuration
STATES = {
    "normal": {
        "color": "#C4B5FD",
        "background": 0.0,
        "indicator": 0.65,
    },
    "focus": {
        "color": "#8B5CF6",
        "background": 0.0,
        "indicator": 1.0,
    },
    "hover": {
        "color": "#C4B5FD",
        "background": 0.10,
        "indicator": 0.80,
    },
    "minimized": {
        "color": "#A9B1C6",
        "background": 0.0,
        "indicator": 0.35,
    },
    "attention": {
        "color": "#FB923C",
        "background": 0.08,
        "indicator": 1.0,
    },
}

INDICATOR_SIDE = {
    "south": "bottom",
    "north": "top",
    "west": "left",
    "east": "right",
}

PATTERN = re.compile(
    r"(?:(north|west|east)-)?"
    r"(normal|focus|hover|minimized|attention)-"
    r"(center|top|bottom|left|right|"
    r"topleft|topright|bottomleft|bottomright)"
)

files = sorted(THEME.rglob("tasks.svg"))

if not files:
    raise RuntimeError("No tasks.svg found")

for file in files:

    relative = file.relative_to(THEME)
    backup = BACKUP / relative

    backup.parent.mkdir(
        parents=True, exist_ok=True
    )

    if not backup.exists():
        shutil.copy2(file, backup)

    tree = ET.parse(backup)
    root = tree.getroot()

    modified = 0

    for element in root:

        element_id = element.get("id", "")
        match = PATTERN.fullmatch(element_id)

        if not match:
            continue

        orientation, state, part = match.groups()
        orientation = orientation or "south"

        config = STATES[state]
        color = config["color"]

        if part == INDICATOR_SIDE[orientation]:
            opacity = config["indicator"]
        else:
            opacity = config["background"]

        element.set("opacity", str(opacity))
        element.attrib.pop("class", None)

        # Preserve native SVG geometry
        for child in element.iter():

            child.attrib.pop("class", None)

            if child.get("fill") == "none":
                continue

            if child.tag.split("}")[-1] in (
                "path", "rect", "circle"
            ):
                child.set("fill", color)

        modified += 1

    if modified == 0:
        raise RuntimeError(
            f"No recognized task states: {file}"
        )

    ET.indent(tree, space="    ")

    tree.write(
        file,
        encoding="utf-8",
        xml_declaration=True
    )

    print(f"Generated: {relative}")
    print(f"Modified elements: {modified}")

print()
print("CachyOS Premium task style generated.")
print(f"Backups: {BACKUP}")
