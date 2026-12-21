# kitty

Camada versionada (item 10): `tfma.conf`, carregada por `kitty -c <caminho>` no entrypoint do SDDM. `scripts/deploy-kitty.sh` valida e imprime o comando exato, sem copiar nada para `~/.config/kitty/`.

A camada começa com `include ~/.config/kitty/kitty.conf` para herdar Nerd Font, shell fish e `confirm_os_window_close 0`; depois sobrescreve `window_padding_width 0` (a sessão kiosk não usa o padding de 12/14 px do desktop, para a barra do tmux encostar no rodapé), `tab_bar_min_tabs 2` (esconde a barra de abas do kitty; as abas são as janelas do tmux) e o Catppuccin Mocha explícito. Também traduz os atalhos estilo navegador `Ctrl+Shift+T/W/Tab/Setas` para `Alt+...` via `send_key`, que o `tmux.conf` captura no root. Assim o `dot apply` e o `theme.sh` continuam sendo donos de `kitty.conf`/`colors.conf`, enquanto o TFMA garante Mocha fixo.

Validação já feita: `kitty +runpy` com `load_config` confirmou `#1e1e2e` / `#cdd6f4`, JetBrainsMono Nerd Font e `/usr/bin/fish` efetivos. O teste visual de `kitty +kitten icat` e do preview do yazi **dentro da sessão `foco`** segue manual — neste ambiente não há `/dev/tty`, e o icat falha só por isso.
