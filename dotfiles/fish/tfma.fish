# TFMA: complementa o fish do dotctl (não altera conf.d/rice-arch.fish).
# A sessão SDDM/cage não herda ~/.local/bin no PATH; sem isto o fish encontra
# primeiro /usr/bin/whatscli (AUR antigo, com err-client-outdated) em vez do
# binário corrigido em ~/.local/bin/whatscli.
if status is-interactive
    if test -d "$HOME/.local/bin"; and not contains -- "$HOME/.local/bin" $PATH
        set -gx PATH "$HOME/.local/bin" $PATH
    end
end

# Marca a janela tmux como "usada" no primeiro comando do fish, inclusive
# builtins como cd/set; sem isso, a janela criada sem nenhum comando é fechada
# sozinha pelo tmux ao sair dela (scripts/tmux-empty-window.sh).
if status is-interactive; and set -q TMUX_PANE
    function __tfma_mark_window_used --on-event fish_preexec
        command tmux set-option -w -t "$TMUX_PANE" @tfma_virgin 0 2>/dev/null
    end
end

# O binário /usr/bin/ytm é um script Python; sem isto o tmux mostra "python"
# na aba. Enquanto o ytm roda, renomeia a janela para "music" e restaura o
# automatic-rename ao sair (funciona também em pane fora do tmux).
function ytm --wraps=/usr/bin/ytm --description 'ytm-player com janela tmux chamada music'
    if set -q TMUX_PANE
        set -l win (command tmux display-message -p -t "$TMUX_PANE" '#{window_id}' 2>/dev/null)
        if test -n "$win"
            command tmux set-option -w -t "$win" automatic-rename off 2>/dev/null
            command tmux rename-window -t "$win" music 2>/dev/null
            command /usr/bin/ytm $argv
            set -l ytm_status $status
            command tmux set-option -w -t "$win" automatic-rename on 2>/dev/null
            return $ytm_status
        end
    end
    command /usr/bin/ytm $argv
end
