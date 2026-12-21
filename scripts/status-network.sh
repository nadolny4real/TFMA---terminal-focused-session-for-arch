#!/usr/bin/env bash
# Módulo da barra tmux: rede. Read-only e com timeout para nunca bloquear.
set -uo pipefail

nmcli_bin=${TFMA_NMCLI:-nmcli}
timeout_sec=${TFMA_STATUS_TIMEOUT:-2}

usage() {
    cat <<'EOF'
Uso: status-network.sh

Lê 'nmcli -t -f TYPE,STATE,CONNECTION device status' com timeout.
Prioriza Wi-Fi conectado (mostra o SSID), depois ethernet; sem conexão
imprime "off". Read-only, seguro dentro de #(...) no tmux.

Variáveis para teste: TFMA_NMCLI, TFMA_STATUS_TIMEOUT.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) printf 'Erro: status-network.sh não aceita argumentos.\n' >&2; exit 1 ;;
esac

glyph_wifi=$(printf '\uf1eb')   # 
glyph_wired=$(printf '\uf0c1')  # 

if ! command -v "$nmcli_bin" >/dev/null 2>&1; then
    printf '%s ?\n' "$glyph_wifi"
    exit 0
fi

status=$(timeout "$timeout_sec" "$nmcli_bin" -t -f TYPE,STATE,CONNECTION device status 2>/dev/null) || status=""

ssid=$(printf '%s\n' "$status" | awk -F: '$1 == "wifi" && $2 ~ /^connected/ && $3 != "" { print $3; exit }')
if [[ -n "$ssid" ]]; then
    printf '%s %.18s\n' "$glyph_wifi" "$ssid"
    exit 0
fi

if printf '%s\n' "$status" | awk -F: '$1 == "ethernet" && $2 ~ /^connected/ { found = 1; exit } END { exit !found }'; then
    printf '%s eth\n' "$glyph_wired"
    exit 0
fi

if printf '%s\n' "$status" | awk -F: '$1 == "wifi" && $2 ~ /^connected/ { found = 1; exit } END { exit !found }'; then
    printf '%s wifi\n' "$glyph_wifi"
    exit 0
fi

printf '%s off\n' "$glyph_wifi"
