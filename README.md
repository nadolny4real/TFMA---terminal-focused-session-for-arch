# TFMA — Terminal Focus para Arch Linux

Sessão alternativa de **terminal puro** para o SDDM do ThinkPad E14 Gen 2: `cage` → `kitty` → `tmux`, com uma stack 100% TUI/CLI para estudar, programar em C/Java/SQLite e ler notas/PDFs sem distrações.

> **Estado atual:** roadmap 1–15 concluído e publicado em `main`, seguido das melhorias 16–24 e da configuração de navegadores TUI para estudo. A sessão real no SDDM, o pareamento por QR e os plugins do Neovim-IDE continuam etapas manuais; o checklist no fim mostra o que já foi feito.

Repositório:

```bash
git clone git@github.com:nadolny4real/TFMA---terminal-focused-session-for-arch.git
cd TFMA---terminal-focused-session-for-arch
```

Branch principal: `main`.

## O que esta sessão é

Cada ferramenta substitui uma distração específica: `ytm-player` no lugar do YouTube, `whatscli` no lugar do app/web do WhatsApp, `terminal-browser` para sites modernos e `elinks` para navegar em texto sem abrir uma janela gráfica fora do kiosk.

Identidade a preservar em qualquer ajuste:

- **Catppuccin Mocha** fixo na camada kitty/tmux, mesmo que o tema do desktop mude; o Neovim-IDE segue o `current-theme` do dotctl (exceção deliberada, com `TFMA_NVIM_THEME` para forçar Mocha).
- **ABNT2** (`br`, `abnt2`, `pc105`) aplicado **somente** a esta sessão, via `XKB_DEFAULT_*` no entrypoint — sem `localectl`, sem mexer no `keyd`.
- **Nerd Fonts** nos glyphs (`ttf-jetbrains-mono-nerd` já é declarado pelo dotctl).
- **24-bit** dentro e fora do tmux (`tmux-256color` + `xterm-kitty:RGB`).
- Barra no **topo**, sempre visível e encostada na borda: workspaces, relógio centralizado, bateria, internet, Bluetooth, volume, brilho e desligar — todos os módulos clicáveis. A camada kitty zera o padding (`window_padding_width 0`) e oculta as decorações para não sobrar faixa preta do cage; o `status-position top` deixa a barra em cima.
- **Shell fish** nos painéis do tmux, com autossugestão inline do histórico (autocomplete) e completações com `Tab`.
- **Teclas de função (Fn)** do notebook: brilho, volume, mudo, mudo do microfone e controles de mídia via `brightnessctl`, `wpctl` e `playerctl`.

Todas as decisões e o porquê de cada uma estão na skill: `.opencode/skills/arch-terminal-focus-setup/SKILL.md`. Use-a antes de alterar qualquer config.

## Três repos, fronteiras distintas

| Repo | Caminho / remoto | Responsabilidade |
| :--- | :--- | :--- |
| **TFMA** (este) | `git@github.com:nadolny4real/TFMA---terminal-focused-session-for-arch.git` | Orquestração: manifesto de pacotes, `.desktop` do SDDM, `tmux.conf`, camada kitty, scripts de status, comandos de saída, README e validações. |
| **Neovim-IDE** | `~/.config/nvim` → `git@github.com:nadolny4real/Neovim-IDE.git` | Editor universal: C (mantido), Java, notas do vault e PDFs. Será editado diretamente em branch nova. |
| **dotctl** | `~/dotctl` → `nadolny4real/dotctl` | Desktop principal e comando `dot`. É dono de `kitty.conf`, `kitty/colors.conf`, `conf.d/rice-arch.fish`, tema do SDDM, `keyd` e da instalação inicial do Neovim-IDE. |

Regra de ouro: **o TFMA complementa, nunca sobrescreve** arquivo gerenciado pelo `dot`. Quando os dois precisam da mesma coisa (fonte, kitty, Neovim), o TFMA usa uma camada própria ou referencia o repo irmão.

### Nomenclatura e URLs

O projeto antes chamado `ArchHypr_Dotfiles` foi renomeado para **dotctl**: diretório `~/dotctl`, remote `git@github.com:nadolny4real/dotctl.git`, e `dot`/`dot.fish` já usam esse nome. As URLs antigas `NadolnyJoao/...` foram corrigidas no item 3; a única ocorrência restante é histórica, em `REVISAO.md`. Não reintroduza o nome antigo nas configs ativas.

