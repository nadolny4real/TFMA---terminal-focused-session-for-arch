#!/usr/bin/env bash
# Ciclo de vida das janelas "vazias" do tmux.
#   new <window_id>   marca a janela recém-criada como virgem (sem comando)
#   used <pane_id>    marca a janela do painel como usada
#   reap <session_id> fecha janelas virgens inativas de um único painel
set -uo pipefail

usage() {
    cat <<'EOF'
Uso: tmux-empty-window.sh new <window_id>
       tmux-empty-window.sh used <pane_id>
       tmux-empty-window.sh reap <session_id>

Variável para teste: TFMA_TMUX_SOCKET (usa tmux -L).
EOF
}

action=${1:-}
target=${2:-}
case "$action" in
    -h|--help) usage; exit 0 ;;
    new|used|reap) ;;
    *) usage >&2; exit 2 ;;
esac
[[ -n "$target" ]] || exit 0

tmux_bin=${TFMA_TMUX_BIN:-tmux}
tmux_args=()
if [[ -n "${TFMA_TMUX_SOCKET:-}" ]]; then
    tmux_args=(-L "$TFMA_TMUX_SOCKET")
fi

tmux() {
    command "$tmux_bin" "${tmux_args[@]}" "$@"
}

case "$action" in
    new)
        tmux set-option -w -t "$target" @tfma_virgin 1 2>/dev/null || true
        ;;
    used)
        win=$(tmux display-message -p -t "$target" '#{window_id}' 2>/dev/null) || exit 0
        [[ -n "$win" ]] || exit 0
        tmux set-option -w -t "$win" @tfma_virgin 0 2>/dev/null || true
        ;;
    reap)
        windows=$(tmux list-windows -t "$target" \
            -F '#{window_id}|#{window_active}|#{window_panes}|#{@tfma_virgin}' 2>/dev/null) || exit 0
        while IFS='|' read -r win active panes virgin; do
            [[ -n "$win" ]] || continue
            # Só fecha janela inativa, ainda virgem e com um único painel.
            # Janela dividida ou com comando executado permanece aberta.
            [[ "$virgin" == "1" && "$active" == "0" && "$panes" == "1" ]] || continue
            tmux kill-window -t "$win" 2>/dev/null || true
        done <<< "$windows"
        ;;
esac
