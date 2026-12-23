#!/usr/bin/env bash
# Super+Shift+N no tmux: troca a janela (workspace) atual com a janela N.
# Ao final a janela atual fica no índice N e permanece selecionada.
# Uso: tmux-swap-window.sh N [pane_id]
set -uo pipefail

index=${1:-}
pane=${2:-${TMUX_PANE:-}}
if [[ ! "$index" =~ ^[1-9]$ ]]; then
    printf 'Uso: tmux-swap-window.sh 1..9 [pane_id]\n' >&2
    exit 2
fi

tmux_bin=${TFMA_TMUX_BIN:-tmux}
tmux_args=()
if [[ -n "${TFMA_TMUX_SOCKET:-}" ]]; then
    tmux_args=(-L "$TFMA_TMUX_SOCKET")
fi

if [[ -z "$pane" ]]; then
    printf 'pane de origem ausente: passe #{pane_id} no binding do tmux.\n' >&2
    exit 1
fi

current_id=$("$tmux_bin" "${tmux_args[@]}" display-message -p -t "$pane" '#{window_id}' 2>/dev/null) || exit 1
current_index=$("$tmux_bin" "${tmux_args[@]}" display-message -p -t "$pane" '#{window_index}' 2>/dev/null) || exit 1

# Já está na aba alvo: nada a trocar.
if [[ "$current_index" == "$index" ]]; then
    exit 0
fi

# Se a aba N não existe, não cria uma aba vazia só para trocar.
# display-message com alvo inexistente cai na janela atual, por isso conferimos
# a lista de índices da sessão explicitamente.
if ! "$tmux_bin" "${tmux_args[@]}" list-windows -t "$pane" -F '#I' 2>/dev/null | grep -qx "$index"; then
    "$tmux_bin" "${tmux_args[@]}" display-message "Aba $index nao existe" >/dev/null 2>&1 || true
    exit 0
fi

# -d mantém o foco na janela que estava ativa (agora no índice N).
"$tmux_bin" "${tmux_args[@]}" swap-window -d -s "$current_id" -t ":=$index" >/dev/null 2>&1