## Pré-requisitos

- Arch Linux funcional, SDDM ativo, usuário comum com `sudo` e rede.
- `git`, `pacman` e, para os pacotes AUR, um helper (`yay`/`paru`). **Não há helper instalado nesta máquina** — o verificador do TFMA detecta e avisa, não instala escondido.
- Pacotes oficiais do manifesto `packages/terminal-focus.txt`: `cage`, `kitty`, `tmux`, `yazi`, `btop`, `networkmanager`, `pulsemixer`, `fish`, `brightnessctl`, `wireplumber`, `playerctl`, `wl-clipboard` (copiar/colar no Wayland), `elinks`, `lazygit`, `jdk21-openjdk`, `python-dbus-fast` (MPRIS do `ytm-player`).
- AUR (`packages/terminal-focus-aur.txt`): `bluetui`, `whatscli`, `ytm-player`, `tdf` e `lazysql`. `lazysql` não está nos repos oficiais — `pacman -Si lazysql` falha. O `jdtls` **não** vem do AUR: é instalado pelo Mason através do extra `lang.java` do LazyVim.
- `scripts/install-packages.sh --check` mostra o que falta sem instalar; a execução normal pede confirmação antes do `-Syu`.
- `scripts/check-prerequisites.sh` reporta helper, pacotes AUR e serviços; `--install` só atua com helper presente e confirmação explícita.
- Serviços `bluetooth.service`, `pipewire.socket`, `pipewire-pulse.socket` e `wireplumber.service` já estão `enabled` — são validados, não re-habilitados.

Vinculação do `whatscli`: rode `whatscli` uma vez dentro da sessão `foco`, escaneie o QR com o WhatsApp do celular e deixe o processo no painel `media/docs`. É a única etapa que nenhum script pode fazer; o verificador lembra isso ao final. O pacote AUR 1.1.6 usa um `whatsmeow` antigo que o WhatsApp rejeita com `err-client-outdated`; depois de instalar o AUR, rode `scripts/update-whatscli.sh` (requer `go` e acesso à rede) para compilar o TFMA com os patches de `patches/whatscli/` em `~/.local/bin/whatscli`, que tem prioridade no PATH. O patch `0003-full-width-qr.patch` expande a área do QR sobre a sidebar enquanto ele está visível, então o código cabe a partir de 76 colunas (antes só aparecia em ~192). O `conf.d/tfma.fish` também garante `~/.local/bin` no começo do `PATH` da sessão SDDM/cage, porque ali o fish achava primeiro `/usr/bin/whatscli` (AUR antigo, que falha com `err-client-outdated`) em vez do binário corrigido.
- O `keyd` é global e pertence ao dotctl; não altere `/etc/keyd/default.conf` daqui.

## Ordem de aplicação (quando a implementação estiver pronta)

1. Clone este repo e leia a skill.
2. No dotctl: corrija as URLs antigas, depois rode `dot update` e `dot check`. Use `dot apply` somente depois de revisar a prévia.
3. Aplique o TFMA com o script universal (orquestra todos os passos abaixo, pede confirmações e faz backup):

   ```bash
   scripts/setup.sh --check   # prévia read-only: pacotes, AUR, serviços e validação
   scripts/setup.sh           # instala pacotes e implanta configs
   scripts/setup.sh --yes     # igual, sem perguntas de confirmação
   ```

   Ele executa `install-packages.sh`, `check-prerequisites.sh`, `install-commands.sh`, `deploy-tmux.sh`, `deploy-fish.sh`, `deploy-kitty.sh`, `deploy-elinks.sh`, `deploy-sddm.sh` e `tests/check.sh`. Se precisar rodar uma etapa isolada, os scripts versionados continuam disponíveis individualmente. Os scripts de `deploy-*` fazem backup do destino e validam o que puderem sem sessão gráfica; `deploy-fish.sh` instala um `conf.d/tfma.fish` próprio do TFMA, implanta as funções `functions/search.fish` (abre URL ou pesquisa no Google no `terminal-browser`) e `functions/buscar.fish` (busca no DuckDuckGo Lite via elinks), e nunca toca em `conf.d/rice-arch.fish` do dotctl.
