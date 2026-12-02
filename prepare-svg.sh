
#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="$ROOT/plasma-style/CachyOSPremium"

find "$THEME" -type f -name '*.svgz' -print0 |
while IFS= read -r -d '' file; do
    target="${file%.svgz}.svg"

    if [[ -e "$target" ]]; then
        echo "Skipped: $target already exists"
        continue
    fi

    gzip -dc "$file" > "$target.tmp"

    mv "$target.tmp" "$target"
    rm "$file"

    echo "Converted: ${target#$THEME/}"
done

echo "SVG preparation completed."
