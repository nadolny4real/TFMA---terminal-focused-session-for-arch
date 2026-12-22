---
name: arch-terminal-focus-setup
description: "Guia a configuração e qualquer ajuste futuro da sessão pessoal \"Terminal Focus\" de João: uma sessão alternativa no SDDM do Arch Linux, isolada do desktop gráfico principal, rodando cage + kitty + tmux com uma stack 100% TUI/CLI (yazi, btop, nmtui, bluetui, pulsemixer, ytm-player, elinks, whatscli, lazygit, lazysql, Neovim-IDE universal com obsidian.nvim) para estudar e programar em C/Java/SQLite sem distrações no ThinkPad E14 Gen 2. Use esta skill sempre que João pedir ajuda para instalar, configurar, depurar ou expandir qualquer parte dessa sessão — repos TFMA/Neovim-IDE/dotctl, .desktop do SDDM, tmux.conf, camada kitty, scripts de status, comandos shutdown/logout, elinks.conf, Neovim/obsidian.nvim ou qualquer ferramenta do stack — mesmo que ele não diga explicitamente \"Terminal Focus\"."
compatibility: "Arch Linux (ou derivado compatível com pacman) com SDDM já configurado. Três repositórios pessoais com papéis distintos: TFMA (orquestração), Neovim-IDE (editor) e dotctl (desktop principal, via comando dot)."
---

# Terminal Focus — sessão TUI no Arch Linux (SDDM + cage + tmux)

## Contexto

João já tem Arch Linux instalado e funcionando com SDDM num Lenovo ThinkPad E14 Gen 2 (16 GB RAM). **Não crie uma nova instalação nem reparticione o disco** — esta skill só adiciona uma sessão alternativa ao lado da que já existe.

O objetivo é uma sessão chamada **Terminal Focus**: isolada do desktop gráfico completo, 100% TUI/CLI, pensada para estudar, programar em C/Java/SQLite e aprender o ecossistema de terminal sem distrações (YouTube, redes sociais, jogos). Cada ferramenta substitui uma distração específica — `ytm-player` no lugar do YouTube, `whatscli` no lugar do app/web do WhatsApp, `elinks` no lugar de um navegador completo — então, ao sugerir qualquer coisa nova, mantenha essa lógica: um app de terminal que cobre uma necessidade, sem abrir janela gráfica fora da sessão.

Identidade visual e de uso a preservar:
- **Catppuccin Mocha** fixo na camada kitty/sessão — não dependente do seletor de tema do desktop. Exceção deliberada: o Neovim-IDE segue o tema do dotctl (`current-theme`); `TFMA_NVIM_THEME` força Mocha quando preciso.
- Teclado **ABNT2** (`br`, `abnt2`, `pc105`), aplicado **somente** à sessão Terminal Focus.
- **Nerd Fonts** em tudo que exibe ícones/glyphs (`ttf-jetbrains-mono-nerd` já é declarado pelo dotctl; não duplique).
- Cores **24-bit** dentro e fora do tmux.
- Barra de status **sempre visível no topo**, com workspaces, relógio centralizado, bateria, internet, Bluetooth, volume, brilho e desligar — todos os módulos clicáveis (abrem `btop`/`nmtui`/`bluetui`/`pulsemixer`, menu de brilho ou desligam).
- **Fish** como shell padrão dos painéis tmux (autossugestão inline e completação com Tab).
- **Teclas Fn** do notebook (brilho, volume, mudo, mudo do microfone, mídia) tratadas pelo kitty via `brightnessctl`/`wpctl`/`playerctl`.
- **Copiar/colar** com `Ctrl+C` (copy-mode/seleção do kitty) e `Ctrl+V` (clipboard Wayland via `wl-clipboard`) dentro do tmux, preservando interrupção no shell e o `Ctrl+V` dos editores.
- **Janela nova sem nenhum comando** fechada sozinha ao sair dela; o `ytm` aparece como aba `music`; `elinks` sem branco/azul de UI; QR do `whatscli` cabe em painéis de 76+ colunas.

## Como ajudar

Seja direto, prático e técnico. Ao montar scripts ou configurações, explique o conceito e o porquê de cada passo em vez de despejar blocos gigantes — João quer entender o ecossistema de terminal, não só copiar e colar. **Antes de escrever em qualquer arquivo, verifique quem é o dono** (tabela abaixo). Nunca sobrescreva um arquivo gerenciado pelo `dot` para "resolver" algo daqui: a solução é uma camada própria do TFMA.

## Repositórios e fronteiras

