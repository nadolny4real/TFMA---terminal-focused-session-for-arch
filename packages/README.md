# Pacotes

Manifestos declarativos. O TFMA não instala pacote "por costume": ele compara `pacman -Qq` com o manifesto e instala só o que falta com `pacman -Syu --needed` — o mesmo mecanismo do `dot update`.

Arquivos:

- `terminal-focus.txt` (item 4) — pacotes dos repos oficiais, instalados por `scripts/install-packages.sh`; inclui `wl-clipboard` (usado pelo `Ctrl+C`/`Ctrl+V` via `wl-copy`/`wl-paste`). O navegador principal, `terminal-browser`, é instalado fora do pacman em `~/.local/share/terminal-browser` (atalho `~/.local/bin/terminal-browser`, ver `search`).
- `terminal-focus-aur.txt` (item 5) — `bluetui`, `whatscli`, `ytm-player`, `tdf` e `lazysql`, checados por `scripts/check-prerequisites.sh` (instalação só com `--install`).

`jdtls` **não** entra no manifesto: ele é instalado pelo Mason através do extra `lang.java` do Neovim-IDE. `lazysql` também não entra: `pacman -Si lazysql` falha e o pacote só existe no AUR (`0.7.0-1`), então incluí-lo faria o `pacman -Syu --needed` quebrar. Pacotes AUR são pré-requisito checado, nunca instalados escondido.