4. Faça logout, escolha **Terminal Focus** no menu do SDDM e valide: acentos funcionando, barra no topo, Fn (brilho/volume), Super+Tab/Super+1…9, autocomplete no fish e preview de imagem do `yazi`/`icat` dentro do tmux.
5. No Neovim-IDE: branch `feat/universal-editor` com Java, `obsidian.nvim` e tema seguindo o `current-theme` do dotctl; push aberto para revisão — preservando o diff local de `lua/plugins/code_runner.lua`.

## Ferramentas da stack — atalhos essenciais

Tudo roda dentro do painel tmux (layout sugerido na skill). Os atalhos abaixo são os padrões das versões atuais; a ajuda de cada TUI aparece no rodapé da própria interface.

| Ferramenta | Uso e atalhos |
| :--- | :--- |
| `search` | **Atalho do navegador:** `search github.com` abre a URL direto no `terminal-browser`; `search sqlite tutorial` pesquisa no Google (`https://www.google.com/search?q=...`); `search --split right URL` abre num painel ao lado; `search` sozinho abre a página inicial. Reconhece esquema (`https://...`), `localhost:3000`, domínios (`archlinux.org/wiki`) e caminhos de arquivo local; qualquer outra coisa vira busca no Google. Instalado por `scripts/deploy-fish.sh` em `~/.config/fish/functions/search.fish`. |
| `terminal-browser` | Chromium dentro do terminal: `terminal-browser open https://github.com` abre no painel atual; `terminal-browser open URL --split right` abre em painel ao lado; `terminal-browser new-tab URL` cria aba. `Ctrl+L` edita o endereço, `Ctrl+T` cria aba, `Ctrl+Tab` / `Ctrl+Shift+Tab` troca de aba, `Ctrl+[` / `Ctrl+]` volta/avança, `Ctrl+R` recarrega, `Ctrl+Shift+F` busca na página e `Ctrl+Q` fecha. Teclas de uso comum no Chromium e cliques do mouse também funcionam. Instalado em `~/.local/bin`; telemetria e relatórios de falha estão desligados. |
| `elinks` | `elinks` abre DuckDuckGo Lite (`~/.config/elinks/elinks.conf`, implantado por `scripts/deploy-elinks.sh`) em true color com Catppuccin Mocha fixo também na UI (título, status, menus, diálogos, abas e margens; sem fundo branco nem azul padrão), texto `#cdd6f4`, fundo `#1e1e2e`, links `#89b4fa`. `g` abre URL; `d:termos` busca no DuckDuckGo Lite; `aw:termos` busca na Arch Wiki; `Esc` abre o menu. |
| `yazi` | Gerenciador de arquivos com preview nativo. Setas/`hjkl` navegam, `Enter` abre, `Space` marca, `q` fecha. Imagens/PDFs usam o protocolo gráfico do kitty (`allow-passthrough on` no tmux). |
| `btop` | Monitor de CPU/RAM/rede/processos. Navegação por setas/Tab; `q` sai. |
| `nmtui` | Wi-Fi via NetworkManager. Setas/Tab/Enter; ativar/editar perfis pelos botões da tela. |
| `bluetui` | Bluetooth (parear/conectar). Setas/Tab/Enter; ações exibidas na tela. |
| `pulsemixer` | Áudio. `j`/`k` (ou ↑/↓) navegam, `h`/`l` (ou ←/→) ajustam volume, `H`/`L` ±10%, `m` muta, `Space` trava canais, `Tab` trocam de modo. |
| `ytm-player` | YouTube Music no terminal (`ytm`); na primeira execução faça o setup pedido na tela e depois use os controles exibidos na interface. O MPRIS/mídia usa `dbus-fast`, já declarado no manifesto. O `ytm` não baixa a faixa inteira: resolve a URL com `yt-dlp` (o atraso de ~5–8 s ao trocar de música é essa resolução) e transmite pelo `mpv`; o cache de áudio só guarda downloads explícitos. `prefetch_next` pré-resolve a próxima faixa e o `conf.d/tfma.fish` renomeia a janela para `music` enquanto ele roda. |
| `whatscli` | WhatsApp no terminal. **Pareamento único manual:** rode uma vez na sessão, escaneie o QR exibido com o WhatsApp do celular e deixe o processo no painel `media/docs`. Nenhum script faz isso por você. Se o QR falhar com `err-client-outdated`, rode `scripts/update-whatscli.sh` e abra de novo; o QR se ajusta a painéis de 76+ colunas. |
| `lazygit` | Git visual. `?` mostra todos os atalhos; `q` sai. |
| `lazysql` | Banco/SQL (SQLite, Postgres, MySQL). `n` cria conexão, `c`/`Enter` conecta, `Ctrl-E` abre o editor SQL, `Ctrl-S` executa alterações pendentes, `Backspace` volta às conexões, `?` ajuda, `q` sai. Para SQLite aponte a conexão para o `.db`. |
| `tdf` | PDF no terminal via protocolo gráfico do Kitty. Para imagens avulsas: `kitty +kitten icat imagem.png`. |

