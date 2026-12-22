#!/usr/bin/env bash
# Implanta dotfiles/fish/tfma.fish em ~/.config/fish/conf.d/tfma.fish e
# dotfiles/fish/functions/buscar.fish em ~/.config/fish/functions/buscar.fish.
# São arquivos próprios do TFMA: nunca sobrescreve conf.d/rice-arch.fish do dotctl.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_config="$repo/dotfiles/fish/tfma.fish"
source_function="$repo/dotfiles/fish/functions/buscar.fish"
xdg_config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target=${TFMA_FISH_TARGET:-$xdg_config_home/fish/conf.d/tfma.fish}
function_target=${TFMA_FISH_FUNCTION_TARGET:-$xdg_config_home/fish/functions/buscar.fish}

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-fish.sh

Implanta dotfiles/fish/tfma.fish em ~/.config/fish/conf.d/tfma.fish
(TFMA_FISH_TARGET permite outro destino para testes) e
dotfiles/fish/functions/buscar.fish em ~/.config/fish/functions/buscar.fish
(TFMA_FISH_FUNCTION_TARGET), com backup dos destinos anteriores.
Não toca em conf.d/rice-arch.fish nem em config.fish do dotctl.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -r "$source_config" ]] || die "config não encontrada: $source_config"
[[ -r "$source_function" ]] || die "função não encontrada: $source_function"
command -v install >/dev/null 2>&1 || die "install não encontrado."

if command -v fish >/dev/null 2>&1; then
    fish --no-execute "$source_config" || die "fish rejeitou a sintaxe de $source_config."
    fish --no-execute "$source_function" || die "fish rejeitou a sintaxe de $source_function."
    log "sintaxe fish: ok"
else
    warn "fish não instalado; validação de sintaxe ficou pendente."
fi

deploy_one() {
    local src=$1 dst=$2
    install -d -m 755 -- "$(dirname -- "$dst")"
    if [[ -e "$dst" ]]; then
        local backup="$dst.$(date +%Y%m%d%H%M%S).bak"
        cp -p -- "$dst" "$backup"
        log "backup: $backup"
    fi
    install -m 644 -- "$src" "$dst"
    log "instalado: $dst"
}

deploy_one "$source_config" "$target"
deploy_one "$source_function" "$function_target"
log "vale para novos painéis fish; os já abertos carregam no próximo shell"
