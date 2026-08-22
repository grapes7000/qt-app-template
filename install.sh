#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV="$ROOT/.venv"

python3 -m venv "$VENV"
"$VENV/bin/python" -m pip install --upgrade pip
"$VENV/bin/pip" install -r "$ROOT/requirements.txt"

mkdir -p "$ROOT/wallpapers" "$HOME/.local/bin"
cat > "$HOME/.local/bin/wallpaper-switcher" <<EOF
#!/usr/bin/env bash
exec "$VENV/bin/python" "$ROOT/app.py" "\$@"
EOF
chmod +x "$HOME/.local/bin/wallpaper-switcher"

printf '\nInstalled. Add images to:\n  %s/wallpapers\n\nLaunch with:\n  wallpaper-switcher\n\n' "$ROOT"
