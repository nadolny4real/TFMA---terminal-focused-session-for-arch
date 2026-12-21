#!/usr/bin/env bash
# Módulo da barra tmux: Bluetooth. Read-only e com timeout para nunca bloquear.
set -uo pipefail

bluetoothctl_bin=${TFMA_BLUETOOTHCTL:-bluetoothctl}
timeout_sec=${TFMA_STATUS_TIMEOUT:-2}

usage() {
    cat <<'EOF'
Uso: status-bluetooth.sh

Lê o estado do controlador via 'bluetoothctl show' e conta dispositivos
conectados com 'bluetoothctl devices Connected', ambos com timeout.
Sem controlador imprime "off". Read-only, seguro dentro de #(...) no tmux.

Variáveis para teste: TFMA_BLUETOOTHCTL, TFMA_STATUS_TIMEOUT.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) printf 'Erro: status-bluetooth.sh não aceita argumentos.\n' >&2; exit 1 ;;
esac

glyph_bt=$(printf '\uf294')  # 

if ! command -v "$bluetoothctl_bin" >/dev/null 2>&1; then
    printf '%s ?\n' "$glyph_bt"
    exit 0
fi

show=$(timeout "$timeout_sec" "$bluetoothctl_bin" show 2>/dev/null) || show=""
powered=$(printf '%s\n' "$show" | awk '/^[[:space:]]*Powered:/ { print $2; exit }')
if [[ "$powered" != yes ]]; then
    printf '%s off\n' "$glyph_bt"
    exit 0
fi

connected=$(timeout "$timeout_sec" "$bluetoothctl_bin" devices Connected 2>/dev/null) || connected=""
count=$(printf '%s\n' "$connected" | awk 'NF >= 2 { n++ } END { print n + 0 }')

if (( count > 0 )); then
    printf '%s on %d\n' "$glyph_bt" "$count"
else
    printf '%s on\n' "$glyph_bt"
fi
