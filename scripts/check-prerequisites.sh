#!/usr/bin/env bash
# Checa os pré-requisitos AUR e os serviços da sessão Terminal Focus.
# Padrão: somente relatório. Nada é instalado sem --install.
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
manifest="$repo/packages/terminal-focus-aur.txt"

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: check-prerequisites.sh [opções]

Opções:
  --install   Instala os pacotes AUR ausentes via yay/paru (pede confirmação).
  --yes, -y   Pula a confirmação do --install (ainda exige helper).
  -h, --help  Mostra esta ajuda.

Padrão: apenas checa e reporta. Nenhum pacote é instalado escondido.
Mesmo com --install, o whatscli continua exigindo vinculação manual por QR.
EOF
}

do_install=0
assume_yes=0
while (( $# )); do
    case "$1" in
        --install) do_install=1 ;;
        --yes|-y) assume_yes=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "opção desconhecida: $1" ;;
    esac
    shift
done

command -v pacman >/dev/null || die "pacman não encontrado — este script é para Arch Linux."
[[ -r "$manifest" ]] || die "manifesto AUR não encontrado: $manifest"

helper=""
for candidate in yay paru trizen pikaur aurman; do
    if command -v "$candidate" >/dev/null 2>&1; then
        helper="$candidate"
        break
    fi
done
if [[ -n "$helper" ]]; then
    log "AUR helper: $helper"
else
    warn "nenhum AUR helper encontrado (yay/paru/...). Instale um manualmente para usar --install."
fi

missing=()
while IFS= read -r package; do
    [[ -n "$package" ]] || continue
    if pacman -Qq -- "$package" >/dev/null 2>&1; then
        printf '[OK]      %s\n' "$package"
    else
        printf '[AUSENTE] %s\n' "$package"
        missing+=("$package")
    fi
done < <(awk '{ sub(/#.*/, ""); gsub(/^[[:space:]]+|[[:space:]]+$/, ""); if (length) print }' "$manifest")

check_systemd() {
    local scope=$1 unit=$2 state flag=""
    [[ "$scope" == user ]] && flag="--user"
    if [[ "$scope" == user && -z "${XDG_RUNTIME_DIR:-}" ]]; then
        printf '[SERVIÇO] %-28s user bus indisponível\n' "$unit"
        return
    fi
    state=$(systemctl $flag is-enabled "$unit" 2>/dev/null || true)
    [[ -n "$state" ]] || state=indisponível
    printf '[SERVIÇO] %-28s %s\n' "$unit" "$state"
}

printf '\n'
log "Serviços do sistema"
check_systemd system bluetooth.service
log "Serviços do usuário"
check_systemd user pipewire.socket
check_systemd user pipewire-pulse.socket
check_systemd user wireplumber.service

printf '\n'
log "whatscli exige vinculação manual: rode whatscli e escaneie o QR com o celular."
log "Se o QR falhar com err-client-outdated, rode scripts/update-whatscli.sh (requer go)."

if (( do_install )); then
    printf '\n'
    if (( ${#missing[@]} == 0 )); then
        log "Nenhum pacote AUR ausente."
        exit 0
    fi
    [[ -n "$helper" ]] || die "sem AUR helper: instale yay ou paru manualmente."
    if (( ! assume_yes )); then
        printf 'Instalar %d pacote(s) AUR com %s -S --needed? [y/N] ' "${#missing[@]}" "$helper"
        IFS= read -r answer || true
        case "$answer" in
            [yY]*|[sS]*) ;;
            *) log "Cancelado."; exit 0 ;;
        esac
    fi
    "$helper" -S --needed "${missing[@]}"
    log "Concluído. Lembre-se: o whatscli ainda precisa do QR."
fi