## Atalhos do tmux

As abas ficam na barra do topo (janelas do tmux). O prefixo `Ctrl-b` também funciona, mas os atalhos principais são estilo navegador:

| Ação | Tecla |
| :--- | :--- |
| Nova aba | `Ctrl+Shift+T` |
| Fechar aba atual | `Ctrl+Shift+W` |
| Aba anterior | `Ctrl+Shift+Left` / `Ctrl+Shift+Up` / `Ctrl+Shift+Tab` / `Super+Shift+Tab` |
| Próxima aba | `Ctrl+Shift+Right` / `Ctrl+Shift+Down` / `Super+Tab` |
| Ir para aba 1…9 | `Super+1` … `Super+9` (cria e seleciona a aba N se ela ainda não existir) |
| Também com prefixo | `Ctrl-b c` (nova), `Ctrl-b n`/`p` (alternar), `Ctrl-b 1`…`9` (ir para aba) |
| Dividir painel | `Ctrl-b %` (vertical) / `Ctrl-b "` (horizontal) |
| Navegar entre painéis | `Ctrl-b` + setas (ou `Ctrl-b o`) |
| Copiar seleção do tmux | `Ctrl-b [` entra no copy-mode; `Ctrl+C` copia e sai (o mouse também copia ao soltar/duplo clique) |
| Colar clipboard do sistema | `Ctrl+V` no painel ativo (em `nvim`/`vim`/`vi`/`nano`/`emacs` o `Ctrl+V` continua sendo do aplicativo) |
| Recarregar config | `Ctrl-b r` |
| Sair da sessão | `Ctrl-b L` (confirma) |
| Desligar | `Ctrl-b Q` (confirma) |

Cliques na barra do topo (cada módulo é um `range=user|...` do tmux):

| Módulo | Ação ao clicar |
| :--- | :--- |
| Bateria | abre `btop` em popup (visão de sistema) |
| Rede | abre `nmtui` em popup |
| Bluetooth | abre `bluetui` em popup |
| Volume | abre `pulsemixer` em popup |
| Brilho | abre menu com 10%/25%/50%/75%/100% e ajuste de ±5% (`brightnessctl`) |
| Desligar | executa `shutdown --yes` |
| Janela na barra | seleciona a janela clicada (`range=window`, comportamento padrão do tmux) |

Teclas de função do notebook (tratadas pelo kitty, funcionam mesmo dentro de TUIs):

| Ação | Tecla |
| :--- | :--- |
| Brilho −/+ | `Fn` + tecla de brilho (XF86MonBrightnessDown/Up) — `brightnessctl` em passos de 5% |
| Volume −/+ | `Fn` + tecla de volume (XF86AudioLowerVolume/RaiseVolume) — `wpctl` em passos de 5% |
| Mudo / mudo do microfone | `Fn` + mute (XF86AudioMute / XF86AudioMicMute) |
| Mídia | play/pause, próxima, anterior e parar (`playerctl`) |

Copy/paste: o tmux copia para o buffer interno, para o clipboard via OSC 52 e para o `wl-copy` (`set-clipboard on`, `copy-command /usr/bin/wl-copy`); `Ctrl+C` no copy-mode copia, e no shell comum continua interrompendo (o kitty usa `copy_or_noop`, que só copia se houver seleção própria do kitty). `Ctrl+V` chama `scripts/tmux-paste-clipboard.sh`, que lê `wl-paste --no-newline` e cola com bracketed paste no painel ativo; dentro dos editores listados o atalho é repassado ao aplicativo. Janela nova sem nenhum comando executado é marcada como virgem (`@tfma_virgin=1` por `scripts/tmux-empty-window.sh` via hooks do tmux e `fish_preexec` do `conf.d/tfma.fish`) e fechada sozinha ao trocar para outra janela; a janela ativa, a que já executou qualquer comando (inclusive builtins `cd`/`set` do fish) e a que foi dividida permanecem.

