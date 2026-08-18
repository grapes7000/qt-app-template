#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV="$ROOT/.venv"

python3 -m venv "$VENV"
"$VENV/bin/python" -m pip install --upgrade pip
"$VENV/bin/pip" install -r "$ROOT/requirements.txt"

mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/qt-app-template" <<EOF
#!/usr/bin/env bash
exec "$VENV/bin/python" "$ROOT/app.py" "\$@"
EOF
chmod +x "$HOME/.local/bin/qt-app-template"

printf '\nInstalled. Launch with:\n  qt-app-template\n\n'
