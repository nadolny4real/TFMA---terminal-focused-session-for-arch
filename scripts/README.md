# Scripts

Scripts versionados do TFMA. Cada um tem um dono e um papel claro:

- `setup.sh` — **script universal**: orquestra instalação dos pacotes oficiais, AUR (se houver helper), `logout`/`shutdown`, `deploy-tmux`, `deploy-fish`, `deploy-kitty`, `deploy-elinks`, `deploy-chawan`, `deploy-sddm` e `tests/check.sh`; `--check`/`--dry-run` só prevê, `--yes` pula confirmações, `--skip-aur` ignora o AUR; idempotente (pacotes ausentes e backups por timestamp) e nunca altera o dotctl/Neovim-IDE
- `install-packages.sh` (item 4) — compara `pacman -Qq` com o manifesto e instala só o que falta; `--check` só prevê, `--yes` pula a confirmação do `-Syu`
- `check-prerequisites.sh` (item 5) — reporta helper AUR, pacotes do manifesto AUR e serviços; `--install` só atua com helper e confirmação, `--yes` pula a confirmação (ainda exige helper), e sempre lembra o QR do `whatscli`
- `install-commands.sh` (item 6) — instala `shutdown`/`logout` em `/usr/local/bin` com `sudo install` (respeita `TFMA_BIN_DIR` para testes)
- `logout` (item 6) — `loginctl terminate-session` da sessão atual, sem confirmação
- `shutdown` (item 6) — confirmação, `systemctl poweroff` → sudo → `/usr/bin/shutdown`; `+MINUTOS` delega ao binário do sistema
- `status-battery.sh` (item 7) — média de `/sys/class/power_supply/BAT*`, glyph por faixa, bolt ao carregar, `N/A` sem bateria; `TFMA_BATTERY_ROOT` permite testar cenários
- `status-network.sh` (item 8) — `nmcli` via `timeout`, SSID do Wi-Fi ou `eth`/`off`
- `status-bluetooth.sh` (item 8) — `bluetoothctl` via `timeout`, `on [N]` / `off`
- `status-volume.sh` — volume/mudo do sink padrão via `wpctl get-volume` com `timeout`, glyph de mudo/baixo/alto e percentual; `TFMA_WPCTL` e `TFMA_STATUS_TIMEOUT` para testes
- `status-brightness.sh` — percentual do backlight via `brightnessctl -m` com `timeout`, glyph de sol; `TFMA_BRIGHTNESSCTL` e `TFMA_STATUS_TIMEOUT` para testes
- `tmux-switch-window.sh` — usado por `M-1`…`M-9` (`Super+1`…`Super+9`): seleciona a janela N ou cria com `new-window -t N` se ainda não existir; valida 1–9 e aceita `TFMA_TMUX_SOCKET`/`TFMA_TMUX_BIN` para testes isolados
- `tmux-status-click.sh` — recebe `mouse_status_range` e `client_name` do binding `MouseDown1Status`: abre `nmtui`, `bluetui`, `pulsemixer` ou `btop` em `display-popup`, abre menu de brilho (`display-menu`) ou chama `shutdown --yes`; o wrapper `tmux()` usa `command` para não recursar sobre si mesmo quando `TFMA_TMUX_BIN=tmux`
- `tmux-paste-clipboard.sh` — chamado pelo `Ctrl+V` root do tmux: lê o clipboard com `wl-paste --no-newline` (fallback `xclip`), carrega um buffer nomeado `tfma-paste` e cola com bracketed paste (`paste-buffer -p`) no painel alvo
- `tmux-empty-window.sh` — `new <window_id>`/`used <pane_id>`/`reap <session_id>` para marcar e fechar janelas tmux recém-criadas sem nenhum comando; aceita `TFMA_TMUX_SOCKET`/`TFMA_TMUX_BIN`
- `deploy-tmux.sh` (item 9) — troca `__TFMA_SCRIPTS__` pelo caminho absoluto, valida com servidor tmux isolado (`-L tfma-check`) e instala com backup
- `deploy-fish.sh` — implanta `dotfiles/fish/tfma.fish` em `~/.config/fish/conf.d/tfma.fish` com backup (`TFMA_FISH_TARGET` para testes), valida a sintaxe com `fish --no-execute` e nunca toca em `conf.d/rice-arch.fish`; o arquivo prepende `~/.local/bin` ao `PATH` (para o `whatscli` corrigido vencer o `/usr/bin/whatscli` do AUR), marca janela usada no `fish_preexec` e envolve o `ytm` para a aba `music`; também implanta `dotfiles/fish/functions/buscar.fish` em `~/.config/fish/functions/buscar.fish` (`TFMA_FISH_FUNCTION_TARGET` para testes), a função `buscar` que abre o DuckDuckGo Lite no elinks
- `deploy-kitty.sh` (item 10) — valida a camada com `kitty +runpy load_config`, confirma o Mocha e imprime o comando de lançamento
- `deploy-sddm.sh` (item 11) — troca `__TFMA_KITTY_CONFIG__` pelo caminho absoluto, valida o `.desktop` com `desktop-file-validate` (ignorando só o falso positivo de `DesktopNames`), avisa binários ausentes e instala com backup
- `deploy-elinks.sh` (item 13) — implanta `~/.config/elinks/elinks.conf` (XDG do ELinks 0.20) com backup; valida a estrutura e, se `elinks` existir, testa o parser e o true color/paleta Mocha com um link local em diretório isolado (`-config-dir`)
- `deploy-chawan.sh` — implanta `dotfiles/chawan/config.toml` em `~/.config/chawan/config.toml` com backup; mantém CSS/imagens, habilita JavaScript no GitHub/GitHub Docs e o desliga nos demais sites; valida o carregamento com `cha --dump about:chawan`
- `update-whatscli.sh` — clona o upstream no commit fixo `2dad103`, aplica os patches de `patches/whatscli/` (whatsmeow atualizado, QR melhorado e área do QR em largura total), compila com Go e instala em `~/.local/bin/whatscli`; `TFMA_INSTALL_DIR`, `TFMA_WHATSCLI_REPO` e `TFMA_WHATSCLI_COMMIT` permitem testar sem tocar no binário real

Scripts de status devem ser **read-only**, não bloquear e imprimir uma linha curta com glyphs da Nerd Font já instalada (os de volume e brilho usam `timeout`). Nenhum script altera arquivos do dotctl. Os patches do `whatscli` ficam versionados em `patches/whatscli/` com a proveniência documentada no README de lá.