| Repo | Caminho / remoto | Responsabilidade | Nunca fazer aqui |
| :--- | :--- | :--- | :--- |
| **TFMA** | `/home/nadolny/PROJETOS/terminal-focus-session` → `git@github.com:nadolny4real/TFMA---terminal-focused-session-for-arch.git` | Orquestração: manifesto de pacotes, `.desktop` do SDDM, `tmux.conf`, camada kitty, `scripts/status-*.sh`, `scripts/shutdown`/`logout`, README, validações. Deve ser fácil de clonar. | Editar `~/.config/kitty/kitty.conf`, `colors.conf`, arquivos do fish do rice ou o Neovim-IDE. |
| **Neovim-IDE** | `~/.config/nvim` → `git@github.com:nadolny4real/Neovim-IDE.git` | Editor universal: C (mantido), Java, notas do vault, leitura de PDFs, tema Mocha. Editar **diretamente**, em branch nova, com push para revisão. | Perder o diff local não commitado de `lua/plugins/code_runner.lua` (suporte a Makefile/alvo `run`/`./programa`, trabalho do T3). |
| **dotctl** | `~/dotctl` → `nadolny4real/dotctl` | Desktop principal e comando `dot` (`update`, `check`, `apply`, `publish`). É dono do `kitty.conf`, `colors.conf`, `conf.d/rice-arch.fish`, do tema do SDDM, do `keyd` e da instalação do Neovim-IDE. | Fazer o TFMA modificar estes arquivos. URLs já alinhadas para dotctl (item 3); o registro antigo fica só em `REVISAO.md`. |

Projeto renomeado para **dotctl**: diretório `~/dotctl`, remote `git@github.com:nadolny4real/dotctl.git`, e `dot`/`dot.fish` atualizados. As URLs `NadolnyJoao/...` foram corrigidas no item 3; se reaparecerem, corrigir em commit separado. O TFMA sempre referencia `nadolny4real/Neovim-IDE.git`.

## Roadmap revisado (decisões registradas)

| # | Decisão | Motivo |
| :--- | :--- | :--- |
| 1 | Pacotes em `packages/terminal-focus.txt` com checagem `pacman -Qq` + `pacman -Syu --needed`; `jdk21-openjdk` no manifesto; `jdtls` **via Mason**, não AUR. | Idempotente como o `dot update`; clone self-contained; evita dois LSPs. |
| 2 | `dotfiles/tmux/tmux.conf` versionado no TFMA e implantado em `~/.tmux.conf` com backup; `tmux-256color` + `xterm-kitty:RGB` + `allow-passthrough on`. | O tmux é território livre do dotctl; corrige true color e habilita o protocolo gráfico dentro da sessão. |
| 3 | ABNT2 via `env XKB_DEFAULT_LAYOUT=br XKB_DEFAULT_VARIANT=abnt2 XKB_DEFAULT_MODEL=pc105` no `.desktop`; sem `localectl`, sem keyd. | A máquina está em `br/abnt2`; mudar global alteraria o Hyprland. O keyd é global e seu `apply.sh` recusa divergência. |
| 4 | Camada `dotfiles/kitty/tfma.conf` carregada por `kitty -c <caminho>`; `include` da base do dotctl e Mocha explícito depois. | `kitty.conf`/`colors.conf` são do `dot apply`; o TFMA precisa de Mocha fixo e zero conflito. |
| 5 | Barra no **topo**: workspaces, relógio no meio, bateria, internet, Bluetooth, volume, brilho e desligar — via `status-format` (tmux ≥ 3.2) e `status-position top`. Cada módulo tem `range=user|...` clicável (`nmtui`, `bluetui`, `pulsemixer`, `btop`, menu de brilho, `shutdown --yes`). | Decisão do usuário (barra em cima); a barra de abas do kitty fica oculta para não duplicar. |
| 6 | `scripts/status-battery.sh` com glob `/sys/class/power_supply/BAT*`, capacidade + estado de carga e fallback; mesmo padrão para rede/Bluetooth/volume/brilho. | Nenhum `BATx` hardcoded; sobrevive a clone em outro hardware. |
| 7 | Neovim-IDE editado diretamente (branch + push) como editor universal; Java via extra `lang.java`/Mason, `obsidian.nvim` no vault `/home/nadolny/Anotacoes-com-Obsidian`, PDFs via `tdf`/`icat`. | Vontade de ter um editor único e versionado no próprio repo do editor. |
| 8 | `Ctrl-b d` desabilitado (religado a `new-window`); comandos explícitos `logout` e `shutdown` versionados no TFMA e instalados em `/usr/local/bin`. | Detach encerra kitty/cage; o usuário quer saída previsível em qualquer terminal. |
| 9 | Híbrido: TFMA automatiza o que é seu; AUR helper/pacotes AUR e pareamento do `whatscli` são pré-requisitos checados com aviso; serviços já `enabled` só são validados; rollback documentado. | Cumpre "tudo no TFMA" sem bagunçar o `dot` nem instalar dependências escondidas. |
| 10 | Copy/paste: `set-clipboard on` + `copy-command /usr/bin/wl-copy` + `copy-pipe-and-cancel` no `C-c` do copy-mode; root `C-v` chama `scripts/tmux-paste-clipboard.sh` (condicional: repassa a editores e ao copy-mode); kitty usa `map ctrl+c copy_or_noop`; `wl-clipboard` no manifesto. | Mouse/teclado copiam para Wayland sem quebrar `Ctrl+C` de interrupção; `Ctrl+V` cola bracketed paste no shell sem interferir em Vim/Neovim. |
| 11 | Janela virgem: hooks `after-new-window`/`pane-command-started`/`after-split-window`/`after-select-window` + marker `@tfma_virgin` via `scripts/tmux-empty-window.sh`; `conf.d/tfma.fish` cobre builtins do fish com `fish_preexec`. | Fecha janela criada e abandonada sem comando; não fecha janela usada, ativa ou dividida; não toca em `conf.d/rice-arch.fish` do dotctl. |
| 12 | Clique da barra usa `command "$tmux_bin"` no wrapper `tmux()` de `tmux-status-click.sh`. | `"$tmux_bin"` resolvia para `tmux` e o bash reencontrava a própria função (recursão infinita/SIGSEGV RC=139). |
| 13 | `elinks` fixa também `ui.colors.color.*` (desktop, title, status, menus, diálogos, tabs, clipboard, searched) e `transparency = 1`; deploy/testes rejeitam `white`/`blue`. | `document.colors.*` não pinta margens/título/menus; sem a UI theme o padrão branco/azul aparecia mesmo com `use_document_colors = 0`. |
| 14 | `whatscli` recebe `patches/whatscli/0003-full-width-qr.patch` e `conf.d/tfma.fish` define wrapper `ytm` → janela `music`. | QR só aparecia em ~192 colunas; expandir a página do QR sobre a sidebar o faz caber em 76+; `/usr/bin/ytm` é script Python e o tmux mostrava `python`. |
| 15 | Yazi com config versionada em `dotfiles/yazi/` (deploy próprio em `~/.config/yazi/`, flavor Catppuccin Mocha e plugin `smart-enter` vendorizados, sem `ya pkg`/rede) e wrappers fish `yazi`/`y`: `--cwd-file` + `builtin cd` ao sair com `q` (`Q` sai sem mudar), `show_hidden = true`, coluna `size_and_mtime` via `init.lua`, `suppress_preload = true`, openers TUI (`nvim`, `tdf`, `icat --hold`, `mpv --no-video`, `less`; nunca `xdg-open`), `Enter`/`o` via `smart-enter` (entra em diretório ou abre selecionados), extras `E`/`g p`/`g a`. | `yazi` puro estava menos útil que `cd`+`ls`: o wrapper transforma a saída em navegação real do shell; `smart-enter` evita o padrão de abrir pasta no editor; `suppress_preload` evita confirmação de saída por preload; openers mantêm tudo dentro do cage. `dotfiles/yazi/README.md` é do TFMA; nada do dotctl é tocado. |

