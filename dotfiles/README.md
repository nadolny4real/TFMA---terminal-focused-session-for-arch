# Camadas de configuração

Aqui vivem as versões canônicas das configs do TFMA. Isto **não** é um substituto de `~/.config`: cada arquivo é implantado por um script, com backup do destino anterior.

Regra de ouro: nada aqui sobrescreve arquivo gerenciado pelo `dot` — principalmente `~/.config/kitty/kitty.conf`, `kitty/colors.conf` e `conf.d/rice-arch.fish`.

Subpastas:

- `sddm/` — entrypoint da sessão (item 11)
- `tmux/` — multiplexador e barra (item 9)
- `kitty/` — camada de terminal carregada por `kitty -c` (item 10)
- `elinks/` — navegador TUI (item 13)
- `fish/` — `tfma.fish`, instalado em `~/.config/fish/conf.d/tfma.fish` (arquivo próprio do TFMA; nunca altera `conf.d/rice-arch.fish`)
