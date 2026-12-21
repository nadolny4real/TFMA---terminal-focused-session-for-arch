#!/usr/bin/env bash
# Implanta dotfiles/fish/tfma.fish em ~/.config/fish/conf.d/tfma.fish.
# É um arquivo próprio do TFMA: nunca sobrescreve conf.d/rice-arch.fish do dotctl.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_config="$repo/dotfiles/fish/tfma.fish"
xdg_config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target=${TFMA_FISH_TARGET:-$xdg_config_home/fish/conf.d/tfma.fish}

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-fish.sh

Implanta dotfiles/fish/tfma.fish em ~/.config/fish/conf.d/tfma.fish
(TFMA_FISH_TARGET permite outro destino para testes), com backup do destino
anterior. Não toca em conf.d/rice-arch.fish nem em config.fish do dotctl.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -r "$source_config" ]] || die "config não encontrada: $source_config"
command -v install >/dev/null 2>&1 || die "install não encontrado."

if command -v fish >/dev/null 2>&1; then
    fish --no-execute "$source_config" || die "fish rejeitou a sintaxe de $source_config."
    log "sintaxe fish: ok"
else
    warn "fish não instalado; validação de sintaxe ficou pendente."
fi

target_dir=$(dirname -- "$target")
install -d -m 755 -- "$target_dir"

if [[ -e "$target" ]]; then
    backup="$target.$(date +%Y%m%d%H%M%S).bak"
    cp -p -- "$target" "$backup"
    log "backup: $backup"
fi

install -m 644 -- "$source_config" "$target"
log "instalado: $target"
log "vale para novos painéis fish; os já abertos carregam no próximo shell"
