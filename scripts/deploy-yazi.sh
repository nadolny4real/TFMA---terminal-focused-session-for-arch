#!/usr/bin/env bash
# Implanta dotfiles/yazi/* em ~/.config/yazi/ (backup por timestamp).
# Não toca em config do dotctl: ~/.config/yazi é do Terminus.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_dir="$repo/dotfiles/yazi"
xdg_config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target_dir=${TFMA_YAZI_TARGET:-$xdg_config_home/yazi}

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-yazi.sh

Implanta dotfiles/yazi/{yazi.toml,keymap.toml,theme.toml,init.lua}, o
flavor Catppuccin Mocha e o plugin smart-enter vendorizados em
~/.config/yazi/ (TFMA_YAZI_TARGET permite outro destino para testes), com
backup do que já existir. Não toca em ~/.config/elinks, ~/.tmux.conf nem em
configs do dotctl.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -d "$source_dir/flavors/catppuccin-mocha.yazi" ]] || die "flavor ausente em $source_dir/flavors"
[[ -d "$source_dir/plugins/smart-enter.yazi" ]] || die "plugin smart-enter ausente em $source_dir/plugins"
command -v install >/dev/null 2>&1 || die "install não encontrado."

# Valida os TOML antes de instalar (Python 3.11+ traz tomllib).
if command -v python3 >/dev/null 2>&1 && python3 -c 'import tomllib' >/dev/null 2>&1; then
    for toml in yazi.toml keymap.toml theme.toml flavors/catppuccin-mocha.yazi/flavor.toml; do
        python3 - "$source_dir/$toml" <<'PY' || die "TOML inválido: $toml"
import sys, tomllib
with open(sys.argv[1], "rb") as fh:
    tomllib.load(fh)
PY
    done
    log "toml: ok"
else
    warn "python3 sem tomllib; validação de TOML ficou pendente."
fi

backup_path() {
    local dst=$1
    if [[ -e "$dst" ]]; then
        local backup="$dst.$(date +%Y%m%d%H%M%S).bak"
        cp -a -- "$dst" "$backup"
        log "backup: $backup"
    fi
}

install -d -m 755 -- "$target_dir"
for file in yazi.toml keymap.toml theme.toml init.lua; do
    src="$source_dir/$file"
    dst="$target_dir/$file"
    [[ -r "$src" ]] || die "arquivo ausente: $src"
    backup_path "$dst"
    install -m 644 -- "$src" "$dst"
    log "instalado: $dst"
done

flavor_name="catppuccin-mocha.yazi"
flavor_dst="$target_dir/flavors/$flavor_name"
install -d -m 755 -- "$target_dir/flavors"
backup_path "$flavor_dst"
rm -rf -- "$flavor_dst"
cp -r -- "$source_dir/flavors/$flavor_name" "$flavor_dst"
chmod -R u+rwX,go+rX,go-w -- "$flavor_dst"
log "instalado: $flavor_dst"

plugin_name="smart-enter.yazi"
plugin_dst="$target_dir/plugins/$plugin_name"
install -d -m 755 -- "$target_dir/plugins"
backup_path "$plugin_dst"
rm -rf -- "$plugin_dst"
cp -r -- "$source_dir/plugins/$plugin_name" "$plugin_dst"
chmod -R u+rwX,go+rX,go-w -- "$plugin_dst"
log "instalado: $plugin_dst"

if command -v yazi >/dev/null 2>&1; then
    log "yazi $(yazi --version 2>/dev/null | head -n 1 || true) detectado; abra com 'y' ou 'yazi'"
else
    warn "yazi não instalado; instale pelo manifesto oficial (packages/terminal-focus.txt)."
fi
