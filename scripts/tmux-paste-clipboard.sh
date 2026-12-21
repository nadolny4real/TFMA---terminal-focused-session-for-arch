#!/usr/bin/env bash
# Cola o clipboard do Wayland (ou X11 como fallback) no painel alvo do tmux.
# Chamado pelo binding root Ctrl+V de ~/.tmux.conf; o clipboard é enviado com
# bracketed paste (-p) para não disparar autocomplete/execução no shell.
set -uo pipefail

pane=${1:-}
timeout_sec=${TFMA_CLIPBOARD_TIMEOUT:-2}
tmux_bin=${TFMA_TMUX_BIN:-tmux}
tmux_args=()
if [[ -n "${TFMA_TMUX_SOCKET:-}" ]]; then
    tmux_args=(-L "$TFMA_TMUX_SOCKET")
fi

tmux() {
    command "$tmux_bin" "${tmux_args[@]}" "$@"
}

tmp=$(mktemp "${TMPDIR:-/tmp}/tfma-paste.XXXXXX") || exit 0
trap 'rm -f -- "$tmp"' EXIT

clipboard_ok=0
if command -v wl-paste >/dev/null 2>&1; then
    if timeout "$timeout_sec" wl-paste --no-newline >"$tmp" 2>/dev/null; then
        clipboard_ok=1
    fi
fi
if (( clipboard_ok == 0 )) && command -v xclip >/dev/null 2>&1; then
    if timeout "$timeout_sec" xclip -selection clipboard -o >"$tmp" 2>/dev/null; then
        clipboard_ok=1
    fi
fi

(( clipboard_ok == 1 )) || exit 0
[[ -s "$tmp" ]] || exit 0

# Buffer nomeado para não sobrescrever o buffer de cópia do próprio tmux.
if ! tmux load-buffer -b tfma-paste -- "$tmp" 2>/dev/null; then
    exit 0
fi

target_args=()
if [[ -n "$pane" ]]; then
    target_args=(-t "$pane")
fi
tmux paste-buffer -p -b tfma-paste "${target_args[@]}" 2>/dev/null || true
tmux delete-buffer -b tfma-paste 2>/dev/null || true