## Stack de ferramentas

| Categoria | Ferramenta | Papel / origem |
| :--- | :--- | :--- |
| Display Manager | `sddm` | Já instalado; mantenha ativo no boot |
| Compositor kiosk | `cage` | Isola a sessão numa janela única |
| Terminal | `kitty` | GPU, Kitty Graphics Protocol; camada de config do TFMA via `-c` |
| Multiplexador / barra | `tmux` | Substitui a Waybar; barra no topo e gerencia janelas/painéis |
| Editor e notas | Neovim-IDE (LazyVim) | Universal: C, Java (`jdtls` via Mason), Markdown/`obsidian.nvim`, PDFs |
| Gerenciador de arquivos | `yazi` | `y`/`yazi` com preview Kitty, openers TUI e `cd` automático ao sair com `q` (config própria em `~/.config/yazi/`) |
| Monitoramento | `btop` | CPU, RAM, rede e processos |
| Rede (Wi-Fi) | `nmtui` | Já usa NetworkManager |
| Bluetooth | `bluetui` | TUI para parear/conectar dispositivos (AUR) |
| Áudio / volume | `pulsemixer` | Controle de volume e dispositivos |
| Música | `ytm-player` | YouTube Music direto no terminal (AUR) |
| Navegador | `terminal-browser` / `search` | Chromium no terminal; `search <url\|termos>` abre a URL ou pesquisa no Google |
| Navegador leve | `elinks` | Abas, menus, pesquisa via DuckDuckGo Lite (sem JS) |
| WhatsApp | `whatscli` | Cliente de mensagens em texto (AUR; exige vinculação pelo celular) |
| Git | `lazygit` | Commits no formato `task(location): short description` |
| Banco de dados / SQL | `lazysql` | Foco inicial em SQLite (compatível com Postgres/MySQL) |
| Imagens e PDFs | `kitty +kitten icat` e `tdf` | Visualização real via protocolo gráfico do Kitty (AUR para `tdf`) |
| Saída da sessão | `logout`, `shutdown` | Volta ao SDDM / desliga, em qualquer terminal |

