#!/usr/bin/env bash
# Implanta dotfiles/tmux/tmux.conf em ~/.tmux.conf, com backup e validação.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_config="$repo/dotfiles/tmux/tmux.conf"
target=${TFMA_TMUX_TARGET:-$HOME/.tmux.conf}
scripts_path="$repo/scripts"

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-tmux.sh

Implanta a config versionada em ~/.tmux.conf (ou TFMA_TMUX_TARGET),
faz backup do destino e valida com um servidor tmux isolado (-L tfma-check).
O token __TFMA_SCRIPTS__ é substituído pelo caminho absoluto dos scripts.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -r "$source_config" ]] || die "config não encontrada: $source_config"
command -v install >/dev/null || die "install não encontrado."

tmp=$(mktemp /tmp/opencode/tfma-tmux.XXXXXX)
trap 'rm -f -- "$tmp"' EXIT

# Expansão de parâmetro evita escapar barras do caminho (sed precisaria de delimiter).
content=$(<"$source_config")
rendered=${content//__TFMA_SCRIPTS__/$scripts_path}
printf '%s\n' "$rendered" > "$tmp"

if grep -q '__TFMA_SCRIPTS__' "$tmp"; then
    die "falha ao resolver o caminho dos scripts no arquivo gerado."
fi

if command -v tmux >/dev/null 2>&1; then
    if tmux -L tfma-check -f "$tmp" new-session -d -s check >/dev/null 2>&1; then
        tmux -L tfma-check kill-server >/dev/null 2>&1 || true
        log "config validada com tmux $(tmux -V | awk '{ print $2 }')"
    else
        tmux -L tfma-check kill-server >/dev/null 2>&1 || true
        die "tmux rejeitou a config. Diagnóstico: tmux -L tfma-check -f $tmp new-session -d -s check"
    fi
else
    warn "tmux não instalado: valide depois com 'tmux source-file $target'"
fi

if [[ -e "$target" ]]; then
    backup="$target.$(date +%Y%m%d%H%M%S).bak"
    cp -p -- "$target" "$backup"
    log "backup: $backup"
fi

install -m 644 -- "$tmp" "$target"
log "instalado: $target"
log "aplique sem reiniciar com: tmux source-file $target"
