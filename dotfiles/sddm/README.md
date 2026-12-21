# SDDM

Destino do entrypoint (item 11): `/usr/share/wayland-sessions/terminal-focus.desktop`, instalado por `scripts/deploy-sddm.sh` com backup (`TFMA_SESSION_DIR` permite testar em outro diretório).

O `.desktop` versionado usa `env XKB_DEFAULT_LAYOUT=us XKB_DEFAULT_VARIANT=intl XKB_DEFAULT_MODEL=pc105` para dar US-International **somente** a esta sessão, e chama `cage -- kitty -c <caminho>/tfma.conf tmux new-session -A -s foco`.

Como `.desktop` não expande `$HOME`, o deploy troca `__TFMA_KITTY_CONFIG__` pelo caminho absoluto da camada kitty — não escrito à mão. Se o clone tiver espaços no caminho, o script aplica as aspas exigidas pelo `Exec`.

`desktop-file-validate` acusa apenas `DesktopNames` (o mesmo erro ocorre nos `.desktop` oficiais de `sway` e `hyprland`); qualquer outro problema aborta o deploy. O script também avisa se `cage` ou `tmux` ainda não estiverem instalados.

Rollback: escolher outra sessão no SDDM ou `sudo rm /usr/share/wayland-sessions/terminal-focus.desktop`. Diagnóstico: `journalctl -b -u sddm`.
