# tmux

Destino (item 9): `~/.tmux.conf`, implantado com backup. O tmux é território livre do ArchHypr — nenhum arquivo dele é gerenciado pelo `dot`.

Configurações obrigatórias: `default-terminal tmux-256color`, feature `RGB` para `xterm-kitty`, `allow-passthrough on` (para yazi/icat/tdf), barra no rodapé via `status-format` e `Ctrl-b d` religado a `new-window`.

Os módulos da barra vêm de `scripts/status-*.sh`; o tmux só consome as strings curtas que eles imprimem.
