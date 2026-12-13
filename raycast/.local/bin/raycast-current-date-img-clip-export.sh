src="$HOME/Library/Caches/com.raycast.macos"
dest="$HOME/Downloads/Clipboard-$(date +%Y-%m-%d)"

mkdir -p "$dest"

find "$src" -type f \
  -newermt "$(date +%Y-%m-%d) 00:00:00" \
  \( -iname "*.png" -o -iname "*.jpg" \
  -o -iname "*.jpeg" -o -iname "*.tiff" \
  -o -iname "*.heic" -o -iname "*.webp" \) \
  -exec cp -n {} "$dest/" \;

open "$dest"
