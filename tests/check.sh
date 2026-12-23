#!/usr/bin/env bash
# Validação leve do TFMA (item 14): arquivos, manifests, scripts e configs.
# Não instala nada e não modifica dotctl nem configs do usuário.
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$script_dir/.." && pwd -P)

n_ok=0
n_pend=0
n_warn=0
n_fail=0

ok()     { n_ok=$((n_ok + 1));       printf '[OK]       %s\n' "$*"; }
pend()   { n_pend=$((n_pend + 1));   printf '[PENDENTE] %s\n' "$*"; }
avisar() { n_warn=$((n_warn + 1));   printf '[AVISO]    %s\n' "$*"; }
falhar() { n_fail=$((n_fail + 1));   printf '[FALHA]    %s\n' "$*"; }

usage() {
    cat <<'EOF'
Uso: tests/check.sh [--strict]

Validação leve, sem instalar nada e sem alterar configs do usuário/dotctl:
  - arquivos obrigatórios, manifests e sintaxe/permissão dos scripts
  - comandos esperados no PATH (ausentes são pendências, não falhas)
  - tmux.conf, camada kitty, entrypoint SDDM e elinks.conf
  - dot check no dotctl, se o repositório estiver presente
  - bash -n em todos os scripts e validação do parser quando a ferramenta existe

Opções:
  --strict    Trata pendências e avisos como falha (saída 1).
  -h, --help  Mostra esta ajuda.

Saia 1 somente com falhas no repositório/configs (ou qualquer pendência em
--strict). Teste real de login no SDDM, acentos e preview no tmux é manual.
EOF
}

strict=0
while (( $# )); do
    case "$1" in
        --strict) strict=1 ;;
        -h|--help) usage; exit 0 ;;
        *) printf 'Erro: opção desconhecida: %s\n' "$1" >&2; exit 2 ;;
    esac
    shift
done

tmp_root=/tmp/opencode
[[ -d "$tmp_root" && -w "$tmp_root" ]] || tmp_root=${TMPDIR:-/tmp}
tmpdir=$(mktemp -d "$tmp_root/tfma-check.XXXXXX") || {
    printf 'Erro: não foi possível criar diretório temporário em %s\n' "$tmp_root" >&2
    exit 1
}
tmux_socket="tfma-check-$$"

cleanup() {
    if command -v tmux >/dev/null 2>&1; then
        tmux -L "$tmux_socket" kill-server >/dev/null 2>&1 || true
    fi
    rm -rf -- "$tmpdir"
}
trap cleanup EXIT

printf '==> TFMA check: %s\n' "$repo"

# --- arquivos obrigatórios -------------------------------------------------
required_files=(
    README.md
    .opencode/skills/arch-terminal-focus-setup/SKILL.md
    packages/terminal-focus.txt
    packages/terminal-focus-aur.txt
    dotfiles/tmux/tmux.conf
    dotfiles/kitty/tfma.conf
    dotfiles/kitty/terminus-bg.png
    dotfiles/sddm/terminal-focus.desktop
    dotfiles/elinks/elinks.conf
    dotfiles/fish/tfma.fish
    dotfiles/fish/functions/buscar.fish
    dotfiles/fish/functions/search.fish
    dotfiles/fish/functions/yazi.fish
    dotfiles/fish/functions/y.fish
    dotfiles/yazi/yazi.toml
    dotfiles/yazi/keymap.toml
    dotfiles/yazi/theme.toml
    dotfiles/yazi/init.lua
    dotfiles/yazi/flavors/catppuccin-mocha.yazi/flavor.toml
    dotfiles/yazi/plugins/smart-enter.yazi/main.lua
    scripts/install-packages.sh
    scripts/check-prerequisites.sh
    scripts/install-commands.sh
    scripts/setup.sh
    scripts/logout
    scripts/shutdown
    scripts/status-battery.sh
    scripts/status-network.sh
    scripts/status-bluetooth.sh
    scripts/status-volume.sh
    scripts/status-brightness.sh
    scripts/tmux-switch-window.sh
    scripts/tmux-swap-window.sh
    scripts/tmux-status-click.sh
    scripts/tmux-paste-clipboard.sh
    scripts/tmux-empty-window.sh
    scripts/update-whatscli.sh
    scripts/deploy-tmux.sh
    scripts/deploy-fish.sh
    scripts/deploy-kitty.sh
    scripts/deploy-sddm.sh
    scripts/deploy-elinks.sh
    scripts/deploy-yazi.sh
    patches/whatscli/0001-update-whatsmeow.patch
    patches/whatscli/0002-improve-qr-login.patch
    patches/whatscli/0003-full-width-qr.patch
    tests/check.sh
    tests/README.md
)
missing_files=()
for rel in "${required_files[@]}"; do
    [[ -r "$repo/$rel" ]] || missing_files+=("$rel")
