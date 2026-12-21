# tmux

Destino (item 9): `~/.tmux.conf`, implantado por `scripts/deploy-tmux.sh` com backup. O tmux é território livre do dotctl — nenhum arquivo dele é gerenciado pelo `dot`.

Configurações presentes: `default-terminal tmux-256color`, `terminal-features xterm-kitty:RGB` (mais `terminal-overrides` legado), `allow-passthrough on` (para yazi/icat/tdf), `update-environment` com as variáveis do kitty e `Ctrl-b d` religado a `new-window`.

Barra no rodapé: `status-format[0]` (tmux ≥ 3.2) coloca sessão/workspaces à esquerda, `%H:%M` no centro e os módulos à direita; `status-left`/`status-right` servem de fallback em versões antigas, onde o relógio centralizado fica indisponível. A camada kitty do TFMA zera `window_padding_width` para a barra encostar na borda inferior. Atalhos estilo navegador: `Ctrl+Shift+T` cria janela, `Ctrl+Shift+W` fecha (com guarda: não derruba a última), `Ctrl+Shift+Tab`/`Left`/`Up` volta, `Ctrl+Shift+Right`/`Down` avança (o kitty reenvia como `Alt+...` e o tmux captura no root); `Ctrl-b c` e `Ctrl-b d` também criam janela. Os módulos vêm de `scripts/status-*.sh` e o token `__TFMA_SCRIPTS__` é trocado pelo caminho absoluto no deploy. `Ctrl-b Q` desliga e `Ctrl-b L` encerra a sessão, ambos com confirmação do tmux.
