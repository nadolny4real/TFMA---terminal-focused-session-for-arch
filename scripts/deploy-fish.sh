#!/usr/bin/env bash
# Implanta os arquivos fish próprios do TFMA:
#   dotfiles/fish/tfma.fish            -> ~/.config/fish/conf.d/tfma.fish
#   dotfiles/fish/functions/*.fish     -> ~/.config/fish/functions/*.fish
# Nunca sobrescreve conf.d/rice-arch.fish nem funções do dotctl sem backup.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_config="$repo/dotfiles/fish/tfma.fish"
source_functions="$repo/dotfiles/fish/functions"
xdg_config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target=${TFMA_FISH_TARGET:-$xdg_config_home/fish/conf.d/tfma.fish}
functions_target=${TFMA_FISH_FUNCTIONS_TARGET:-$xdg_config_home/fish/functions}

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-fish.sh

Implanta dotfiles/fish/tfma.fish em ~/.config/fish/conf.d/tfma.fish
(TFMA_FISH_TARGET permite outro destino para testes) e cada
dotfiles/fish/functions/*.fish em ~/.config/fish/functions/
(TFMA_FISH_FUNCTIONS_TARGET), com backup dos destinos anteriores.
Não toca em conf.d/rice-arch.fish nem em config.fish do dotctl.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -r "$source_config" ]] || die "config não encontrada: $source_config"
[[ -d "$source_functions" ]] || die "diretório de funções não encontrado: $source_functions"
command -v install >/dev/null 2>&1 || die "install não encontrado."

mapfile -t function_files < <(find "$source_functions" -maxdepth 1 -type f -name '*.fish' -print | sort)
(( ${#function_files[@]} )) || die "nenhuma função fish em $source_functions."

if command -v fish >/dev/null 2>&1; then
    fish --no-execute "$source_config" || die "fish rejeitou a sintaxe de $source_config."
    for file in "${function_files[@]}"; do
        fish --no-execute "$file" || die "fish rejeitou a sintaxe de $file."
    done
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
for file in "${function_files[@]}"; do
    deploy_one "$file" "$functions_target/$(basename -- "$file")"
done
log "vale para novos painéis fish; os já abertos carregam no próximo shell"