O kitty traduz `Ctrl+Shift+*` e `Super+*` para `Alt+*` e o tmux captura no root: assim funciona mesmo com o foco dentro de outra TUI. A barra de abas do kitty fica oculta (`tab_bar_style hidden`, `tab_bar_min_tabs 2`, margens zeradas), porque as abas são as janelas do tmux, e `hide_window_decorations yes` desliga a barra de título client-side que o cage forçava (ela reservava 38 px e deixava a faixa preta abaixo da barra do tmux). Essas duas mudanças de geometria só valem em um **novo processo kitty**: rode `sudo scripts/deploy-sddm.sh` e faça `logout`/login para aplicar ABNT2 e a barra no topo. `Ctrl-b d` era o detach padrão; aqui foi religado a `new-window` porque detach encerraria `kitty`/`cage` e voltaria ao SDDM. Fechar a última aba com `Ctrl+Shift+W` é protegido (mostra aviso em vez de derrubar a sessão); para encerrar de fato use `exit` no shell.

Autocomplete: o tmux usa `default-shell /usr/bin/fish`, então toda aba/painel novo abre fish. Enquanto digita, o histórico aparece em cinza (seta `→` aceita a sugestão) e `Tab` completa comandos, caminhos e opções. A aba antiga que já estava aberta em bash só passa para fish depois de `exit` nela ou de um novo login/trocar de aba (`Ctrl+Shift+T`).

## Sair ou desligar

O retorno ao SDDM acontece por encerramento da cadeia `tmux → kitty → cage`. Por isso, `Ctrl-b d` (detach) será **desabilitado** e religado a `new-window`: um `d` por hábito fecharia a sessão sem querer.

| Comando / ação | Efeito |
| :--- | :--- |
| `exit` na última janela | Encerra a sessão e volta ao SDDM |
| `logout` | `loginctl terminate-session "$XDG_SESSION_ID"` — volta ao SDDM a partir de qualquer terminal |
| `shutdown` | Confirmação; `systemctl poweroff` → `sudo systemctl poweroff` → `/usr/bin/shutdown now`. Com `+MINUTOS`/`now`, delega direto a `/usr/bin/shutdown "$@"`. |

`loginctl` **não tem subcomando `poweroff`** neste systemd 262 — o help lista só `terminate-session`, `kill-session` etc. Por isso a primeira tentativa é `systemctl poweroff` (autorizada pelo polkit da sessão local ativa), com `sudo` como fallback.

`scripts/install-commands.sh` instala ambos em `/usr/local/bin` com `sudo install -m 755`, porque `~/.local/bin` **não está no PATH** nesta máquina. O `shutdown` chama sempre o caminho absoluto `/usr/bin/shutdown`, então não há recursão com o script instalado. Em bash *login*, o builtin `logout` tem prioridade: use `command logout` ou `/usr/local/bin/logout`.

A autorização via polkit dentro do cage ainda precisa de teste real em horário seguro — os scripts foram validados por sintaxe, `--help` e instalação em diretório temporário, mas nenhum desligamento foi executado.

## Rollback

Se a sessão nova falhar no login:

1. No SDDM, escolha **Hyprland** (ou outra sessão conhecida).
2. Para remover a opção: `sudo rm /usr/share/wayland-sessions/terminal-focus.desktop`.
3. Diagnóstico: `journalctl -b -u sddm --no-pager`.
4. Conflito de tema: `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/rice-arch-astronaut/`; a config do rice fica em `/etc/sddm.conf.d/90-rice-arch.conf`.

## Roadmap de implementação

Ordem de prioridade; cada item vira um commit, pushado após a validação.