## Fluxo de implementação

As fases dependem umas das outras. Nada desta seção deve ser executado antes de João pedir a implementação.

### Fase 0 — Repos

1. No TFMA: `git remote add origin git@github.com:nadolny4real/TFMA---terminal-focused-session-for-arch.git`, branch `main`, README explicando clonar → aplicar → entrar na sessão. Tudo versionado aqui.
2. Confirmar que `~/.config/nvim` tem `origin` `nadolny4real/Neovim-IDE.git`; não perder o diff de `code_runner.lua`.
3. Confirmar que o dotctl está em `~/dotctl` com remote `nadolny4real/dotctl.git` e que as URLs `NadolnyJoao/...` não voltaram (item 3 concluído).

### Fase 1 — Pacotes

Manifesto versionado `packages/terminal-focus.txt`:

```text
cage
kitty
tmux
yazi
btop
networkmanager
pulsemixer
fish
brightnessctl
wireplumber
playerctl
wl-clipboard
elinks
lazygit
jdk21-openjdk
python-dbus-fast
```

`lazysql` **não** entra no manifesto oficial: `pacman -Si lazysql` falha, o pacote só existe no AUR (`0.7.0-1`), e incluí-lo faria o `pacman -Syu --needed` quebrar. Vai para o bucket AUR abaixo. `python-dbus-fast` está no manifesto porque o `ytm-player` importa `dbus_fast` no MPRIS, mas o pacote AUR não o declarava como dependência; sem ele o app avisa que `dbus-fast`/mídia não está disponível.

Compare `pacman -Qq` com o manifesto e instale **só o que falta** com `sudo pacman -Syu --needed -- <pacotes>` — é o mesmo mecanismo do `dot update` e evita surpresas em reexecuções. `scripts/install-packages.sh` pede confirmação por padrão (o `-Syu` atualiza o sistema), oferece `--check` para prévia e `--yes` para pular. `jdtls` não entra aqui: o extra `lang.java` do LazyVim instala pelo Mason.

AUR: `packages/terminal-focus-aur.txt` declara os pacotes AUR e `scripts/check-prerequisites.sh` só reporta por padrão — `--install` exige helper (`yay`/`paru`) e confirmação. `bluetooth.service`, `pipewire.socket`, `pipewire-pulse.socket` e `wireplumber.service` já estão `enabled` — só validar, nunca re-habilitar. `whatscli` exige vinculação manual pelo celular (QR); o verificador sempre lembra isso. O AUR 1.1.6 (e o `whatscli-git` até `2dad103`) usa um `whatsmeow` antigo rejeitado com `err-client-outdated`; `scripts/update-whatscli.sh` (requer `go`) aplica `patches/whatscli/0001`/`0002` do PR #142 mais o `0003-full-width-qr.patch` local e instala um binário atualizado em `~/.local/bin/whatscli` (prioridade no PATH); o QR cabe a partir de 76 colunas. `wl-clipboard` entra no manifesto oficial porque o clipboard do tmux/kitty usa `wl-copy`/`wl-paste`. O ambiente do SDDM/cage não herda `~/.local/bin` no `PATH`; `dotfiles/fish/tfma.fish` prepende `~/.local/bin` para o fish achar `~/.local/bin/whatscli` antes de `/usr/bin/whatscli` (validado em `tests/check.sh` com `env -i` simulando o `PATH` mínimo).

### Fase 2 — Entrada no SDDM

`dotfiles/sddm/terminal-focus.desktop` versionado no TFMA, implantado em `/usr/share/wayland-sessions/terminal-focus.desktop` com `sudo install`:

```ini
[Desktop Entry]
Name=Terminal Focus
Comment=Sessão focada em terminal sem interface gráfica completa
Exec=env XKB_DEFAULT_LAYOUT=br XKB_DEFAULT_VARIANT=abnt2 XKB_DEFAULT_MODEL=pc105 cage -- kitty -c <caminhoabsoluto>/tfma.conf tmux new-session -A -s foco
Type=Application
DesktopNames=cage
```

O caminho absoluto da camada kitty é resolvido por `scripts/deploy-sddm.sh` (token `__TFMA_KITTY_CONFIG__`), porque `.desktop` não expande `$HOME`; com espaços no caminho, o script aplica aspas no `Exec`. O deploy valida com `desktop-file-validate`, aceitando **apenas** o falso positivo de `DesktopNames` — o mesmo erro aparece nos `.desktop` oficiais de `sway`/`hyprland` — e avisa se `cage` ou `tmux` estiverem ausentes. O `env XKB_DEFAULT_*` dá ABNT2 só a esta sessão, sem `localectl` e sem tocar no `keyd`.

