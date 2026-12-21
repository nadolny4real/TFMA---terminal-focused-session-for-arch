#!/usr/bin/env bash
# Implanta o entrypoint Terminal Focus no SDDM com caminho absoluto da camada kitty.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_desktop="$repo/dotfiles/sddm/terminal-focus.desktop"
kitty_config="$repo/dotfiles/kitty/tfma.conf"
session_dir=${TFMA_SESSION_DIR:-/usr/share/wayland-sessions}
target="$session_dir/terminal-focus.desktop"

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-sddm.sh

Troca __TFMA_KITTY_CONFIG__ pelo caminho absoluto da camada Mocha, valida o
.desktop e instala em /usr/share/wayland-sessions/terminal-focus.desktop
(TFMA_SESSION_DIR permite testar em outro diretório). Backup do destino.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -r "$source_desktop" ]] || die "desktop não encontrado: $source_desktop"
[[ -r "$kitty_config" ]] || die "camada kitty não encontrada: $kitty_config"
[[ -d "$session_dir" ]] || die "diretório de sessões não existe: $session_dir"

# desktop-file-validate exige a extensão .desktop também no arquivo temporário.
tmp=$(mktemp --suffix=.desktop /tmp/opencode/tfma-sddm.XXXXXX)
trap 'rm -f -- "$tmp"' EXIT

# .desktop não expande $HOME; o caminho precisa ser absoluto. Aspas só entram
# se o clone estiver num diretório com espaços (regra de escaping do Exec).
resolved=$kitty_config
if [[ "$resolved" == *[[:space:]]* ]]; then
    resolved="\"$resolved\""
fi
content=$(<"$source_desktop")
rendered=${content//__TFMA_KITTY_CONFIG__/$resolved}
printf '%s\n' "$rendered" > "$tmp"

if grep -q '__TFMA_KITTY_CONFIG__' "$tmp"; then
    die "falha ao resolver o caminho da camada kitty."
fi
if ! grep -q 'XKB_DEFAULT_LAYOUT=us XKB_DEFAULT_VARIANT=intl XKB_DEFAULT_MODEL=pc105' "$tmp"; then
    die "o .desktop perdeu o env de US-International."
fi

if command -v desktop-file-validate >/dev/null 2>&1; then
    if ! validation=$(desktop-file-validate "$tmp" 2>&1); then
        # sway.desktop e hyprland.desktop do próprio Arch disparam o mesmo erro:
        # o validador 1.5 não conhece DesktopNames, que as sessões precisam.
        known='keys extending the format should start with "X-"'
        unexpected=$(printf '%s\n' "$validation" | grep -v "$known" | grep -v '^$' || true)
        if [[ -n "$unexpected" ]]; then
            printf '%s\n' "$unexpected" >&2
            die "desktop-file-validate encontrou problemas além de DesktopNames."
        fi
        warn "desktop-file-validate: apenas o falso positivo conhecido de DesktopNames."
    else
        log "desktop-file-validate: ok"
    fi
else
    warn "desktop-file-validate não instalado; validação do formato ficou pendente."
fi

missing=()
for binary in cage kitty tmux; do
    command -v "$binary" >/dev/null 2>&1 || missing+=("$binary")
done
if ((${#missing[@]})); then
    warn "binários ausentes: ${missing[*]} — rode scripts/install-packages.sh antes de testar no SDDM."
fi

priv=()
if [[ ! -w "$session_dir" ]]; then
    command -v sudo >/dev/null 2>&1 || die "sudo não encontrado para escrever em $session_dir."
    priv=(sudo)
fi

if [[ -e "$target" ]]; then
    backup="$target.$(date +%Y%m%d%H%M%S).bak"
    "${priv[@]}" cp -p -- "$target" "$backup"
    log "backup: $backup"
fi

"${priv[@]}" install -m 644 -- "$tmp" "$target"
log "instalado: $target"
grep '^Exec=' "$tmp"
log "Rollback: ${priv[*]}rm -f -- $target"
log "Diagnóstico: journalctl -b -u sddm"
