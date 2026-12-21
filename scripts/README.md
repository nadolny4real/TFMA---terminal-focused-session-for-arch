# Scripts

Scripts versionados do TFMA. Cada um tem um dono e um papel claro:

- `setup.sh` — **script universal**: orquestra instalação dos pacotes oficiais, AUR (se houver helper), `logout`/`shutdown`, `deploy-tmux`, `deploy-kitty`, `deploy-elinks`, `deploy-sddm` e `tests/check.sh`; `--check`/`--dry-run` só prevê, `--yes` pula confirmações, `--skip-aur` ignora o AUR; idempotente (pacotes ausentes e backups por timestamp) e nunca altera o dotctl/Neovim-IDE
- `install-packages.sh` (item 4) — compara `pacman -Qq` com o manifesto e instala só o que falta; `--check` só prevê, `--yes` pula a confirmação do `-Syu`
- `check-prerequisites.sh` (item 5) — reporta helper AUR, pacotes do manifesto AUR e serviços; `--install` só atua com helper e confirmação, `--yes` pula a confirmação (ainda exige helper), e sempre lembra o QR do `whatscli`
- `install-commands.sh` (item 6) — instala `shutdown`/`logout` em `/usr/local/bin` com `sudo install` (respeita `TFMA_BIN_DIR` para testes)
- `logout` (item 6) — `loginctl terminate-session` da sessão atual, sem confirmação
- `shutdown` (item 6) — confirmação, `systemctl poweroff` → sudo → `/usr/bin/shutdown`; `+MINUTOS` delega ao binário do sistema
- `status-battery.sh` (item 7) — média de `/sys/class/power_supply/BAT*`, glyph por faixa, bolt ao carregar, `N/A` sem bateria; `TFMA_BATTERY_ROOT` permite testar cenários
- `status-network.sh` (item 8) — `nmcli` via `timeout`, SSID do Wi-Fi ou `eth`/`off`
- `status-bluetooth.sh` (item 8) — `bluetoothctl` via `timeout`, `on [N]` / `off`
- `deploy-tmux.sh` (item 9) — troca `__TFMA_SCRIPTS__` pelo caminho absoluto, valida com servidor tmux isolado (`-L tfma-check`) e instala com backup
- `deploy-kitty.sh` (item 10) — valida a camada com `kitty +runpy load_config`, confirma o Mocha e imprime o comando de lançamento
- `deploy-sddm.sh` (item 11) — troca `__TFMA_KITTY_CONFIG__` pelo caminho absoluto, valida o `.desktop` com `desktop-file-validate` (ignorando só o falso positivo de `DesktopNames`), avisa binários ausentes e instala com backup
- `deploy-elinks.sh` (item 13) — implanta `~/.config/elinks/elinks.conf` (XDG do ELinks 0.20) com backup; valida a estrutura e, se `elinks` existir, testa o parser num diretório isolado (`-config-dir`)

Scripts de status devem ser **read-only**, não bloquear e imprimir uma linha curta com glyphs da Nerd Font já instalada. Nenhum script altera arquivos do dotctl.