Valide fazendo logout, escolhendo "Terminal Focus" no SDDM, digitando acentos no kitty e conferindo a sessão `foco`. Se falhar: entre no Hyprland pelo menu do SDDM; para remover a opção, `sudo rm /usr/share/wayland-sessions/terminal-focus.desktop`; diagnóstico com `journalctl -b -u sddm`.

### Fase 3 — tmux e saída

`dotfiles/tmux/tmux.conf` versionado, implantado em `~/.tmux.conf` por `scripts/deploy-tmux.sh` com backup. O deploy troca o token `__TFMA_SCRIPTS__` pelo caminho absoluto dos scripts (porque `#(...)` não expande `$HOME`) e valida com um servidor isolado `tmux -L tfma-check`, sem tocar na sessão do usuário. Pontos obrigatórios:

- `set -g default-terminal "tmux-256color"` e `terminal-features` com `xterm-kitty:RGB` (equivalente legado: `terminal-overrides ...,Tc`) — sem isso, true color morre dentro do tmux.
- `set -g allow-passthrough on` — necessário para `yazi`, `icat` e `tdf` desenharem imagens através do tmux.
- `status on`, `status-interval 5`, `status-position top`, estilo Catppuccin Mocha, barra sempre visível.
- `default-shell /usr/bin/fish`: painéis abrem fish (autossugestão inline do histórico e Tab completions). `M-1`…`M-9` chamam `scripts/tmux-switch-window.sh N`: selecionam a janela N ou criam com `new-window -t N` se não existir; `Super+Tab`/`Super+Shift+Tab` caem em `M-Right`/`M-Left`.
- `status-format[0]` com workspaces via `#{W:...}` à esquerda, relógio `%H:%M` centralizado via `#[align=centre]` e os módulos bateria/rede/Bluetooth/volume/brilho/desligar à direita. `status-left`/`status-right` ficam definidos como fallback: em tmux < 3.2 a opção de array é ignorada e o relógio centralizado fica indisponível — avise.
- Ranges de mouse: `range=window|#{window_index}` nas janelas e `range=user|battery|network|bluetooth|volume|brightness|shutdown` nos módulos. O binding root `MouseDown1Status if-shell -F '#{==:#{mouse_status_range},window}' { switch-client -t = } { run-shell -b '... tmux-status-click.sh range client' }` preserva o clique em janela e despacha para `scripts/tmux-status-click.sh`: popups `btop`/`nmtui`/`bluetui`/`pulsemixer`, `display-menu` de brilho (`brightnessctl set ...`) ou `shutdown --yes`. `Ctrl-b Q` chama `shutdown --yes` e `Ctrl-b L` chama `logout`, ambos protegidos por `confirm-before`.
- `status-battery.sh` usa glob `BAT*`, faz média quando há várias baterias, escolhe o glyph por faixa, mostra bolt ao carregar e `N/A` sem bateria. `TFMA_BATTERY_ROOT` aponta para uma raiz falsa nos testes. `status-network.sh` (`nmcli`), `status-bluetooth.sh` (`bluetoothctl`), `status-volume.sh` (`wpctl get-volume`) e `status-brightness.sh` (`brightnessctl -m`) usam `timeout` para jamais bloquear o tmux; `TFMA_NMCLI`, `TFMA_BLUETOOTHCTL`, `TFMA_WPCTL`, `TFMA_BRIGHTNESSCTL` e `TFMA_STATUS_TIMEOUT` permitem testar offline. Todos são read-only e imprimem uma linha curta, porque o tmux os chama a cada `status-interval`.
- Clipboard: `set -g set-clipboard on`, `set -g copy-command "/usr/bin/wl-copy"`, `bind -T copy-mode C-c send-keys -X copy-pipe-and-cancel` (e `copy-mode-vi`), e `bind -n C-v if-shell -F '#{||:#{pane_in_mode},#{m/r:^(nvim|vim|vi|nano|emacs)$,#{pane_current_command}}}' 'send-keys C-v' 'run-shell ".../tmux-paste-clipboard.sh #{pane_id}"'`. O script lê `wl-paste --no-newline` (fallback `xclip`), usa buffer nomeado `tfma-paste` e `paste-buffer -p` com bracketed paste.
- Janelas vazias: hooks globais `after-new-window` (`tmux-empty-window.sh new #{window_id}`), `pane-command-started` (`used #{hook_pane}`), `after-split-window` (`used #{pane_id}`) e `after-select-window` (`reap #{q:session_id}` — usar `q:` porque `#{session_id}` literal vira `$0` e o shell expande para `sh`; sem `q:` o reap recebia `sid=sh`). `@tfma_virgin=1` só fecha janela inativa, de um painel e sem comando; builtins do fish são cobertos por `scripts/deploy-fish.sh` → `~/.config/fish/conf.d/tfma.fish` (`fish_preexec`).
- `unbind d` / `bind d new-window`: `Ctrl-b d` encerraria o kitty e o cage, devolvendo ao SDDM sem querer.
- `set -g update-environment` deve preservar as variáveis do kitty usadas na detecção do protocolo gráfico; validar na prática.

