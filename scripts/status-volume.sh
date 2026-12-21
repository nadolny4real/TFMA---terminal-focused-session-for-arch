#!/usr/bin/env bash
# Módulo da barra tmux: volume do sink padrão. Read-only e com timeout.
set -uo pipefail

wpctl_bin=${TFMA_WPCTL:-wpctl}
timeout_sec=${TFMA_STATUS_TIMEOUT:-2}

usage() {
    cat <<'EOF'
Uso: status-volume.sh

Lê o volume e o mudo do sink padrão via 'wpctl get-volume' com timeout.
Imprime glyph (mudo/baixo/alto) + percentual. Read-only, seguro dentro de
#(...) no tmux.

Variáveis para teste: TFMA_WPCTL, TFMA_STATUS_TIMEOUT.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) printf 'Erro: status-volume.sh não aceita argumentos.\n' >&2; exit 1 ;;
esac

glyph_mute=$(printf '\uf026')  # 
glyph_low=$(printf '\uf027')   # 
glyph_high=$(printf '\uf028')  # 

if ! command -v "$wpctl_bin" >/dev/null 2>&1; then
    printf '%s ?\n' "$glyph_high"
    exit 0
fi

raw=$(timeout "$timeout_sec" "$wpctl_bin" get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null) || raw=""
vol=$(printf '%s\n' "$raw" | awk '/^Volume:/ { print $2; exit }')
if [[ ! "$vol" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
    printf '%s ?\n' "$glyph_high"
    exit 0
fi

percent=$(awk -v v="$vol" 'BEGIN { printf "%d", v * 100 + 0.5 }')
if printf '%s\n' "$raw" | grep -Fq '[MUTED]'; then
    glyph=$glyph_mute
elif (( percent < 50 )); then
    glyph=$glyph_low
else
    glyph=$glyph_high
fi

printf '%s %d%%\n' "$glyph" "$percent"
