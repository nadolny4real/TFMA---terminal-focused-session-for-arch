#!/usr/bin/env bash
# Super+N no tmux: seleciona a janela N ou cria essa janela se não existir.
set -uo pipefail

index=${1:-}
if [[ ! "$index" =~ ^[1-9]$ ]]; then
    printf 'Uso: tmux-switch-window.sh 1..9\n' >&2
    exit 2
fi

tmux_bin=${TFMA_TMUX_BIN:-tmux}
tmux_args=()
if [[ -n "${TFMA_TMUX_SOCKET:-}" ]]; then
    tmux_args=(-L "$TFMA_TMUX_SOCKET")
fi

if "$tmux_bin" "${tmux_args[@]}" select-window -t ":=$index" 2>/dev/null; then
    exit 0
fi

if "$tmux_bin" "${tmux_args[@]}" new-window -t "$index" >/dev/null 2>&1; then
    exit 0
fi

# Fallback: a janela pode ter sido criada por outra ação entre os comandos.
"$tmux_bin" "${tmux_args[@]}" select-window -t ":=$index" 2>/dev/null || exit 1