Saída explícita: `scripts/shutdown` e `scripts/logout` versionados e instalados por `scripts/install-commands.sh` em `/usr/local/bin` com `sudo install -m 755` (porque `~/.local/bin` **não está no PATH** desta máquina). `logout` encerra a sessão atual do tmux (fazendo kitty/cage saírem com código 0, o que o SDDM reconhece como logout normal); fora do Terminus, cai em `loginctl terminate-session "$XDG_SESSION_ID"` (com fallback para a sessão com seat do usuário), sem confirmação. **Não usar `loginctl terminate-session` dentro do Terminus:** ele mata o `sddm-helper` na sessão logind com SIGTERM, o SDDM registra `Process crashed` e não reabre o greeter (a tela fica presa). `shutdown` pede confirmação, tenta `systemctl poweroff` → `sudo systemctl poweroff` → `/usr/bin/shutdown now`; com `+MINUTOS`/`now`, delega direto a `/usr/bin/shutdown "$@"`. **`loginctl poweroff` não existe** neste systemd 262 — não usar. Testar autorização (polkit) dentro do cage, que não tem agente gráfico. Em bash *login*, o builtin `logout` tem prioridade: usar `command logout`.

### Fase 4 — kitty

`dotfiles/kitty/tfma.conf` versionado, carregado por `kitty -c`. Começa com `include ~/.config/kitty/kitty.conf` para herdar `JetBrainsMono Nerd Font`, `shell /usr/bin/fish` e `confirm_os_window_close 0`; depois sobrescreve `window_padding_width 0` (a sessão kiosk não usa o padding 12/14 px do desktop), `hide_window_decorations yes` (sem isso o cage força CSD e o kitty reserva 38 px de barra de título, deixando a faixa preta embaixo), `tab_bar_style hidden` + `tab_bar_min_tabs 2` + margens `0` (esconde a barra de abas do kitty; as abas são as janelas do tmux) e os mapeamentos `ctrl+shift+t/w/tab/setas` via `send_key alt+...`, que o `tmux.conf` captura no root (`M-t`, `M-w` com guarda na última janela, `M-Left`, `M-Right`, `M-Up`, `M-Down`) para criar/fechar/alternar janelas. Também fixa a paleta Mocha explícita (base `1e1e2e`, texto `cdd6f4`, etc.). A logo **Terminus** fica como fundo discreto: `dotfiles/kitty/terminus-bg.png` é o PNG versionado com alfa reduzido a ~14%, `tfma.conf` usa `background_image ~/.local/share/terminus/terminus-bg.png`, `background_image_layout scaled` (PNG é um canvas 16:9 com a logo menor no canto inferior direito) e `background_image_linear yes`. Nunca escrever em `kitty.conf`/`colors.conf`: o `dot apply` e o `theme.sh` são os donos. `scripts/deploy-kitty.sh` valida a camada e implanta o PNG em `~/.local/share/terminus/` com backup (fora do `~/.config/kitty`), e imprime o comando de lançamento. O `kitten __watch_conf__` do kitty recarrega cores/mapeamentos ao salvar `tfma.conf`, mas `hide_window_decorations` e `background_image` só valem em processo kitty novo (relogin): em kitty 0.51.1 o reload de config não chama `set_background_image`.

Clipboard no kitty: `map ctrl+c copy_or_noop` copia a seleção própria do kitty quando existe e deixa o `Ctrl+C` passar como interrupção quando não há seleção.

Teclas Fn do ThinkPad: XF86MonBrightnessUp/Down → `brightnessctl set 5%±`; XF86AudioLowerVolume/RaiseVolume/Mute → `wpctl` no sink padrão; XF86AudioMicMute → mute do source; XF86AudioPlay/Pause/Stop/Next/Prev → `playerctl`. Usam `map XF86... launch --type=background /usr/bin/...`, porque o cage não tem daemon de mídia. `Super+Tab`/`Super+Shift+Tab`/`Super+1..9` são convertidos para `Alt+...` e capturados no root do tmux.

Validação automática já usada: `kitty +runpy` com `load_config` confirmou Mocha, fonte, shell e `window_padding_width` zerado; a árvore `keyboard_modes[''].keymap` confirma os `send_key alt+...` e os `launch` de brilho/volume/mídia; em `cage` headless com `grim`, a grade preenche a tela toda em `(24,24,37)` sem faixa preta do cage, com a barra no topo. O teste visual (`kitty +kitten icat <imagem>` e preview do yazi) precisa de uma sessão real: sem `/dev/tty` o icat falha com "Failed to open controlling terminal", o que **não** indica problema de config.

### Fase 5 — Neovim-IDE como editor universal

