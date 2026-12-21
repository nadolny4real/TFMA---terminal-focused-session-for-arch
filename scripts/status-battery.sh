#!/usr/bin/env bash
# Módulo da barra tmux: bateria. Read-only, não bloqueante, uma linha curta.
# Chamado por #(...); imprime glyph Nerd Font + capacidade.
set -uo pipefail

root=${TFMA_BATTERY_ROOT:-/sys/class/power_supply}

usage() {
    cat <<'EOF'
Uso: status-battery.sh

Lê /sys/class/power_supply/BAT* (ou TFMA_BATTERY_ROOT, para testes),
média de capacity e estado de carga. Nada é escrito e nenhum serviço
externo é consultado — seguro dentro de #(...) no tmux.

Glyphs:      por faixa;  quando carregando; N/A sem bateria.
EOF
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") ;;
    *) printf 'Erro: status-battery.sh não aceita argumentos.\n' >&2; exit 1 ;;
esac

glyph_full=$(printf '\uf240')
glyph_three=$(printf '\uf241')
glyph_half=$(printf '\uf242')
glyph_quarter=$(printf '\uf243')
glyph_empty=$(printf '\uf244')
glyph_bolt=$(printf '\uf0e7')

level_glyph() {
    local cap=$1
    if   (( cap >= 88 )); then printf '%s' "$glyph_full"
    elif (( cap >= 63 )); then printf '%s' "$glyph_three"
    elif (( cap >= 38 )); then printf '%s' "$glyph_half"
    elif (( cap >= 13 )); then printf '%s' "$glyph_quarter"
    else                       printf '%s' "$glyph_empty"
    fi
}

shopt -s nullglob
batteries=("$root"/BAT*)
shopt -u nullglob

if (( ${#batteries[@]} == 0 )); then
    printf '%s N/A\n' "$glyph_empty"
    exit 0
fi

sum=0 count=0 charging=0 full=0
for battery in "${batteries[@]}"; do
    capacity=""
    state=""
    [[ -r "$battery/capacity" ]] && IFS= read -r capacity < "$battery/capacity" || true
    [[ -r "$battery/status" ]]   && IFS= read -r state < "$battery/status" || true
    [[ "$capacity" =~ ^[0-9]+$ ]] || continue

    sum=$(( sum + capacity ))
    count=$(( count + 1 ))
    case "$state" in
        Charging) charging=1 ;;
        Full)     full=1 ;;
    esac
done

if (( count == 0 )); then
    printf '%s N/A\n' "$glyph_empty"
    exit 0
fi

percent=$(( sum / count ))
if   (( charging )); then printf '%s %d%%\n' "$glyph_bolt" "$percent"
elif (( full ));     then printf '%s %d%%\n' "$glyph_full" "$percent"
else                      printf '%s %d%%\n' "$(level_glyph "$percent")" "$percent"
fi
