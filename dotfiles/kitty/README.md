# kitty

Destino lógico (item 10): `dotfiles/kitty/tfma.conf`, carregado por `kitty -c <caminho>` no entrypoint do SDDM.

A camada começa com `include ~/.config/kitty/kitty.conf` para herdar Nerd Font, shell fish e `confirm_os_window_close 0`; depois sobrescreve com Catppuccin Mocha explícito. Assim o `dot apply` e o `theme.sh` continuam sendo donos de `kitty.conf`/`colors.conf`, enquanto o TFMA garante Mocha fixo.

Validação: `kitty +kitten icat` e preview do yazi dentro da sessão `foco`.