- [x] Skill revisada e publicada (`4f285b8`).
- [x] Remote do TFMA configurado e `main` publicada.
- [x] **Item 1 — README.md** (este arquivo).
- [x] Item 2 — estrutura versionada (`packages/`, `dotfiles/`, `scripts/`, `tests/`).
- [x] Item 3 — alinhar URLs no dotctl (commit separado, autorizado).
- [x] Item 4 — `packages/terminal-focus.txt` + `scripts/install-packages.sh` (`lazysql` reclassificado como AUR).
- [x] Item 5 — checagem de AUR helper/serviços e notas do `whatscli` (`check-prerequisites.sh`).
- [x] Item 6 — `scripts/shutdown`, `scripts/logout` e `scripts/install-commands.sh`.
- [x] Item 7 — `scripts/status-battery.sh` (testado em BAT0 real e em 5 cenários falsos).
- [x] Item 8 — `scripts/status-network.sh` e `scripts/status-bluetooth.sh` (testados com dados reais e stubs com timeout).
- [x] Item 9 — `dotfiles/tmux/tmux.conf` + `deploy-tmux.sh` (validação com tmux pendente: pacote ainda não instalado).
- [x] Item 10 — `dotfiles/kitty/tfma.conf` + `deploy-kitty.sh` (Mocha efetivo validado; teste visual de `icat`/yazi dentro do tmux pendente).
- [x] Item 11 — `dotfiles/sddm/terminal-focus.desktop` + `deploy-sddm.sh` (deploy em dir temporário validado; teste real no SDDM pendente: `cage`/`tmux` não instalados).
- [x] Item 12 — branch `feat/universal-editor` no Neovim-IDE com push (Java, `obsidian.nvim`, ponte de tema dotctl; validação estática/headless ok; `:Lazy`/`:Mason`/`:checkhealth` e testes visuais pendentes).
- [x] Item 13 — `dotfiles/elinks/elinks.conf` + `scripts/deploy-elinks.sh` (destino `~/.config/elinks/elinks.conf`, XDG do ELinks 0.20; validado com binário extraído 0.20.1.1 e backup em teste; instalação via pacote oficial e teste de sessão pendentes) e atalhos da stack TUI no README (inclui QR manual do `whatscli`).
- [x] Item 14 — `tests/check.sh` (execução local após a correção do dotctl `e56a055`: 19 ok, 15 pendências de comandos/pacotes, 0 avisos, 0 falhas; ramos `tmux`/`elinks` validados com binários extraídos 3.8a/0.20.1.1; `--strict` disponível para a validação final).
- [x] Item 15 — todos os commits seguem o padrão `tipo(escopo): descrição`, um commit por item/entrega (ex.: `feat(elinks)`, `test(check)`, `docs(readme)`).

### Melhorias pós-roadmap

- [x] Item 16 — barra com widgets de volume e brilho (`status-volume.sh`, `status-brightness.sh`) e todos os módulos clicáveis via ranges do tmux (`tmux-status-click.sh`).
- [x] Item 17 — `Super+1`…`Super+9` cria a janela/aba N quando ela ainda não existe (`tmux-switch-window.sh`).
- [x] Item 18 — `elinks` em true color com paleta Catppuccin Mocha fixa (`terminal._template_.colors = 4`, validação no dump local).
- [x] Item 19 — `whatscli` com `whatsmeow` atualizado e QR legível via patches versionados + `scripts/update-whatscli.sh` (contorna `err-client-outdated` do AUR 1.1.6).
- [x] Item 20 — `ytm-player` com `python-dbus-fast` no manifesto (MPRIS/mídia sem o erro de `dbus-fast` ausente).
- [x] Item 21 — fix do clique na barra (recursão da função `tmux()` em `tmux-status-click.sh`) e `wl-clipboard` no manifesto.
- [x] Item 22 — copiar/colar com `Ctrl+C`/`Ctrl+V` (OSC 52 + `wl-copy`/`wl-paste`, copy-mode do tmux, `copy_or_noop` no kitty e script de colagem condicional).
- [x] Item 23 — fechamento automático de janela tmux recém-criada e sem comando (`tmux-empty-window.sh`, hooks e `conf.d/tfma.fish`).
- [x] Item 24 — tema completo de UI do `elinks`, patch `0003` do QR do `whatscli` em larguras menores e janela `music` para o `ytm`.

A ordem protege duas coisas: nenhum arquivo é escrito antes de seu dono estar definido, e o entrypoint do SDDM (item 11) só aparece quando tmux e kitty já estão prontos.
