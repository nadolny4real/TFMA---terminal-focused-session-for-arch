#!/usr/bin/env bash
# Implanta dotfiles/elinks/elinks.conf em ~/.config/elinks/elinks.conf com backup.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)
source_config="$repo/dotfiles/elinks/elinks.conf"
xdg_config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target=${TFMA_ELINKS_TARGET:-$xdg_config_home/elinks/elinks.conf}

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'Aviso: %s\n' "$*" >&2; }
die()  { printf 'Erro: %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'EOF'
Uso: deploy-elinks.sh

Implanta dotfiles/elinks/elinks.conf em ~/.config/elinks/elinks.conf
(TFMA_ELINKS_TARGET permite outro destino para testes), faz backup do
destino anterior e valida a configuração. Se o elinks estiver instalado,
testa o parser num diretório isolado; caso contrário, valida só a estrutura
e avisa que o pacote ainda falta.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) die "opção desconhecida: $1" ;;
esac

[[ -r "$source_config" ]] || die "config não encontrada: $source_config"
command -v install >/dev/null 2>&1 || die "install não encontrado."

# Checagem estática: todas as linhas ativas precisam ser diretivas `set`
# e as diretivas combinadas no item 13 precisam estar presentes.
line_no=0
while IFS= read -r line || [[ -n "$line" ]]; do
    line_no=$((line_no + 1))
    [[ "$line" =~ ^[[:space:]]*$ || "$line" =~ ^[[:space:]]*# ]] && continue
    if [[ ! "$line" =~ ^set\ [A-Za-z0-9_.-]+\ =\ (\"[^\"]*\"|[0-9]+)$ ]]; then
        die "linha $line_no não segue a sintaxe 'set opcao = valor': $line"
    fi
done < "$source_config"

required=(
    'set ui.sessions.homepage = "https://lite.duckduckgo.com/lite/"'
    'set protocol.rewrite.enable-smart = 1'
    'set protocol.rewrite.smart.d = "https://lite.duckduckgo.com/lite/?q=%s"'
    'set protocol.rewrite.smart.aw = "https://wiki.archlinux.org/index.php?search=%s"'
    'set terminal._template_.colors = 4'
    'set document.colors.use_document_colors = 0'
    'set document.colors.text = "#cdd6f4"'
    'set document.colors.background = "#1e1e2e"'
    'set document.colors.link = "#89b4fa"'
    'set terminal._template_.transparency = 1'
    'set ui.colors.color.desktop.text = "#cdd6f4"'
    'set ui.colors.color.desktop.background = "#1e1e2e"'
    'set ui.colors.color.title.title-bar.background = "#181825"'
    'set ui.colors.color.title.title-text.text = "#89b4fa"'
    'set ui.colors.color.status.status-bar.background = "#181825"'
    'set ui.colors.color.mainmenu.normal.background = "#181825"'
    'set ui.colors.color.menu.normal.background = "#181825"'
    'set ui.colors.color.dialog.generic.background = "#1e1e2e"'
    'set ui.colors.color.tabs.normal.background = "#181825"'
)
for needle in "${required[@]}"; do
    grep -Fqx -- "$needle" "$source_config" || die "opção esperada ausente na config: $needle"
done
# A UI do ELinks não pode voltar ao padrão white/blue: ele pinta as margens,
# o título e os menus com ui.colors.color.*, não com document.colors.*.
if grep -En '^set .*= "(white|blue)"' "$source_config" >/dev/null; then
    grep -En '^set .*= "(white|blue)"' "$source_config" >&2
    die "cor white/blue do padrão do ELinks ainda presente na config."
fi
log "estrutura estática e tema de UI: ok"

if command -v elinks >/dev/null 2>&1; then
    tmpdir=$(mktemp -d /tmp/opencode/tfma-elinks.XXXXXX)
    trap 'rm -rf -- "$tmpdir"' EXIT
    cp -- "$source_config" "$tmpdir/elinks.conf"
    if output=$(elinks -config-dir "$tmpdir" -dump about:blank 2>&1); then
        if printf '%s\n' "$output" | grep -qiE 'parse error|syntax error|unknown option|bad value'; then
            printf '%s\n' "$output" >&2
            die "elinks reportou erro ao ler a config."
        fi
        # Confirma que o modo true color fixa a paleta Mocha num link local
        # (sem depender de rede): o link precisa sair em azul #89b4fa.
        cat > "$tmpdir/t.html" <<'HTML'
<html><body><a href="https://example.com">link</a> texto</body></html>
HTML
        color_out=$(elinks -config-dir "$tmpdir" -dump -dump-color-mode 4 "$tmpdir/t.html" 2>&1) || true
        if printf '%s\n' "$color_out" | grep -Fq $'\033[38;2;137;180;250m'; then
            log "true color do elinks: link em #89b4fa confirmado"
        else
            die "elinks não aplicou o modo true color/paleta Mocha (link sem #89b4fa)."
        fi
        log "parser do elinks ($(elinks -version 2>/dev/null | head -n1)): ok"
    else
        printf '%s\n' "$output" >&2
        die "elinks rejeitou a config no diretório isolado."
    fi
else
    warn "elinks não instalado; validação do parser ficou pendente (instale pelo manifesto, item 4)."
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
log "teste na sessão: elinks (homepage), g → d:termos e aw:termos"