done
if (( ${#missing_files[@]} )); then
    for rel in "${missing_files[@]}"; do
        falhar "arquivo obrigatório ausente/ilegível: $rel"
    done
else
    ok "arquivos obrigatórios presentes (${#required_files[@]})"
fi

# --- manifests -------------------------------------------------------------
parse_manifest() {
    awk '{ sub(/#.*/, ""); gsub(/^[[:space:]]+|[[:space:]]+$/, ""); if (length) print }' "$1"
}

validate_manifest() {
    local file=$1 label=$2
    shift 2
    local required=("$@")
    local entries=()
    mapfile -t entries < <(parse_manifest "$file" 2>/dev/null)

    if (( ${#entries[@]} == 0 )); then
        falhar "manifesto $label vazio ou ilegível"
        return
    fi

    local invalid=() pkg
    for pkg in "${entries[@]}"; do
        [[ "$pkg" =~ ^[a-z0-9@._+-]+$ ]] || invalid+=("$pkg")
    done
    if (( ${#invalid[@]} )); then
        falhar "manifesto $label com nome inválido: ${invalid[*]}"
    else
        ok "manifesto $label: ${#entries[@]} pacote(s), nomes válidos"
    fi

    local dups
    dups=$(printf '%s\n' "${entries[@]}" | sort | uniq -d | tr '\n' ' ')
    if [[ -n "$dups" ]]; then
        falhar "manifesto $label com duplicado(s): $dups"
    else
        ok "manifesto $label: sem duplicados"
    fi

    local missing_req=()
    for pkg in "${required[@]}"; do
        if ! printf '%s\n' "${entries[@]}" | grep -Fxq -- "$pkg"; then
            missing_req+=("$pkg")
        fi
    done
    if (( ${#missing_req[@]} )); then
        falhar "manifesto $label sem pacote(s) esperado(s): ${missing_req[*]}"
    else
        ok "manifesto $label: pacotes esperados presentes"
    fi
}

official_manifest="$repo/packages/terminal-focus.txt"
aur_manifest="$repo/packages/terminal-focus-aur.txt"

if [[ -r "$official_manifest" ]]; then
    validate_manifest "$official_manifest" "oficial" \
        cage kitty tmux yazi btop networkmanager pulsemixer fish brightnessctl wireplumber playerctl wl-clipboard elinks lazygit jdk21-openjdk python-dbus-fast
    mapfile -t official_entries < <(parse_manifest "$official_manifest")
    bad_official=()
    for pkg in lazysql jdtls; do
        printf '%s\n' "${official_entries[@]}" | grep -Fxq -- "$pkg" && bad_official+=("$pkg")
    done
    if (( ${#bad_official[@]} )); then
        falhar "manifesto oficial inclui pacote(s) fora dos repos oficiais: ${bad_official[*]}"
    else
        ok "manifesto oficial: lazysql/jdtls fora dele (AUR/Mason)"
    fi
fi

if [[ -r "$aur_manifest" ]]; then
    validate_manifest "$aur_manifest" "AUR" bluetui whatscli ytm-player tdf lazysql
fi

# --- scripts: permissão e sintaxe ------------------------------------------
script_files=("$repo/tests/check.sh")
while IFS= read -r file; do
    script_files+=("$file")
done < <(find "$repo/scripts" -maxdepth 1 -type f \( -name '*.sh' -o -name logout -o -name shutdown \) -print | sort)

script_problem=0
for file in "${script_files[@]}"; do
    rel=${file#"$repo/"}
    if [[ ! -x "$file" ]]; then
        falhar "script sem permissão de execução: $rel"
        script_problem=1
    fi
    if ! err=$(bash -n "$file" 2>&1); then
        falhar "sintaxe bash inválida em $rel: $err"
        script_problem=1
    fi
done
if (( script_problem == 0 )); then
    ok "scripts executáveis e sintaxe bash ok (${#script_files[@]})"
fi

# --- comandos esperados no PATH --------------------------------------------
command_specs=(
    "cage|cage"
    "kitty|kitty"
    "tmux|tmux"
    "yazi|yazi"
    "btop|btop"
    "nmcli|networkmanager"
    "nmtui|networkmanager"
    "pulsemixer|pulsemixer"
    "fish|fish"
    "brightnessctl|brightnessctl"
    "wpctl|wireplumber"
    "playerctl|playerctl"
    "wl-copy|wl-clipboard"
    "elinks|elinks"
    "terminal-browser|terminal-browser (instalador ~/.local/share/terminal-browser)"
    "lazygit|lazygit"
    "javac|jdk21-openjdk"
    "bluetui|bluetui (AUR)"
    "whatscli|whatscli (AUR)"
    "ytm|ytm-player (AUR)"
    "tdf|tdf (AUR)"
    "lazysql|lazysql (AUR)"
)
for spec in "${command_specs[@]}"; do
    cmd=${spec%%|*}
    pkg=${spec#*|}
    if command -v "$cmd" >/dev/null 2>&1; then
        ok "comando no PATH: $cmd"
    else
        pend "comando ausente: $cmd (pacote $pkg)"
    fi
done

# ytm-player importa dbus_fast no MPRIS (dependência que o pacote AUR omitia).
if command -v python3 >/dev/null 2>&1; then
    if python3 -c 'import dbus_fast' >/dev/null 2>&1; then
        ok "python3: módulo dbus_fast disponível para o ytm-player (MPRIS)"
    else
        pend "python3: módulo dbus_fast ausente (pacote python-dbus-fast; ytm-player sem MPRIS)"
    fi
else
    pend "python3 ausente: dbus_fast do ytm-player não validado"
fi

bin_dir=${TFMA_BIN_DIR:-/usr/local/bin}
for cmd in logout shutdown; do
    if [[ -x "$bin_dir/$cmd" ]]; then
        ok "comando TFMA instalado: $bin_dir/$cmd"
    else
        pend "comando TFMA não instalado: $bin_dir/$cmd (rode scripts/install-commands.sh)"
    fi
done

# logout: dentro do Terminus encerra a sessão do tmux (logout limpo no SDDM);
# fora dele usa loginctl. Stubs evitam tocar no tmux/logind reais do usuário.
logout_script="$repo/scripts/logout"
if [[ -x "$logout_script" ]]; then
    mkdir -p "$tmpdir/logoutbin"
    cat > "$tmpdir/logoutbin/tmux" <<'STUB'
#!/bin/sh
printf 'tmux:%s\n' "$*" >> "$LOGOUT_LOG"
case "${1:-}" in
    display-message) printf 'foco\n' ;;
esac
exit 0
STUB
    cat > "$tmpdir/logoutbin/loginctl" <<'STUB'
#!/bin/sh
printf 'loginctl:%s\n' "$*" >> "$LOGOUT_LOG"
exit 0
STUB
    chmod +x "$tmpdir/logoutbin/tmux" "$tmpdir/logoutbin/loginctl"
    logout_problem=0

    log="$tmpdir/logout-tmux.log"
    env -i PATH="$tmpdir/logoutbin:/usr/bin:/bin" HOME="$HOME" \
        LOGOUT_LOG="$log" TMUX="/tmp/fake,1,0" TMUX_PANE="%7" \
        DESKTOP_SESSION=terminal-focus XDG_SESSION_DESKTOP=cage XDG_SESSION_ID=42 \
        "$logout_script" >"$tmpdir/logout-tmux.out" 2>&1 || true
    if grep -Fq 'tmux:kill-session -t foco' "$log" 2>/dev/null \
        && ! grep -Fq 'loginctl:' "$log" 2>/dev/null; then
        ok "logout: dentro do Terminus encerra a sessão atual do tmux (sem loginctl)"
    else
        falhar "logout: não encerrou a sessão tmux esperada (log: $(tr '\n' ';' < "$log" 2>/dev/null))"
        logout_problem=1
    fi

    log="$tmpdir/logout-fallback.log"
    env -i PATH="$tmpdir/logoutbin:/usr/bin:/bin" HOME="$HOME" \
        LOGOUT_LOG="$log" TMUX="/tmp/fake,1,0" TMUX_PANE="%7" \
        DESKTOP_SESSION=hyprland XDG_SESSION_DESKTOP=hyprland XDG_SESSION_ID=42 \
        "$logout_script" >"$tmpdir/logout-fallback.out" 2>&1 || true
    if grep -Fq 'loginctl:terminate-session 42' "$log" 2>/dev/null \
        && ! grep -Fq 'tmux:kill-session' "$log" 2>/dev/null; then
        ok "logout: fora do Terminus usa loginctl terminate-session (sem matar tmux alheio)"
    else
        falhar "logout: fallback logind inesperado (log: $(tr '\n' ';' < "$log" 2>/dev/null))"
        logout_problem=1
    fi
    (( logout_problem == 0 )) && ok "logout: caminho tmux x fallback logind validados com stubs"
fi

# --- fish do TFMA ----------------------------------------------------------
fish_conf="$repo/dotfiles/fish/tfma.fish"
if [[ -r "$fish_conf" ]]; then
    fish_problem=0
    for needle in \
        '$HOME/.local/bin' \
        'set -gx PATH' \
        'fish_preexec' \
        '@tfma_virgin 0' \
        'function ytm --wraps=/usr/bin/ytm' \
        'rename-window -t "$win" music' \
        'automatic-rename on'; do
        if ! grep -Fq -- "$needle" "$fish_conf"; then
            falhar "fish tfma.fish: falta trecho esperado: $needle"
            fish_problem=1
        fi
    done
    if command -v fish >/dev/null 2>&1; then
        if ! fish_err=$(fish --no-execute "$fish_conf" 2>&1); then
            falhar "fish rejeitou dotfiles/fish/tfma.fish: $fish_err"
            fish_problem=1
        fi
        # Simula a sessão SDDM/cage: PATH sem ~/.local/bin precisa ganhar o
        # binário do TFMA antes de /usr/bin/whatscli.
        mkdir -p "$tmpdir/fishhome/.local/bin" "$tmpdir/fishxdg/fish/conf.d" "$tmpdir/fishbin"
        cp -- "$fish_conf" "$tmpdir/fishxdg/fish/conf.d/tfma.fish"
        printf '#!/bin/sh\nexit 0\n' > "$tmpdir/fishhome/.local/bin/whatscli"
        printf '#!/bin/sh\nexit 0\n' > "$tmpdir/fishbin/whatscli"
        chmod +x "$tmpdir/fishhome/.local/bin/whatscli" "$tmpdir/fishbin/whatscli"
        resolved=$(env -i HOME="$tmpdir/fishhome" XDG_CONFIG_HOME="$tmpdir/fishxdg" \
            PATH="$tmpdir/fishbin:/usr/bin:/bin" TERM=xterm fish -i -c 'command -v whatscli' 2>/dev/null | tail -n 1)
        if [[ "$resolved" == "$tmpdir/fishhome/.local/bin/whatscli" ]]; then
            ok "fish tfma.fish: ~/.local/bin entra no PATH antes do whatscli do AUR"
        else
            falhar "fish tfma.fish: PATH da sessão não priorizou ~/.local/bin/whatscli (achou: $resolved)"
            fish_problem=1
        fi
    else
        pend "fish: binário ausente; sintaxe de tfma.fish não validada"
    fi
    (( fish_problem == 0 )) && ok "fish tfma.fish: marca janela usada, prioriza ~/.local/bin e renomeia ytm para music"

    buscar_conf="$repo/dotfiles/fish/functions/buscar.fish"
    buscar_problem=0
    for needle in 'function buscar' 'elinks' '"lite" "duckduckgo" "com"'; do
        if ! grep -Fq -- "$needle" "$buscar_conf"; then
            falhar "fish buscar.fish: falta trecho esperado: $needle"
            buscar_problem=1
        fi
    done
    if command -v fish >/dev/null 2>&1; then
        if ! fish_err=$(fish --no-execute "$buscar_conf" 2>&1); then
            falhar "fish rejeitou dotfiles/fish/functions/buscar.fish: $fish_err"
            buscar_problem=1
        fi
    fi
    (( buscar_problem == 0 )) && ok "fish buscar.fish: busca no DuckDuckGo Lite via elinks"

    search_conf="$repo/dotfiles/fish/functions/search.fish"
    search_problem=0
    for needle in 'function search' 'terminal-browser open' 'google.com/search?q='; do
        if ! grep -Fq -- "$needle" "$search_conf"; then
            falhar "fish search.fish: falta trecho esperado: $needle"
            search_problem=1
        fi
    done
    if command -v fish >/dev/null 2>&1; then
        if ! fish_err=$(fish --no-execute "$search_conf" 2>&1); then
            falhar "fish rejeitou dotfiles/fish/functions/search.fish: $fish_err"
            search_problem=1
        fi
        # Stub de terminal-browser: valida a decisão URL x busca no Google sem abrir navegador.
        mkdir -p "$tmpdir/searchxdg/fish/conf.d" "$tmpdir/searchxdg/fish/functions" "$tmpdir/searchbin"
        cp -- "$search_conf" "$tmpdir/searchxdg/fish/functions/search.fish"
        cat > "$tmpdir/searchbin/terminal-browser" <<'STUB'
#!/bin/sh
printf '%s\n' "$*"
STUB
        chmod +x "$tmpdir/searchbin/terminal-browser"
        run_search() {
            env -i HOME="$tmpdir/searchhome" XDG_CONFIG_HOME="$tmpdir/searchxdg" \
                PATH="$tmpdir/searchbin:/usr/bin:/bin" TERM=xterm \
                fish -i -c "$1" 2>/dev/null | tail -n 1
        }
        mkdir -p "$tmpdir/searchhome"
        got_search=$(run_search 'search arqu linux')
        got_url=$(run_search 'search github.com/zenbu-labs')
        got_scheme=$(run_search 'search https://example.com/a?b=1')
        got_local=$(run_search 'search --split right localhost:3000')
        if [[ "$got_search" == "open https://www.google.com/search?q=arqu%20linux" ]]; then
            ok "fish search.fish: termos viram busca no Google"
        else
            falhar "fish search.fish: busca no Google inesperada (achou: $got_search)"
            search_problem=1
        fi
        if [[ "$got_url" == "open github.com/zenbu-labs" ]]; then
            ok "fish search.fish: domínio é aberto como URL"
        else
            falhar "fish search.fish: domínio não foi tratado como URL (achou: $got_url)"
            search_problem=1
        fi
        if [[ "$got_scheme" == "open https://example.com/a?b=1" ]]; then
            ok "fish search.fish: URL com esquema abre direto"
        else
            falhar "fish search.fish: URL com esquema não foi repassada (achou: $got_scheme)"
            search_problem=1
        fi
        if [[ "$got_local" == "open localhost:3000 --split right" ]]; then
            ok "fish search.fish: localhost e --split repassados ao terminal-browser"
        else
            falhar "fish search.fish: localhost/--split inesperado (achou: $got_local)"
            search_problem=1
        fi
    fi
    (( search_problem == 0 )) && ok "fish search.fish: atalho search (URL ou Google) via terminal-browser"
fi

# --- yazi e wrappers fish --------------------------------------------------
yazi_dir="$repo/dotfiles/yazi"
yazi_conf="$yazi_dir/yazi.toml"
if [[ -r "$yazi_conf" ]]; then
    yazi_problem=0
    for needle in 'show_hidden = true' 'linemode = "size_and_mtime"' 'suppress_preload = true' 'nvim %s' 'tdf %s' 'kitty +kitten icat --hold %s' 'mpv --no-video' 'less -R %s'; do
        if ! grep -Fq -- "$needle" "$yazi_conf"; then
            falhar "yazi.toml: falta trecho esperado: $needle"
            yazi_problem=1
        fi
    done
    if grep -v '^[[:space:]]*#' "$yazi_conf" | grep -Fq 'xdg-open'; then
        falhar "yazi.toml: opener não pode usar xdg-open (abriria janela fora do cage)"
        yazi_problem=1
    fi
    if [[ -r "$yazi_dir/keymap.toml" ]]; then
        for needle in 'on   = "E"' 'on   = [ "g", "p" ]' 'on   = [ "g", "a" ]' 'on   = "<Enter>"' 'on   = "o"' 'plugin smart-enter' 'nvim %s'; do
            if ! grep -Fq -- "$needle" "$yazi_dir/keymap.toml"; then
                falhar "yazi keymap.toml: falta trecho esperado: $needle"
                yazi_problem=1
            fi
        done
    else
        falhar "yazi: keymap.toml ausente"
        yazi_problem=1
    fi
    if [[ -r "$yazi_dir/theme.toml" ]]; then
        for needle in 'dark = "catppuccin-mocha"' 'light = "catppuccin-mocha"'; do
            if ! grep -Fq -- "$needle" "$yazi_dir/theme.toml"; then
                falhar "yazi theme.toml: falta trecho esperado: $needle"
                yazi_problem=1
            fi
        done
    else
        falhar "yazi: theme.toml ausente"
        yazi_problem=1
    fi
    if [[ -r "$yazi_dir/init.lua" ]]; then
        for needle in 'function Linemode:size_and_mtime()' 'require("smart-enter"):setup' 'open_multi = true'; do
            if ! grep -Fq -- "$needle" "$yazi_dir/init.lua"; then
                falhar "yazi init.lua: falta trecho esperado: $needle"
                yazi_problem=1
            fi
        done
    else
        falhar "yazi: init.lua ausente"
        yazi_problem=1
    fi
    if [[ -r "$yazi_dir/plugins/smart-enter.yazi/main.lua" ]]; then
        for needle in 'is_dir' '"enter"' '"open"'; do
            if ! grep -Fq -- "$needle" "$yazi_dir/plugins/smart-enter.yazi/main.lua"; then
                falhar "yazi smart-enter: falta trecho esperado: $needle"
                yazi_problem=1
            fi
        done
    else
        falhar "yazi: plugin smart-enter ausente"
        yazi_problem=1
    fi
    if [[ -r "$yazi_dir/flavors/catppuccin-mocha.yazi/flavor.toml" && -r "$yazi_dir/flavors/catppuccin-mocha.yazi/tmtheme.xml" ]]; then
        grep -Fq '#1e1e2e' "$yazi_dir/flavors/catppuccin-mocha.yazi/flavor.toml" || {
            falhar "yazi flavor catppuccin-mocha: paleta Mocha não encontrada"
            yazi_problem=1
        }
    else
        falhar "yazi: flavor catppuccin-mocha vendorizado incompleto"
        yazi_problem=1
    fi

    if command -v python3 >/dev/null 2>&1 && python3 -c 'import tomllib' >/dev/null 2>&1; then
        if toml_err=$(python3 -c 'import sys, tomllib
for p in sys.argv[1:]:
    with open(p, "rb") as fh:
        tomllib.load(fh)' "$yazi_dir/yazi.toml" "$yazi_dir/keymap.toml" "$yazi_dir/theme.toml" \
            "$yazi_dir/flavors/catppuccin-mocha.yazi/flavor.toml" 2>&1); then
            ok "yazi: TOMLs (yazi/keymap/theme/flavor) parseiam"
        else
            falhar "yazi: TOML inválido: $toml_err"
            yazi_problem=1
        fi
    else
        pend "yazi: TOMLs não parseados (python3 sem tomllib)"
    fi

    if TFMA_YAZI_TARGET="$tmpdir/yazi-target" "$repo/scripts/deploy-yazi.sh" >"$tmpdir/yazi-deploy.log" 2>&1; then
        if [[ -r "$tmpdir/yazi-target/yazi.toml" && -r "$tmpdir/yazi-target/init.lua" \
            && -r "$tmpdir/yazi-target/flavors/catppuccin-mocha.yazi/flavor.toml" \
            && -r "$tmpdir/yazi-target/plugins/smart-enter.yazi/main.lua" ]]; then
            ok "yazi deploy-yazi.sh: implanta configs, flavor e smart-enter em destino isolado"
        else
            falhar "yazi deploy-yazi.sh: destino de teste incompleto"
            yazi_problem=1
        fi
    else
        falhar "yazi deploy-yazi.sh falhou: $(tail -n 1 "$tmpdir/yazi-deploy.log" 2>/dev/null)"
        yazi_problem=1
    fi

    yazi_wrap="$repo/dotfiles/fish/functions/yazi.fish"
    y_short="$repo/dotfiles/fish/functions/y.fish"
    if command -v fish >/dev/null 2>&1; then
        for file in "$yazi_wrap" "$y_short"; do
            if ! fish_err=$(fish --no-execute "$file" 2>&1); then
                falhar "fish rejeitou $(basename -- "$file"): $fish_err"
                yazi_problem=1
            fi
        done
        mkdir -p "$tmpdir/yazibin" "$tmpdir/yazihome" "$tmpdir/yazi-start"
        mkdir -p "$tmpdir/yazi-visited"
        cat > "$tmpdir/yazibin/yazi" <<'STUB'
#!/bin/sh
cwd_file=''
for arg in "$@"; do
    case "$arg" in
        --cwd-file=*) cwd_file=${arg#--cwd-file=} ;;
    esac
done
if [ -n "${YAZI_STUB_SKIP:-}" ]; then
    exit 0
fi
if [ -z "$cwd_file" ]; then
    printf 'stub yazi: --cwd-file ausente\n' >&2
    exit 2
fi
printf '%s\n' "$YAZI_STUB_CWD" > "$cwd_file"
STUB
        chmod +x "$tmpdir/yazibin/yazi"
        got_visit=$(env -i HOME="$tmpdir/yazihome" XDG_CONFIG_HOME="$tmpdir/yazihome/.config" \
            PATH="$tmpdir/yazibin:/usr/bin:/bin" TERM=xterm YAZI_STUB_CWD="$tmpdir/yazi-visited" \
            fish -i -c "source '$yazi_wrap'; source '$y_short'; cd '$tmpdir/yazi-start'; y /tmp; pwd" \
            2>/dev/null | tail -n 1)
        if [[ "$got_visit" == "$tmpdir/yazi-visited" ]]; then
            ok "fish y/yazi: ao sair com q o shell faz cd para o diretório visitado"
        else
            falhar "fish y/yazi: não fez cd automático (achou: $got_visit)"
            yazi_problem=1
        fi
        got_skip=$(env -i HOME="$tmpdir/yazihome" XDG_CONFIG_HOME="$tmpdir/yazihome/.config" \
            PATH="$tmpdir/yazibin:/usr/bin:/bin" TERM=xterm YAZI_STUB_CWD="$tmpdir/yazi-visited" \
            YAZI_STUB_SKIP=1 \
            fish -i -c "source '$yazi_wrap'; source '$y_short'; cd '$tmpdir/yazi-start'; y /tmp; pwd" \
            2>/dev/null | tail -n 1)
        if [[ "$got_skip" == "$tmpdir/yazi-start" ]]; then
            ok "fish y/yazi: saída sem cwd-file (Q) preserva o diretório do shell"
        else
            falhar "fish y/yazi: saída sem cwd-file mudou o diretório (achou: $got_skip)"
            yazi_problem=1
        fi
    else
        pend "fish yazi/y: sintaxe e cd automático não validados (fish ausente)"
    fi
    (( yazi_problem == 0 )) && ok "yazi: config Catppuccin Mocha, openers TUI, deploy e wrappers y/yazi ok"
fi

# --- kitty -----------------------------------------------------------------
kitty_conf="$repo/dotfiles/kitty/tfma.conf"
if [[ -r "$kitty_conf" ]]; then
    if command -v kitty >/dev/null 2>&1; then
        kitty_code='import os; from kitty.config import load_config; o=load_config(os.environ["TFMA_KITTY_CONF"]); print(o.background.as_sharp, o.foreground.as_sharp, o.font_family, o.shell, o.window_padding_width.top, o.window_padding_width.left, o.background_image[0] if o.background_image else "", o.background_image_layout)'
        if result=$(TFMA_KITTY_CONF="$kitty_conf" kitty +runpy "$kitty_code" 2>&1); then
            expected_bg="$HOME/.local/share/terminus/terminus-bg.png"
            if [[ "$result" == "#1e1e2e #cdd6f4 "*" 0 0 $expected_bg scaled" ]]; then
                ok "kitty -c: Mocha efetivo, sem padding e fundo Terminus scaled ($result)"
            else
                falhar "kitty -c não resultou em Mocha/sem padding/fundo scaled: $result"
            fi
        else
            falhar "kitty rejeitou dotfiles/kitty/tfma.conf: $result"
        fi
        kitty_static_problem=0
        for needle in \
            'window_padding_width 0' \
            'hide_window_decorations yes' \
            'tab_bar_style hidden' \
            'tab_bar_min_tabs 2' \
            'tab_bar_margin_width 0' \
            'tab_bar_margin_height 0 0' \
            'background_image ~/.local/share/terminus/terminus-bg.png' \
            'background_image_layout scaled' \
            'background_image_linear yes' \
            'map ctrl+shift+t send_key alt+t' \
            'map ctrl+shift+w send_key alt+w' \
            'map ctrl+shift+tab send_key alt+left' \
            'map ctrl+shift+left send_key alt+left' \
            'map ctrl+shift+right send_key alt+right' \
            'map super+tab send_key alt+right' \
            'map super+shift+tab send_key alt+left' \
            'map super+1 send_key alt+1' \
            'map super+9 send_key alt+9' \
            'map ctrl+c copy_or_noop' \
            'map XF86MonBrightnessUp launch --type=background /usr/bin/brightnessctl' \
            'map XF86MonBrightnessDown launch --type=background /usr/bin/brightnessctl' \
            'map XF86AudioRaiseVolume launch --type=background /usr/bin/wpctl' \
            'map XF86AudioLowerVolume launch --type=background /usr/bin/wpctl' \
            'map XF86AudioMute launch --type=background /usr/bin/wpctl' \
            'map XF86AudioMicMute launch --type=background /usr/bin/wpctl'; do
            if ! grep -Fq -- "$needle" "$kitty_conf"; then
                falhar "kitty tfma.conf: falta diretiva esperada: $needle"
                kitty_static_problem=1
            fi
        done
        (( kitty_static_problem == 0 )) && ok "kitty tfma.conf: sem padding/decoração, sem barra de abas do kitty, fundo Terminus e atalhos Ctrl+Shift/Super/Fn mapeados"

        if TFMA_KITTY_BG_TARGET="$tmpdir/terminus-bg.png" "$repo/scripts/deploy-kitty.sh" >"$tmpdir/kitty-deploy.log" 2>&1; then
            if cmp -s "$repo/dotfiles/kitty/terminus-bg.png" "$tmpdir/terminus-bg.png"; then
                ok "kitty deploy-kitty.sh: implanta a logo de fundo em destino isolado"
            else
                falhar "kitty deploy-kitty.sh: fundo implantado difere do versionado"
            fi
        else
            falhar "kitty deploy-kitty.sh falhou: $(tail -n 1 "$tmpdir/kitty-deploy.log" 2>/dev/null)"
        fi
    else
        pend "kitty: binário ausente; camada não validada"
    fi
fi

# --- tmux ------------------------------------------------------------------
tmux_conf="$repo/dotfiles/tmux/tmux.conf"
if [[ -r "$tmux_conf" ]]; then
    content=$(<"$tmux_conf")
    rendered=${content//__TFMA_SCRIPTS__/$repo/scripts}
    printf '%s\n' "$rendered" > "$tmpdir/tmux.conf"

    tmux_static_problem=0
    if grep -Fq '__TFMA_SCRIPTS__' "$tmpdir/tmux.conf"; then
        falhar "tmux.conf: token __TFMA_SCRIPTS__ não resolvido"
        tmux_static_problem=1
    fi
    for needle in \
        'set -g default-terminal "tmux-256color"' \
        'xterm-kitty:RGB' \
        'set -g allow-passthrough on' \
        'set -g status on' \
        'set -g status-position top' \
        'set -g default-shell "/usr/bin/fish"' \
        'set -g extended-keys on' \
        'unbind d' \
        'bind d new-window' \
        'bind -n M-t new-window' \
        'bind -n M-w if-shell -F' \
        'bind -n M-Left previous-window' \
        'bind -n M-Right next-window' \
        'bind -n M-1 run-shell' \
        'tmux-switch-window.sh 1' \
        'bind -n M-9 run-shell' \
        'tmux-switch-window.sh 9' \
        'bind -n M-S-1 run-shell' \
        'tmux-swap-window.sh 1' \
        'bind -n M-S-9 run-shell' \
        'tmux-swap-window.sh 9' \
        'status-volume.sh' \
        'status-brightness.sh' \
        'range=user|volume' \
        'range=user|brightness' \
        'range=user|shutdown' \
        'MouseDown1Status if-shell' \
        'tmux-status-click.sh' \
        'status-format[0]' \
        'set -g set-clipboard on' \
        'set -g copy-command "/usr/bin/wl-copy"' \
        'bind -T copy-mode C-c send-keys -X copy-pipe-and-cancel' \
        'bind -n C-v if-shell -F' \
        'tmux-paste-clipboard.sh' \
        'after-new-window' \
        'pane-command-started' \
        'after-select-window' \
        'tmux-empty-window.sh'; do
        if ! grep -Fq -- "$needle" "$tmpdir/tmux.conf"; then
            falhar "tmux.conf: falta diretiva esperada: $needle"
            tmux_static_problem=1
        fi
    done
    if (( tmux_static_problem == 0 )); then
        ok "tmux.conf: token resolvido e diretivas essenciais presentes"
    fi

    if command -v tmux >/dev/null 2>&1; then
        if tmux -L "$tmux_socket" -f "$tmpdir/tmux.conf" new-session -d -s check >/dev/null 2>&1; then
            term=$(tmux -L "$tmux_socket" show-options -gv default-terminal 2>/dev/null || true)
            passthrough=$(tmux -L "$tmux_socket" show-options -gv allow-passthrough 2>/dev/null || true)
            status_pos=$(tmux -L "$tmux_socket" show-options -gv status-position 2>/dev/null || true)
            shell=$(tmux -L "$tmux_socket" show-options -gv default-shell 2>/dev/null || true)
            if [[ "$term" == "tmux-256color" && "$passthrough" == "on" && "$status_pos" == "top" && "$shell" == "/usr/bin/fish" ]]; then
                ok "tmux: config aceita (default-terminal=$term, allow-passthrough=$passthrough, status-position=$status_pos, default-shell=$shell)"
            else
                falhar "tmux: opções efetivas inesperadas (default-terminal=$term, allow-passthrough=$passthrough, status-position=$status_pos, default-shell=$shell)"
            fi
            # Super+N precisa criar a janela N quando ela ainda não existe.
            if TFMA_TMUX_SOCKET="$tmux_socket" "$repo/scripts/tmux-switch-window.sh" 5 >/dev/null 2>&1 \
                && tmux -L "$tmux_socket" list-windows -F '#{window_index}' 2>/dev/null | grep -Fxq 5; then
                ok "tmux: Super+5 cria/seleciona a janela 5 quando ausente"
            else
                falhar "tmux: tmux-switch-window.sh não criou a janela 5 no servidor isolado"
            fi

            # Clique da barra: wrapper tmux() não pode entrar em recursão.
            mkdir -p "$tmpdir/fakebin"
            printf '#!/bin/sh\nexit 0\n' > "$tmpdir/fakebin/btop"
            printf '#!/bin/sh\nprintf colar-teste\n' > "$tmpdir/fakebin/wl-paste"
            chmod +x "$tmpdir/fakebin/btop" "$tmpdir/fakebin/wl-paste"
            fake_tmux="$tmpdir/fakebin/tmux"
            cat > "$fake_tmux" <<'FAKE'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$FAKE_TMUX_LOG"
if [[ "${1:-}" == load-buffer ]]; then
    for a in "$@"; do last=$a; done
    cp -- "$last" "$FAKE_TMUX_CAPTURE" 2>/dev/null || true
fi
FAKE
            chmod +x "$fake_tmux"
            click_log="$tmpdir/click.log"
            if PATH="$tmpdir/fakebin:$PATH" FAKE_TMUX_LOG="$click_log" \
                TFMA_TMUX_BIN="$fake_tmux" TFMA_BRIGHTNESSCTL=/bin/echo \
                "$repo/scripts/tmux-status-click.sh" battery /dev/pts/0 >/dev/null 2>&1 \
                && grep -Fq 'display-popup' "$click_log" \
                && grep -Fq '/dev/pts/0' "$click_log" \
                && grep -Fq 'btop' "$click_log"; then
                ok "tmux-status-click.sh: clique na bateria abre popup sem recursão"
            else
                falhar "tmux-status-click.sh: não despachou display-popup para btop"
            fi

            paste_log="$tmpdir/paste.log"
            paste_capture="$tmpdir/paste.capture"
            if PATH="$tmpdir/fakebin:$PATH" FAKE_TMUX_LOG="$paste_log" \
                FAKE_TMUX_CAPTURE="$paste_capture" TFMA_TMUX_BIN="$fake_tmux" \
                "$repo/scripts/tmux-paste-clipboard.sh" %1 >/dev/null 2>&1 \
                && grep -Fq 'load-buffer -b tfma-paste' "$paste_log" \
                && grep -Fq 'paste-buffer -p -b tfma-paste -t %1' "$paste_log" \
                && [[ "$(cat "$paste_capture" 2>/dev/null)" == "colar-teste" ]]; then
                ok "tmux-paste-clipboard.sh: lê wl-paste e cola com bracketed paste no painel"
            else
                falhar "tmux-paste-clipboard.sh: fluxo load-buffer/paste-buffer falhou no stub"
            fi

            # Janela vazia: nova janela sem comando é fechada ao sair dela;
            # depois de um comando (ou com split) permanece.
            if command -v fish >/dev/null 2>&1; then
                tmux -L "$tmux_socket" new-window -t check:6 >/dev/null 2>&1 || true
                sleep 0.5
                virgin=$(tmux -L "$tmux_socket" display-message -p -t check:6 '#{@tfma_virgin}' 2>/dev/null || true)
                tmux -L "$tmux_socket" select-window -t check:1 >/dev/null 2>&1 || true
                sleep 0.8
                still_there=$(tmux -L "$tmux_socket" list-windows -t check -F '#{window_index}' 2>/dev/null | grep -Fxq 6 && echo yes || echo no)
                if [[ "$virgin" == "1" && "$still_there" == "no" ]]; then
                    ok "tmux: janela nova sem comando fecha sozinha ao trocar de janela"
                else
                    falhar "tmux: janela virgem não fechou (virgin=$virgin still_there=$still_there)"
                fi

                tmux -L "$tmux_socket" new-window -t check:7 >/dev/null 2>&1 || true
                sleep 0.4
                tmux -L "$tmux_socket" send-keys -t check:7 'echo ok' Enter >/dev/null 2>&1 || true
                sleep 0.5
                tmux -L "$tmux_socket" select-window -t check:1 >/dev/null 2>&1 || true
                sleep 0.8
                if tmux -L "$tmux_socket" list-windows -t check -F '#{window_index}' 2>/dev/null | grep -Fxq 7; then
                    ok "tmux: janela que executou comando permanece aberta"
                else
                    falhar "tmux: janela usada foi fechada indevidamente"
                fi
            fi

            tmux -L "$tmux_socket" kill-server >/dev/null 2>&1 || true
        else
            tmux -L "$tmux_socket" kill-server >/dev/null 2>&1 || true
            falhar "tmux rejeitou a config renderizada (tfma-check)"
        fi
    else
        pend "tmux: parser não validado (binário ausente; instale pelo manifesto)"
    fi
fi

# --- SDDM entrypoint -------------------------------------------------------
sddm_conf="$repo/dotfiles/sddm/terminal-focus.desktop"
if [[ -r "$sddm_conf" ]]; then
    resolved="$kitty_conf"
    if [[ "$resolved" == *[[:space:]]* ]]; then
        resolved="\"$resolved\""
    fi
    content=$(<"$sddm_conf")
    rendered=${content//__TFMA_KITTY_CONFIG__/$resolved}
    printf '%s\n' "$rendered" > "$tmpdir/terminal-focus.desktop"

    sddm_problem=0
    if grep -Fq '__TFMA_KITTY_CONFIG__' "$tmpdir/terminal-focus.desktop"; then
        falhar "sddm .desktop: token __TFMA_KITTY_CONFIG__ não resolvido"
        sddm_problem=1
    fi
    if ! grep -Fq 'XKB_DEFAULT_LAYOUT=br XKB_DEFAULT_VARIANT=abnt2 XKB_DEFAULT_MODEL=pc105' "$tmpdir/terminal-focus.desktop"; then
        falhar "sddm .desktop: env de teclado ABNT2 ausente"
        sddm_problem=1
    fi
    if ! grep -Fq "kitty -c $resolved tmux new-session -A -s foco" "$tmpdir/terminal-focus.desktop"; then
        falhar "sddm .desktop: Exec não referencia kitty -c <camada> tmux new-session -A -s foco"
        sddm_problem=1
    fi

    if command -v desktop-file-validate >/dev/null 2>&1; then
        validation=$(desktop-file-validate "$tmpdir/terminal-focus.desktop" 2>&1) && vrc=0 || vrc=$?
        if (( vrc == 0 )); then
            (( sddm_problem == 0 )) && ok "sddm: .desktop válido"
        else
            unexpected=$(printf '%s\n' "$validation" | grep -v 'keys extending the format should start with "X-"' | grep -v '^$' || true)
            if [[ -z "$unexpected" ]]; then
                (( sddm_problem == 0 )) && ok "sddm: .desktop válido (só o falso positivo conhecido de DesktopNames)"
            else
                falhar "sddm: desktop-file-validate: $unexpected"
            fi
        fi
    else
        (( sddm_problem == 0 )) && ok "sddm: estrutura estática do .desktop ok"
        pend "sddm: desktop-file-validate ausente; validação de formato pendente"
    fi
fi

# --- elinks ----------------------------------------------------------------
elinks_conf="$repo/dotfiles/elinks/elinks.conf"
if [[ -r "$elinks_conf" ]]; then
    elinks_problem=0
    line_no=0
    while IFS= read -r line || [[ -n "$line" ]]; do
        line_no=$((line_no + 1))
        [[ "$line" =~ ^[[:space:]]*$ || "$line" =~ ^[[:space:]]*# ]] && continue
        if [[ ! "$line" =~ ^set\ [A-Za-z0-9_.-]+\ =\ (\"[^\"]*\"|[0-9]+)$ ]]; then
            falhar "elinks.conf:$line_no sintaxe inesperada: $line"
            elinks_problem=1
        fi
    done < "$elinks_conf"

    required_elinks=(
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
    for needle in "${required_elinks[@]}"; do
        if ! grep -Fqx -- "$needle" "$elinks_conf"; then
            falhar "elinks.conf: diretiva esperada ausente: $needle"
            elinks_problem=1
        fi
    done
    if grep -Eq '^set .*= "(white|blue)"' "$elinks_conf"; then
        falhar "elinks.conf: cor white/blue do padrão do ELinks ainda presente"
        elinks_problem=1
    fi
    if (( elinks_problem == 0 )); then
        ok "elinks.conf: estrutura estática, tema de UI Mocha e diretivas esperadas ok"
    fi

    if command -v elinks >/dev/null 2>&1; then
        mkdir -p "$tmpdir/elinks"
        cp -- "$elinks_conf" "$tmpdir/elinks/elinks.conf"
        output=$(elinks -config-dir "$tmpdir/elinks" -dump about:blank 2>&1) && erc=0 || erc=$?
        if (( erc == 0 )) && ! printf '%s\n' "$output" | grep -qiE 'parse error|syntax error|unknown option|bad value'; then
            ok "elinks: parser aceitou a config (diretório isolado)"
            printf '<html><body><a href="https://example.com">link</a> texto</body></html>\n' > "$tmpdir/elinks/t.html"
            color_out=$(elinks -config-dir "$tmpdir/elinks" -dump -dump-color-mode 4 "$tmpdir/elinks/t.html" 2>&1) || true
            if printf '%s\n' "$color_out" | grep -Fq $'\033[38;2;137;180;250m'; then
                ok "elinks: true color ativo e paleta Mocha aplicada (#89b4fa nos links)"
            else
                falhar "elinks: modo true color/paleta Mocha não aplicado no dump local"
            fi
        else
            falhar "elinks: config rejeitada: $output"
        fi
    else
        pend "elinks: parser não validado (binário ausente; instale pelo manifesto)"
    fi
fi

# --- dotctl (externo, somente leitura) -------------------------------------
dotctl_repo=${DOTFILES_REPO:-$HOME/dotctl}
dot_bin=""
if [[ -d "$dotctl_repo/.git" && -x "$dotctl_repo/dot" ]]; then
    dot_bin="$dotctl_repo/dot"
elif [[ -d "$dotctl_repo/.git" ]] && command -v dot >/dev/null 2>&1; then
    dot_bin=$(command -v dot)
fi

if [[ -z "$dot_bin" ]]; then
    pend "dotctl: repositório/comando dot não encontrado em $dotctl_repo"
elif (( EUID == 0 )); then
    pend "dotctl: dot check deve rodar como usuário comum, não root"
else
    dot_out="$tmpdir/dot-check.out"
    dot_err="$tmpdir/dot-check.err"
    if timeout 30 "$dot_bin" check >"$dot_out" 2>"$dot_err"; then
        ok "dotctl: dot check concluiu sem erros"
    else
        drc=$?
        avisar "dotctl: dot check retornou $drc (repo externo; TFMA não altera dotctl)"
        if [[ -s "$dot_out" ]]; then
            printf '           stdout: %s\n' "$(tail -n 1 "$dot_out")"
        fi
        if [[ -s "$dot_err" ]]; then
            printf '           stderr: %s\n' "$(tail -n 1 "$dot_err")"
        fi
    fi
fi

# --- resumo ----------------------------------------------------------------
printf '\n==> Resumo: %d ok, %d pendente(s), %d aviso(s), %d falha(s)\n' \
    "$n_ok" "$n_pend" "$n_warn" "$n_fail"

if (( n_fail > 0 )); then
    printf 'Falhas encontradas no repositório/configs; corrija antes de aplicar.\n' >&2
    exit 1
fi
if (( strict && n_pend + n_warn > 0 )); then
    printf 'Modo --strict: pendências/avisos contam como falha.\n' >&2
    exit 1
fi
exit 0
