#!/usr/bin/env bash
# Compila o whatscli com os patches do TFMA (whatsmeow atual + QR legível)
# e instala em ~/.local/bin/whatscli (ou TFMA_INSTALL_DIR).
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
patch_dir="$repo/patches/whatscli"
install_dir=${TFMA_INSTALL_DIR:-$HOME/.local/bin}
upstream=${TFMA_WHATSCLI_REPO:-https://github.com/normen/whatscli.git}
base_commit=${TFMA_WHATSCLI_COMMIT:-2dad1031c714560ff18acfa3ab1d70f92c7e37b8}
target="$install_dir/whatscli"

log()  { printf '==> %s\n' "$*"; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF2'
Uso: update-whatscli.sh

Compila o whatscli a partir do upstream (commit fixo), aplica os patches
versionados em patches/whatscli/ e instala o binário em
~/.local/bin/whatscli (TFMA_INSTALL_DIR permite outro destino).

Motivo: o pacote AUR 1.1.6 usa um whatsmeow antigo e o WhatsApp rejeita o
pareamento com "err-client-outdated"; o PR upstream ainda não foi mesclado.
O binário em ~/.local/bin tem prioridade sobre /usr/bin no PATH.

Requisitos: git, go, e acesso ao GitHub e ao proxy de módulos Go.
Variáveis para teste: TFMA_INSTALL_DIR, TFMA_WHATSCLI_REPO, TFMA_WHATSCLI_COMMIT.
EOF2
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

command -v git >/dev/null 2>&1 || die "git não encontrado."
command -v go >/dev/null 2>&1 || die "go não encontrado."
[[ -d "$patch_dir" ]] || die "diretório de patches ausente: $patch_dir"

workdir=$(mktemp -d /tmp/opencode/tfma-whatscli.XXXXXX)
trap 'rm -rf -- "$workdir"' EXIT

log "clonando whatscli ($base_commit)"
git clone --quiet "$upstream" "$workdir/src"
git -C "$workdir/src" checkout --quiet "$base_commit"

for patch in "$patch_dir"/*.patch; do
    [[ -r "$patch" ]] || continue
    log "aplicando $(basename "$patch")"
    git -C "$workdir/src" apply "$patch"
done

log "compilando (Go $(go version | awk '{print $3}'))"
(
    cd "$workdir/src"
    export GOFLAGS="-buildmode=pie -trimpath -mod=readonly -modcacherw"
    go build -o "$workdir/whatscli" -ldflags "-s -w -X main.VERSION=1.1.6+tfma" .
)

install -d -m 755 -- "$install_dir"
install -m 755 -- "$workdir/whatscli" "$target"
log "instalado: $target"
if [[ "$(command -v whatscli || true)" != "$target" ]]; then
    log "aviso: $install_dir não é o primeiro do PATH; confirme com 'command -v whatscli'"
fi