Implementado na branch `feat/universal-editor` do Neovim-IDE (push em `28053bd`), preservando o diff local de `code_runner.lua` como primeiro commit (`263ae92`). Mudanças:

- Extra `lazyvim.plugins.extras.lang.java` em `lazyvim.json`; `jdtls`, `java-debug-adapter` e `java-test` vêm do Mason, coerente com a Fase 1.
- `obsidian-nvim/obsidian.nvim` em `lua/plugins/obsidian.lua`, apontando para `/home/nadolny/Anotacoes-com-Obsidian`, configurável por `TFMA_OBSIDIAN_VAULT` (o repo correto é `obsidian-nvim/obsidian.nvim`, não `obsidianmd`).
- Tema: em vez de Mocha fixo, o Neovim segue o tema do dotctl (`~/.config/hypr/current-theme`) via `lua/plugins/dotctl-theme.lua`: `catppuccin` → `catppuccin-mocha`, `gruvbox` → `gruvbox`, `nord` → `nordfox`, `solitude` → `ashen`, fallback `catppuccin-mocha`; reaplica em `FocusGained`/`VimResume`/`LazyReload` (com `vim.schedule`, porque autocmds não são aninhados e o `ColorSchemePre` do lazy precisa rodar). `TFMA_NVIM_THEME` força outro colorscheme. O Mocha fixo fica na camada kitty (Fase 4).
- Manter C/C++ e o fluxo CMake existente; java já tem atalho de compilação/execução no `code_runner`, que agora também executa projetos com `Makefile` (`make` → `make run` ou `./programa`).
- PDFs e imagens: usar `tdf`/`kitty +kitten icat` a partir do terminal, sem plugin gráfico.
- Automatizado: `luac -p` e `nvim --headless` numa cópia da config com `install.missing = false` (valida tema inicial, troca dinâmica dos 4 temas, override, fallback, specs de Java/obsidian e vault; `lazy-lock.json` inalterado). Manual: `:Lazy`, `:Mason` (instalar `jdtls`/`java-debug-adapter`/`java-test`), `:checkhealth` (não conclui em headless), abrir um `.java` (LSP conectado), uma nota do vault e um `.db` no `lazysql`.

### Fase 6 — Ferramentas restantes

- **elinks** (`~/.config/elinks/elinks.conf` — o ELinks 0.20 do Arch segue XDG, não usa mais `~/.elinks/`): `dotfiles/elinks/elinks.conf` implantado com backup por `scripts/deploy-elinks.sh`; homepage `https://lite.duckduckgo.com/lite/` e smart prefixes `d` (DuckDuckGo Lite) e `aw` (Arch Wiki), usados como `d:termos` e `aw:termos` no diálogo `g`. O padrão de `terminal._template_.colors` é `0` (mono, tudo branco); a config fixa `4` (true color), `transparency = 1`, `document.colors.use_document_colors = 0`, a paleta Catppuccin Mocha dos documentos (texto `#cdd6f4`, fundo `#1e1e2e`, link `#89b4fa`, visitado `#cba6f7` etc.) e o tema completo de UI (`ui.colors.color.desktop/title/status/mainmenu/menu/dialog/tabs/clipboard/searched`). Sem as cores de UI, margens/título/menus voltam ao branco/azul padrão; deploy e testes rejeitam `white`/`blue`. O script confere a estrutura e, se o `elinks` estiver instalado, testa o parser e um dump local em true color (`#89b4fa` no link) com `-config-dir` isolado; o teste em pty não deve emitir `48;2;255;255;255` nem `38;2;0;0;255`.
- **yazi**: config própria versionada em `dotfiles/yazi/` (`yazi.toml`, `keymap.toml`, `theme.toml`, `init.lua`, flavor Catppuccin Mocha e plugin `smart-enter` vendorizados), implantada com backup por `scripts/deploy-yazi.sh` em `~/.config/yazi/` (`TFMA_YAZI_TARGET` para testes). O wrapper fish `yazi`/atalho `y` (em `dotfiles/fish/functions/`, implantados por `deploy-fish.sh`) usa `--cwd-file` e faz `cd` no diretório atual ao sair com `q`; `Q` sai sem mudar o diretório. A config mostra ocultos, usa `linemode = "size_and_mtime"` (implementado em `init.lua` como `ls -lh`), `suppress_preload = true` em `[tasks]`, `Enter`/`o` via `smart-enter` (`open_multi = true`: entra em diretório ou abre arquivo/selecionados) e openers TUI: texto/código no `nvim`, PDF no `tdf`, imagem no `kitty +kitten icat --hold`, áudio no `mpv --no-video` em segundo plano e o resto no `less`, sem `xdg-open`; extras de keymap: `E` edita no Neovim, `g p` vai a `~/PROJETOS`, `g a` às anotações. `tests/check.sh` valida os TOMLs com `tomllib`, presença dos openers/linemode/smart-enter/suppress_preload/keymap, deploy isolado (flavor+plugin) e wrappers fish com stub (cd automático versus `Q`).
- **nmtui/bluetui/pulsemixer/ytm-player/whatscli/lazygit/lazysql/btop**: usar direto; atalhos documentados no `README.md` raiz do TFMA. O pareamento do `whatscli` é manual: rode uma vez na sessão, escaneie o QR com o celular e deixe o processo no painel `media/docs`. Com o binário corrigido por `scripts/update-whatscli.sh` (patches 0001–0003), o QR é exibido em área própria, sem `err-client-outdated`, e cabe em painéis de 76 a 192 colunas (validado em pty; o pareamento real depende do celular).
- **ytm-player**: o binário é `ytm`; o MPRIS/teclas de mídia importa `dbus_fast` do pacote `python-dbus-fast` (já no manifesto). `ytm doctor --local` deve mostrar `MPRIS: available (dbus-fast OK...)`. O player não baixa a música inteira: resolve a URL com `yt-dlp` (~5–8 s por faixa, causa da lentidão ao trocar de música) e transmite pelo `mpv`; `ytm-player` cacheia URLs por 5 h e `prefetch_next` pré-resolve as próximas. `~/.cache/ytm-player/audio` só recebe downloads explícitos. O wrapper em `dotfiles/fish/tfma.fish` (instalado por `scripts/deploy-fish.sh` em `~/.config/fish/conf.d/tfma.fish`, sem tocar no `rice-arch.fish`) renomeia a janela tmux para `music` enquanto o `/usr/bin/ytm` (script Python) roda e garante `~/.local/bin` no começo do `PATH`.

