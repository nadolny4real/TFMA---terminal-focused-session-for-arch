#!/usr/bin/env bash
# Valida a camada kitty do TFMA, implanta o fundo e imprime o lançamento.
# Nada é escrito em ~/.config/kitty — kitty.conf/colors.conf são do dotctl.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
config="$repo/dotfiles/kitty/tfma.conf"
bg_source="$repo/dotfiles/kitty/terminus-bg.png"
bg_target=${TFMA_KITTY_BG_TARGET:-$HOME/.local/share/terminus/terminus-bg.png}

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-kitty.sh

Valida dotfiles/kitty/tfma.conf com o próprio parser do kitty, conferindo
que o include da base e o Mocha estão efetivos, e implanta a logo de fundo
terminus-bg.png em ~/.local/share/terminus/terminus-bg.png (com backup;
TFMA_KITTY_BG_TARGET permite outro destino em testes). Não modifica a
config do dotctl. Imprime ao final o comando exato para o SDDM.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -r "$config" ]] || die "camada não encontrada: $config"
[[ -r "$bg_source" ]] || die "fundo não encontrado: $bg_source"
command -v install >/dev/null 2>&1 || die "install não encontrado."

if command -v kitty >/dev/null 2>&1; then
    code="from kitty.config import load_config; o=load_config('$config'); print(o.background.as_sharp, o.foreground.as_sharp, o.font_family, o.shell, o.background_image[0] if o.background_image else '')"
    effective=$(kitty +runpy "$code" 2>&1) || die "kitty não aceitou a camada: $effective"
    log "config efetiva: $effective"

    case "$effective" in
        '#1e1e2e #cdd6f4 '*) log "Mocha e base herdada confirmados." ;;
        *) die "Mocha não ficou efetivo depois do include." ;;
    esac
    case "$effective" in
        *'terminus-bg.png') log "fundo Terminus configurado." ;;
        *) die "background_image não apontou para terminus-bg.png." ;;
    esac

    if command -v icat >/dev/null 2>&1 || kitty +kitten icat --help >/dev/null 2>&1; then
        log "icat disponível (teste visual dentro do tmux ainda é manual)."
    else
        warn "icat indisponível; teste 'kitty +kitten icat <imagem>' depois."
    fi
else
    warn "kitty não instalado; validação do parser ficou pendente."
fi

install -d -m 755 -- "$(dirname -- "$bg_target")"
if [[ -e "$bg_target" ]]; then
    backup="$bg_target.$(date +%Y%m%d%H%M%S).bak"
    cp -p -- "$bg_target" "$backup"
    log "backup: $backup"
fi
install -m 644 -- "$bg_source" "$bg_target"
log "instalado: $bg_target"

log "lançar com: kitty -c $config tmux new-session -A -s foco"
