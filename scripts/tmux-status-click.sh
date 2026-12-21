#!/usr/bin/env bash
# Ações dos módulos clicáveis da barra do tmux.
# Recebe: <mouse_status_range> <client_name>
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
range=${1:-}
client=${2:-}
tmux_bin=${TFMA_TMUX_BIN:-tmux}
brightnessctl_bin=${TFMA_BRIGHTNESSCTL:-brightnessctl}
if [[ -n "${TFMA_SHUTDOWN_BIN:-}" ]]; then
    shutdown_bin=$TFMA_SHUTDOWN_BIN
elif [[ -x /usr/local/bin/shutdown ]]; then
    shutdown_bin=/usr/local/bin/shutdown
else
    shutdown_bin="$script_dir/shutdown"
fi

tmux_args=()
if [[ -n "${TFMA_TMUX_SOCKET:-}" ]]; then
    tmux_args=(-L "$TFMA_TMUX_SOCKET")
fi

tmux() {
    # 'command' evita que o bash resolva o nome 'tmux' de volta para esta
    # própria função quando o caminho não é absoluto (recursão infinita/SIGSEGV).
    command "$tmux_bin" "${tmux_args[@]}" "$@"
}

client_args=()
if [[ -n "$client" ]]; then
    client_args=(-c "$client")
fi

open_popup() {
    local tool=$1 title=$2
    if ! command -v "$tool" >/dev/null 2>&1; then
        tmux display-message "${client_args[@]}" "Módulo indisponível: $tool não está instalado" 2>/dev/null || true
        return 0
    fi
    tmux display-popup "${client_args[@]}" -E -w 85% -h 85% -T "$title" "$tool"
}

case "$range" in
    network)
        open_popup nmtui " Rede — nmtui "
        ;;
    bluetooth)
        open_popup bluetui " Bluetooth — bluetui "
        ;;
    volume)
        open_popup pulsemixer " Áudio — pulsemixer "
        ;;
    battery)
        open_popup btop " Sistema / bateria — btop "
        ;;
    brightness)
        tmux display-menu "${client_args[@]}" -T "#[align=centre] Brilho " -x C -y C \
            "10%" 1 "run-shell -b '$brightnessctl_bin set 10%'" \
            "25%" 2 "run-shell -b '$brightnessctl_bin set 25%'" \
            "50%" 5 "run-shell -b '$brightnessctl_bin set 50%'" \
            "75%" 7 "run-shell -b '$brightnessctl_bin set 75%'" \
            "100%" 0 "run-shell -b '$brightnessctl_bin set 100%'" \
            "" \
            "Diminuir 5%" h "run-shell -b '$brightnessctl_bin set 5%-'" \
            "Aumentar 5%" l "run-shell -b '$brightnessctl_bin set 5%+'"
        ;;
    shutdown)
        tmux run-shell -b "$shutdown_bin --yes"
        ;;
    *)
        exit 0
        ;;
esac
