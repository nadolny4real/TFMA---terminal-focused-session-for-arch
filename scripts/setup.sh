#!/usr/bin/env bash
# Script universal do Terminal Focus: pacotes, AUR (se houver helper),
# comandos de saída, configs (tmux/kitty/elinks/SDDM) e validação final.
# Nunca altera arquivos do dotctl nem do Neovim-IDE.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)

log()  { printf '\n==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: scripts/setup.sh [opções]

Script universal do Terminal Focus. Em instalação normal:
  1. instala os pacotes oficiais de packages/terminal-focus.txt;
  2. instala os pacotes AUR se houver helper (yay/paru/...) e valida serviços;
  3. instala logout/shutdown em /usr/local/bin;
  4. implantam tmux, fish do TFMA, camada kitty (fundo + validação), elinks,
     Yazi e entrypoint SDDM, todos com backup do destino anterior;
  5. roda tests/check.sh no final.

Nada do dotctl nem do Neovim-IDE é alterado por este script.

Opções:
  --check, --dry-run   Só mostra o que falta e valida; não instala nem escreve
  --yes, -y            Pula confirmações de pacotes (sudo ainda pode ser pedido)
  --skip-aur           Não tenta instalar AUR; só reporta o estado
  -h, --help           Mostra esta ajuda

Sem --yes, o instalador oficial pede confirmação antes do -Syu e o instalador
AUR pede confirmação antes de chamar o helper. O pareamento do whatscli (QR),
os plugins do Neovim-IDE (:Lazy/:Mason) e o login real no SDDM são manuais.

Exemplos:
  scripts/setup.sh --check
  scripts/setup.sh
  scripts/setup.sh --yes
  scripts/setup.sh --skip-aur
EOF
}

mode=install
assume_yes=0
skip_aur=0
while (( $# )); do
    case "$1" in
        --check|--dry-run) mode=check ;;
        --yes|-y) assume_yes=1 ;;
        --skip-aur) skip_aur=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "opção desconhecida: $1" ;;
    esac
    shift
done

(( EUID != 0 )) || die "execute como usuário comum (os scripts usam sudo quando preciso)."
command -v pacman >/dev/null 2>&1 || die "pacman não encontrado — este script é para Arch Linux."
command -v sudo >/dev/null 2>&1 || die "sudo não encontrado."

required_scripts=(
    install-packages.sh
    check-prerequisites.sh
    install-commands.sh
    deploy-tmux.sh
    deploy-fish.sh
    deploy-kitty.sh
    deploy-elinks.sh
    deploy-yazi.sh
    deploy-sddm.sh
)
for script_name in "${required_scripts[@]}"; do
    [[ -x "$repo/scripts/$script_name" ]] || die "script ausente ou sem permissão: scripts/$script_name"
done
[[ -x "$repo/tests/check.sh" ]] || die "tests/check.sh ausente ou sem permissão."

find_aur_helper() {
    local candidate
    for candidate in yay paru trizen pikaur aurman; do
        if command -v "$candidate" >/dev/null 2>&1; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

if [[ "$mode" == check ]]; then
    log "Modo --check: prévia sem instalar nem escrever configs"
    log "[1/3] Pacotes oficiais (prévia)"
    "$repo/scripts/install-packages.sh" --check
    log "[2/3] Pré-requisitos AUR e serviços (somente relatório)"
    "$repo/scripts/check-prerequisites.sh"
    log "[3/3] Validação read-only"
    "$repo/tests/check.sh"
    printf '\n==> Prévia concluída. Nada foi instalado ou alterado.\n'
    exit 0
fi

log "[1/10] Pacotes oficiais"
if (( assume_yes )); then
    "$repo/scripts/install-packages.sh" --yes
else
    "$repo/scripts/install-packages.sh"
fi

log "[2/10] Pacotes AUR e serviços"
if (( skip_aur )); then
    warn "--skip-aur: instalação AUR ignorada; mostrando o estado atual."
    "$repo/scripts/check-prerequisites.sh"
elif aur_helper=$(find_aur_helper); then
    printf 'Helper AUR detectado: %s\n' "$aur_helper"
    if (( assume_yes )); then
        "$repo/scripts/check-prerequisites.sh" --install --yes
    else
        "$repo/scripts/check-prerequisites.sh" --install
    fi
else
    warn "nenhum AUR helper (yay/paru/...) encontrado; pacotes AUR ficam pendentes."
    warn "depois instale com: yay -S --needed bluetui whatscli ytm-player tdf lazysql"
    "$repo/scripts/check-prerequisites.sh"
fi

log "[3/10] Comandos logout/shutdown"
"$repo/scripts/install-commands.sh"

log "[4/10] tmux (~/.tmux.conf)"
"$repo/scripts/deploy-tmux.sh"

log "[5/10] fish do TFMA (~/.config/fish/conf.d/tfma.fish)"
"$repo/scripts/deploy-fish.sh"

log "[6/10] Camada kitty (fundo + validação)"
"$repo/scripts/deploy-kitty.sh"

log "[7/10] elinks (~/.config/elinks/elinks.conf)"
"$repo/scripts/deploy-elinks.sh"

log "[8/10] Yazi (~/.config/yazi)"
"$repo/scripts/deploy-yazi.sh"

log "[9/10] Entrypoint do SDDM"
"$repo/scripts/deploy-sddm.sh"

log "[10/10] Validação final"
"$repo/tests/check.sh"

log "Concluído"
cat <<'EOF'
Pendências manuais:
  - whatscli: se o QR falhar com err-client-outdated, rode scripts/update-whatscli.sh (requer go) e abra de novo; o QR se ajusta a painéis de 76+ colunas; depois escaneie com o celular.
  - Copy/paste: o Ctrl+C do copy-mode e o Ctrl+V (clipboard Wayland) valem na sessão tmux; em novos painéis o fish também renomeia o ytm para a aba "music".
  - Neovim-IDE: rode :Lazy, :Mason e :checkhealth; abra um .java e uma nota do vault.
  - Faça logout, entre em "Terminal Focus" no SDDM e teste acentos, barra e icat/yazi.
  - Se faltou algum pacote AUR (sem helper): yay -S --needed bluetui whatscli ytm-player tdf lazysql.
  - O dotctl não foi alterado por este script.
EOF
