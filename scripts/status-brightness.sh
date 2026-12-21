#!/usr/bin/env bash
# Módulo da barra tmux: brilho do backlight. Read-only e com timeout.
set -uo pipefail

brightnessctl_bin=${TFMA_BRIGHTNESSCTL:-brightnessctl}
timeout_sec=${TFMA_STATUS_TIMEOUT:-2}

usage() {
    cat <<'EOF'
Uso: status-brightness.sh

Lê o percentual do primeiro dispositivo de classe backlight via
'brightnessctl -m' com timeout. Imprime glyph de sol + percentual.
Read-only, seguro dentro de #(...) no tmux.

Variáveis para teste: TFMA_BRIGHTNESSCTL, TFMA_STATUS_TIMEOUT.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) printf 'Erro: status-brightness.sh não aceita argumentos.\n' >&2; exit 1 ;;
esac

glyph_sun=$(printf '\uf185')  # 

if ! command -v "$brightnessctl_bin" >/dev/null 2>&1; then
    printf '%s ?\n' "$glyph_sun"
    exit 0
fi

raw=$(timeout "$timeout_sec" "$brightnessctl_bin" -m 2>/dev/null) || raw=""
percent=$(printf '%s\n' "$raw" | awk -F, '$2 == "backlight" { sub(/%$/, "", $4); if ($4 ~ /^[0-9]+$/) { print $4; exit } }')
if [[ ! "$percent" =~ ^[0-9]+$ ]]; then
    printf '%s ?\n' "$glyph_sun"
    exit 0
fi

printf '%s %d%%\n' "$glyph_sun" "$percent"
