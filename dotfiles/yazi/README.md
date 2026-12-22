# Dotfiles do Yazi (Terminus)

Destino no `~/.config/yazi/` (tudo implantado por `scripts/deploy-yazi.sh`, com backup):

- `yazi.toml` — navegação e abertura. Mostra ocultos, ordena naturalmente (pastas primeiro) e usa `linemode = "size_and_mtime"`.
- `init.lua` — implementa a linha de tamanho + data (`size_and_mtime`), como `ls -lh`, e configura `smart-enter` com `open_multi = true`.
- `keymap.toml` — extras: `Enter`/`o` usam `smart-enter` (entra em diretório ou abre arquivo/selecionados), `E` edita no Neovim, `g p` vai a `~/PROJETOS`, `g a` às anotações.
- `theme.toml` + `flavors/catppuccin-mocha.yazi/` — Catppuccin Mocha vendorizado (não precisa de rede nem `ya pkg`).
- `plugins/smart-enter.yazi/` — plugin oficial `yazi-rs/plugins` vendorizado (MIT): `Enter` em pasta entra nela, em arquivo abre pelo opener TUI.
- `[tasks] suppress_preload = true` em `yazi.toml`: preloads não seguram a saída com diálogo de confirmação.
- `dotfiles/fish/functions/yazi.fish` e `y.fish` (implantados por `deploy-fish.sh`) — `y`/`yazi` abre o Yazi e, ao sair com `q`, o shell já está no diretório visitado (`Q` sai sem mudar o diretório).

O `[opener]`/`[open]` do `yazi.toml` manda texto/código para o `nvim`, PDF para o `tdf`, áudio para o `mpv --no-video` (em segundo plano), imagem para `kitty +kitten icat --hold` e o resto para o `less`. Nada usa `xdg-open`, então nenhuma janela gráfica abre fora do cage.

Validado por `tests/check.sh`: TOML parseado com `tomllib`, regras esperadas presentes (`nvim`, `tdf`, `mpv`, `icat`, sem `xdg-open`), flavor/plugin/init presentes e deploy isolado. A carga real do Yazi (Catppuccin Mocha, `smart-enter`, openers e `q`/`Q` nos wrappers) foi conferida manualmente em tmux isolado sem erro de parse.
