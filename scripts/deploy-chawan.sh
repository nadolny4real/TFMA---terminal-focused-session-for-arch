#!/usr/bin/env bash
# Implanta a configuração de Chawan do TFMA com backup do destino existente.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_config="$repo/dotfiles/chawan/config.toml"
xdg_config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target=${TFMA_CHAWAN_TARGET:-$xdg_config_home/chawan/config.toml}

die() { printf 'Erro: %s\n' "$*" >&2; exit 1; }
log() { printf '==> %s\n' "$*"; }

[[ -r "$source_config" ]] || die "config não encontrada: $source_config"
command -v cha >/dev/null 2>&1 || die "cha não encontrado; instale o pacote oficial chawan."

install -d -m 755 -- "$(dirname -- "$target")"
if [[ -e "$target" ]]; then
    backup="$target.$(date +%Y%m%d%H%M%S).bak"
    cp -p -- "$target" "$backup"
    log "backup: $backup"
fi
install -m 644 -- "$source_config" "$target"

# about:chawan é interno e offline; o dump valida o parse da configuração.
cha --dump about:chawan >/dev/null || die "Chawan não aceitou a configuração implantada."
log "instalado e validado: $target"
