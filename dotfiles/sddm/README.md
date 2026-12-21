# SDDM

Destino do entrypoint (item 11): `/usr/share/wayland-sessions/terminal-focus.desktop`, instalado com `sudo install`.

O `.desktop` versionado usa `env XKB_DEFAULT_LAYOUT=us XKB_DEFAULT_VARIANT=intl XKB_DEFAULT_MODEL=pc105` para dar US-International **somente** a esta sessão, e chama `cage -- kitty -c <caminho>/tfma.conf tmux new-session -A -s foco`.

Como `.desktop` não expande `$HOME`, o caminho absoluto da camada kitty é resolvido no deploy, não escrito à mão.

Rollback: escolher outra sessão no SDDM ou `sudo rm /usr/share/wayland-sessions/terminal-focus.desktop`.