### Fase 7 — Validação final

`scripts/setup.sh` é o script universal do TFMA (opcional aos passos manuais): orquestra pacotes oficiais, AUR via helper (se houver), `install-commands.sh`, `deploy-tmux.sh`, `deploy-fish.sh`, `deploy-kitty.sh`, `deploy-elinks.sh`, `deploy-yazi.sh`, `deploy-sddm.sh` e `tests/check.sh` (10 etapas), com `--check` (prévia read-only), `--yes` (sem confirmações) e `--skip-aur`. É idempotente para pacotes (só faltantes) e faz backup com timestamp dos destinos existentes; nunca altera dotctl nem Neovim-IDE. Falta de helper AUR não bloqueia o restante: avisa no fim para instalar os pacotes AUR depois.

`tests/check.sh` (item 14) automatiza a checagem leve e read-only: arquivos/manifests/scripts, comandos no PATH (ausentes = `[PENDENTE]`, incluindo `wl-copy`), módulo `dbus_fast`, sintaxe do `fish tfma.fish`/`buscar`/`search`/`y`/`yazi`, `yazi` (TOMLs via `tomllib`, flavor Mocha, openers TUI, deploy isolado e `cd` automático dos wrappers com stub), `kitty +runpy load_config` (incluindo `map ctrl+c copy_or_noop`), `tmux.conf` renderizado num servidor isolado (`-L tfma-check-$$`, incluindo `tmux-switch-window.sh 5` criando a janela ausente, stubs de `tmux-status-click.sh`/`tmux-paste-clipboard.sh` e ciclo de janela virgem que fecha versus janela usada que permanece), `.desktop` resolvido + `desktop-file-validate`, parser do `elinks` (tema de UI completo sem `white`/`blue`) e true color/paleta Mocha em dump local e `dot check` no dotctl. `--strict` transforma pendências/avisos em falha. Falha externa no `dot check` vira `[AVISO]` no check.sh (não `[FALHA]` do TFMA); o `dot` do dotctl foi corrigido em `e56a055` para limpar temporários no `EXIT` em vez de `trap RETURN` global.

Validação manual depois de instalar os pacotes: `dot check` antes de qualquer `dot apply`; `tmux source-file ~/.tmux.conf`; `kitty -c ...`; teste de imagem dentro do tmux; teste de `logout`/`shutdown` em horário seguro; confirmar que a troca de tema do desktop não afeta o Mocha da camada kitty e que o Neovim segue o `current-theme` do dotctl. Nada disso substitui o login real no SDDM — explique o resultado ao João.

## Layout padrão de janelas no tmux

Ao montar ou recriar a sessão `foco`:

1. **code** — Neovim-IDE aberto no projeto C/Java ou nas notas via `obsidian.nvim`
2. **run** — terminal livre para compilar, rodar e testar
3. **db/git** — tela dividida com `lazygit` e `lazysql`
4. **media/docs** — `elinks`, `ytm-player` ou `whatscli`, conforme a necessidade do momento

`exit` na última janela, `logout` ou `shutdown` encerram a sessão e devolvem ao SDDM/desligam. `Ctrl-b d` está desabilitado de propósito.
