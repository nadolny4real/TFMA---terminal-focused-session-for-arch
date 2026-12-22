# Testes

Validação leve do TFMA (item 14), sem instalar nada e sem mexer em arquivos do dotctl.

## Uso

```bash
tests/check.sh            # pendências de ambiente não fazem o script falhar
tests/check.sh --strict   # qualquer pendência/aviso também conta como falha
```

Saída com `[OK]`, `[PENDENTE]`, `[AVISO]` e `[FALHA]`; termina com resumo. O código de saída é `1` quando há `[FALHA]` (ou qualquer pendência/aviso em `--strict`), `2` para opção inválida e `0` caso contrário.

## O que é verificado

- Arquivos obrigatórios, manifests oficiais/AUR (nomes válidos, sem duplicados, pacotes esperados, `lazysql`/`jdtls` fora do manifesto oficial) e sintaxe `bash -n`/permissão dos scripts.
- Comandos esperados no PATH (oficiais, AUR e `logout`/`shutdown` instalados em `/usr/local/bin` ou `TFMA_BIN_DIR`), incluindo `ytm`; ausentes viram `[PENDENTE]`, sem instalar nada.
- `scripts/logout` com stubs de `tmux` e `loginctl` (sem tocar no tmux real): dentro do Terminus encerra a sessão atual do tmux (`kill-session`), e sem `TMUX`/em outro desktop usa o fallback `loginctl terminate-session`.
- Módulo Python `dbus_fast` (MPRIS do `ytm-player`, pacote `python-dbus-fast`); ausente vira `[PENDENTE]`.
- Camada kitty com `kitty +runpy load_config` (confere `#1e1e2e`/`#cdd6f4`, fonte/shell, `background_image`/`cscaled` e `deploy-kitty.sh` implantando a logo de fundo em destino isolado), quando `kitty` existe; diretivas estáticas incluem `map ctrl+c copy_or_noop`.
- `fish tfma.fish`: sintaxe (`fish --no-execute`) quando `fish` existe, simulação de sessão SDDM/cage com `PATH` sem `~/.local/bin` para confirmar que o `whatscli` corrigido vence o `/usr/bin/whatscli`, presença do hook `fish_preexec`/`@tfma_virgin` e do wrapper `ytm` → janela `music`, a função `buscar` (sintaxe + DuckDuckGo Lite via elinks) e a função `search` (termos → Google, domínio/esquema/localhost → URL, `--split` repassado, com stub de `terminal-browser`).
- `yazi`: TOMLs (`yazi.toml`, `keymap.toml`, `theme.toml`, flavor Catppuccin Mocha e plugin `smart-enter` vendorizados) parseados com `tomllib`, presença dos openers TUI (`nvim`, `tdf`, `icat --hold`, `mpv`, `less`, sem `xdg-open`), `show_hidden`, `size_and_mtime`/`Linemode`, `suppress_preload`, `smart-enter` em `Enter`/`o` e extras de keymap; `deploy-yazi.sh` em destino isolado (`TFMA_YAZI_TARGET`, incluindo o plugin) e wrappers fish `yazi`/`y` com stub do binário: `q` com cwd-file faz `cd` para o diretório visitado e saída sem cwd-file (`Q`) preserva o diretório.
- `tmux.conf` renderizado com `__TFMA_SCRIPTS__` resolvido, ranges de mouse (`range=user|volume`, `brightness`, `shutdown`...), binding `MouseDown1Status`, clipboard (`set-clipboard on`, `copy-command`, `C-c` no copy-mode, `C-v`) e chamadas aos scripts; se `tmux` existe, sobe um servidor isolado (`-L tfma-check-$$`), confere `default-terminal`, `allow-passthrough`, `status-position`, `default-shell`, testa `tmux-switch-window.sh 5` criando a janela 5 ausente, valida `tmux-status-click.sh` e `tmux-paste-clipboard.sh` com stubs de `tmux`/`wl-paste`, e testa o ciclo de janela virgem (fecha ao trocar) versus janela usada (permanece).
- Entrypoint SDDM resolvido (caminho absoluto da camada kitty e `XKB_DEFAULT_*`) validado com `desktop-file-validate`, aceitando só o falso positivo conhecido de `DesktopNames`; avisa se `cage`/`tmux` estiverem ausentes.
- `elinks.conf`: estrutura estática, diretivas de true color/Catppuccin Mocha e tema completo de UI (`ui.colors.color.desktop/title/status/mainmenu/menu/dialog/tabs`), rejeitando `white`/`blue`; se `elinks` existe, parser em diretório isolado com `-config-dir` + dump de um link local confirmando `#89b4fa` em true color.
- `dot check` no dotctl (repo `~/dotctl` ou `DOTFILES_REPO`), somente leitura; falha externa/ausência do repo viram aviso/pendência, não `[FALHA]` do TFMA.

Nada aqui substitui o teste real de login no SDDM, acentos, preview de imagem dentro do tmux, cliques reais na barra e o pareamento por QR do `whatscli`; `tmux`/`elinks` ausentes no PATH deixam os respectivos parsers como `[PENDENTE]` até instalar os pacotes do manifesto. A criação de janela com `Super+N` foi validada em servidor tmux isolado e os cliques por injeção de mouse SGR; o QR do `whatscli` foi validado em pty com o binário compilado por `scripts/update-whatscli.sh`.
