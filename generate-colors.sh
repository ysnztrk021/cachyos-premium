
#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILE="$ROOT/color-schemes/CachyOSPremium.colors"

mkdir -p "$ROOT/color-schemes"

cp /usr/share/color-schemes/BreezeDark.colors "$FILE"

# Remove inherited translated theme names
sed -i '/^Name\[/d' "$FILE"

write() {
    kwriteconfig6 --file "$FILE" \
        --group "$1" --key "$2" "$3"
}

write General Name "CachyOS Premium"
write General ColorScheme "CachyOSPremium"

# Main colors
ABYSS="10,16,32"
MIDNIGHT="18,25,43"
GLASS="26,34,56"
VIOLET="139,92,246"
CYAN="76,201,240"
LAVENDER="196,181,253"
PEARL="234,234,242"
SILVER="169,177,198"

# Shared properties
for GROUP in View Window Button Selection Tooltip Complementary Header
do
    GROUP="Colors:$GROUP"

    write "$GROUP" ForegroundNormal "$PEARL"
    write "$GROUP" ForegroundInactive "$SILVER"
    write "$GROUP" ForegroundActive "$LAVENDER"
    write "$GROUP" ForegroundLink "$CYAN"
    write "$GROUP" ForegroundVisited "$LAVENDER"
    write "$GROUP" DecorationFocus "$VIOLET"
    write "$GROUP" DecorationHover "$LAVENDER"
done

# File explorer and content
write Colors:View BackgroundNormal "$ABYSS"
write Colors:View BackgroundAlternate "$MIDNIGHT"

# Windows
write Colors:Window BackgroundNormal "$MIDNIGHT"
write Colors:Window BackgroundAlternate "$GLASS"

# Buttons
write Colors:Button BackgroundNormal "$GLASS"
write Colors:Button BackgroundAlternate "$MIDNIGHT"

# Selection
write Colors:Selection BackgroundNormal "$VIOLET"
write Colors:Selection BackgroundAlternate "109,65,215"
write Colors:Selection ForegroundNormal "255,255,255"
write Colors:Selection ForegroundInactive "234,234,242"

# Tooltips
write Colors:Tooltip BackgroundNormal "$MIDNIGHT"
write Colors:Tooltip BackgroundAlternate "$GLASS"

# Complementary surfaces
write Colors:Complementary BackgroundNormal "$ABYSS"
write Colors:Complementary BackgroundAlternate "$MIDNIGHT"

# Application headers
write Colors:Header BackgroundNormal "$MIDNIGHT"
write Colors:Header BackgroundAlternate "$GLASS"

# Window manager
write WM activeBackground "$MIDNIGHT"
write WM activeForeground "$PEARL"
write WM inactiveBackground "$ABYSS"
write WM inactiveForeground "$SILVER"
write WM activeBlend "$VIOLET"
write WM inactiveBlend "$GLASS"

echo "CachyOS Premium: color scheme generated."
