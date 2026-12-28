#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ID="steam-achievements"
DEST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sekaipop/plugins/${PLUGIN_ID}"
SECRET_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/steam-achievements"
SECRET_FILE="${SECRET_DIR}/api_key"

# Si existía un symlink roto o antiguo, lo quitamos antes de sincronizar
if [ -L "$DEST_DIR" ]; then
    rm -f "$DEST_DIR"
fi

mkdir -p "$DEST_DIR"

if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete \
        --exclude '.git/' \
        --exclude '.gitignore' \
        --exclude 'install.sh' \
        --exclude 'api_key' \
        "$SRC_DIR/" "$DEST_DIR/"
else
    rm -rf "${DEST_DIR:?}"/*
    cp -a "$SRC_DIR"/. "$DEST_DIR/"
    rm -rf "$DEST_DIR/.git" "$DEST_DIR/install.sh" "$DEST_DIR/api_key" 2>/dev/null || true
fi

# Opcional: guardar API key si se pasa como primer argumento (sin comillas)
if [ "${1:-}" != "" ]; then
    mkdir -p "$SECRET_DIR"
    printf '%s' "$1" > "$SECRET_FILE"
    chmod 600 "$SECRET_FILE"
fi

# Recargar y mostrar estado del plugin
if command -v qs >/dev/null 2>&1; then
    qs -c sekaipop ipc call plugins reload || true
    qs -c sekaipop ipc call plugins list || true
fi

echo "Instalado en: $DEST_DIR"
