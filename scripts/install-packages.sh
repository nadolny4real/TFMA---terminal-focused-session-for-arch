#!/usr/bin/env bash
# Instala os pacotes oficiais declarados em packages/terminal-focus.txt.
# Idempotente: compara com pacman -Qq e instala só o que falta, como o dot update.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
manifest="$repo/packages/terminal-focus.txt"

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: install-packages.sh [opções]

Opções:
  --check     Mostra os pacotes ausentes e sai sem instalar nada.
  --yes       Instala sem pedir confirmação.
  -h, --help  Mostra esta ajuda.

Padrão: lista os ausentes, pede confirmação e roda
  sudo pacman -Syu --needed -- <pacotes>

Atenção: -Syu atualiza também o resto do sistema. Por isso a confirmação
vem por padrão. Pacotes AUR não são tratados aqui (item 5).
EOF
}

mode=install
assume_yes=0
while (( $# )); do
    case "$1" in
        --check) mode=check ;;
        --yes)   assume_yes=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "opção desconhecida: $1" ;;
    esac
    shift
done

if (( EUID == 0 )) || ! command -v pacman >/dev/null; then
    die "execute como usuário comum no Arch Linux."
fi
[[ -r "$manifest" ]] || die "manifesto não encontrado: $manifest"

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

# Remove comentários e espaços; ignora linhas vazias. awk evita que um
# pipeline com grep -v quebre o pipefail quando não há saída.
awk '{ sub(/#.*/, ""); gsub(/^[[:space:]]+|[[:space:]]+$/, ""); if (length) print }' \
    "$manifest" > "$work/packages"

pacman -Qq > "$work/installed"

missing=()
while IFS= read -r package; do
    [[ -n "$package" ]] || continue
    if ! grep -Fxq -- "$package" "$work/installed"; then
        missing+=("$package")
        printf '[PACOTE AUSENTE] %s\n' "$package"
    fi
done < "$work/packages"

if (( ${#missing[@]} == 0 )); then
    log "Nenhum pacote ausente."
    exit 0
fi

if [[ "$mode" == check ]]; then
    log "Prévia concluída (${#missing[@]} ausente(s)). Nada foi instalado."
    exit 0
fi

if (( ! assume_yes )); then
    printf 'Instalar %d pacote(s) com pacman -Syu --needed? [y/N] ' "${#missing[@]}"
    IFS= read -r answer || true
    case "$answer" in
        [yY]*|[sS]*) ;;
        *) log "Cancelado."; exit 0 ;;
    esac
fi

log "Instalando ${#missing[@]} pacote(s) ausente(s)..."
sudo pacman -Syu --needed -- "${missing[@]}"
pacman -Q -- "${missing[@]}" >/dev/null
log "Concluído."
