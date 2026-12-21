# Scripts

Scripts versionados do TFMA. Cada um tem um dono e um papel claro:

- `install-packages.sh` (item 4) — compara `pacman -Qq` com o manifesto e instala só o que falta; `--check` só prevê, `--yes` pula a confirmação do `-Syu`
- `install-commands.sh` (item 6) — instala `shutdown`/`logout` em `/usr/local/bin`
- `status-battery.sh`, `status-network.sh`, `status-bluetooth.sh` (itens 7–8) — módulos da barra
- `deploy-*.sh` (itens 9–11) — implantam as camadas com backup do destino

Scripts de status devem ser **read-only**, não bloquear e imprimir uma linha curta com glyphs da Nerd Font já instalada. Nenhum script altera arquivos do dotctl.
