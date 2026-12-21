#!/usr/bin/env bash
# Instala logout e shutdown em /usr/local/bin — ~/.local/bin não está no PATH.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
target_dir=${TFMA_BIN_DIR:-/usr/local/bin}

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: install-commands.sh

Instala 'logout' e 'shutdown' com modo 755 em /usr/local/bin
(ou TFMA_BIN_DIR, para testar em outro diretório).
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

install_cmd=(install -m 755)
if (( EUID != 0 )); then
    command -v sudo >/dev/null || die "sudo não encontrado para escrever em $target_dir."
    install_cmd=(sudo install -m 755)
fi

for command_name in logout shutdown; do
    source="$repo/scripts/$command_name"
    [[ -f "$source" ]] || die "script não encontrado: $source"
    "${install_cmd[@]}" -- "$source" "$target_dir/$command_name"
    log "Instalado: $target_dir/$command_name"
done

case ":$PATH:" in
    *:"$target_dir":*) ;;
    *) warn "$target_dir não está no PATH desta sessão." ;;
esac
warn "em bash login, o builtin 'logout' tem prioridade: use 'command logout' ou /usr/local/bin/logout"
