# Terminus — Terminal Focus para Arch Linux

Sessão alternativa de **terminal puro** no SDDM do ThinkPad E14 Gen 2: `cage` → `kitty` → `tmux`, com uma stack 100% TUI/CLI para estudar, programar em C/Java/SQLite e ler notas/PDFs sem distrações. Antes chamado de TFMA.

Cada ferramenta cobre uma distração: `ytm-player` no lugar do YouTube, `whatscli` no lugar do WhatsApp, `terminal-browser`/`elinks` no lugar do navegador gráfico.

## Instalação e atualização

```bash
git clone git@github.com:nadolny4real/Terminus----terminal-focused-session-for-arch.git
cd Terminus----terminal-focused-session-for-arch
scripts/setup.sh --check   # prévia read-only
scripts/setup.sh           # instala pacotes e implanta configs (com backup)
```

Depois faça logout e escolha **Terminal Focus** no SDDM.

O `setup.sh` é o script universal e pede confirmação antes de instalar. Opções: `--yes` (sem perguntas), `--skip-aur` (ignora o AUR), `--check` (só mostra o que seria feito). O AUR usa `yay`/`paru` se existir. Etapas isoladas continuam disponíveis em `scripts/` (`deploy-tmux.sh`, `deploy-fish.sh`, `deploy-kitty.sh`, `deploy-elinks.sh`, `deploy-yazi.sh`, `deploy-sddm.sh`, `install-packages.sh`, `check-prerequisites.sh`, `install-commands.sh`).

**Pacotes**

- Oficiais (`packages/terminal-focus.txt`): `cage`, `kitty`, `tmux`, `yazi`, `btop`, `networkmanager`, `pulsemixer`, `fish`, `brightnessctl`, `wireplumber`, `playerctl`, `wl-clipboard`, `elinks`, `lazygit`, `jdk21-openjdk`, `python-dbus-fast`.
- AUR (`packages/terminal-focus-aur.txt`): `bluetui`, `whatscli`, `ytm-player`, `tdf` e `lazysql`.
- `terminal-browser` não é pacote do Arch: fica em `~/.local/share/terminal-browser` com atalho em `~/.local/bin/terminal-browser`.

**Três repos, fronteiras distintas**

| Repo | Responsabilidade |
| :--- | :--- |
| **Terminus** (este) | Pacotes, `.desktop` do SDDM, `tmux.conf`, camada kitty, `elinks`, scripts de status, comandos de saída, funções fish e testes. |
| **Neovim-IDE** (`~/.config/nvim`) | Editor universal: C, Java, notas do vault e PDFs. |
| **dotctl** (`~/dotctl`, comando `dot`) | Desktop principal: `kitty.conf`, `colors.conf`, `rice-arch.fish`, tema do SDDM, `keyd`. |

O Terminus **complementa, nunca sobrescreve** arquivo do `dotctl` ou do Neovim-IDE: usa camadas próprias (`~/.tmux.conf`, `conf.d/tfma.fish`, `~/.config/elinks/elinks.conf`) e faz backup por timestamp.

## Como usar

### Abas e painéis (tmux)

As abas são janelas do tmux e ficam na barra do topo. O prefixo `Ctrl-b` também funciona, mas os atalhos principais são estilo navegador:

| Ação | Atalho |
| :--- | :--- |
| Nova aba | `Ctrl+Shift+T` |
| Fechar aba atual | `Ctrl+Shift+W` (a última é protegida) |
| Próxima / anterior | `Ctrl+Shift+Right`/`Down`/`Tab`, `Super+Tab` / `Ctrl+Shift+Left`/`Up`/`Tab`, `Super+Shift+Tab` |
| Ir para aba 1…9 | `Super+1` … `Super+9` (cria a aba se não existir) |
| Trocar aba atual pela aba 1…9 | `Super+Shift+1` … `Super+Shift+9` (inverte as posições e mantém o foco no workspace que estava ativo; não cria aba se N não existir) |
| Dividir painel | `Ctrl-b %` (vertical) / `Ctrl-b "` (horizontal) |
| Navegar entre painéis | `Ctrl-b` + setas (ou `Ctrl-b o`) |
| Recarregar config | `Ctrl-b r` |
| Sair da sessão | `Ctrl-b L` (confirma) |
| Desligar | `Ctrl-b Q` (confirma) |

Cada painel novo abre **fish** com autossugestão do histórico (seta `→` aceita) e `Tab` para completar. `Ctrl-b d` foi religado a `new-window` de propósito: detach derrubaria `kitty`/`cage` e voltaria ao SDDM.

**Janela vazia fecha sozinha:** uma aba recém-criada sem nenhum comando executado (inclusive builtins do fish como `cd`) é fechada ao trocar para outra. Basta rodar algo para ela permanecer.

**Arquivos sem sair do terminal (`y` no lugar de `cd` + `ls`):** rode `y` (ou `y ~/caminho`) para abrir o Yazi; ao navegar e sair com `q`, o shell já está no diretório onde você parou (`Q` sai sem mudar de diretório, `Ctrl+Z` suspende). `Enter`/`o` entram em diretório ou abrem arquivo/selecionados no app TUI (`nvim` para texto/código, `tdf` para PDF, `icat --hold` para imagem, `mpv --no-video` para áudio, `less` para o resto) — nunca em janela gráfica. Ocultos aparecem por padrão e cada linha mostra tamanho + data como `ls -lh`.

### Barra do topo (tudo clicável)

| Módulo | Ação |
| :--- | :--- |
| Bateria | `btop` em popup |
| Rede | `nmtui` em popup |
| Bluetooth | `bluetui` em popup |
| Volume | `pulsemixer` em popup |
| Brilho | menu 10%/25%/50%/75%/100% e ajuste ±5% (`brightnessctl`) |
| Desligar | `shutdown --yes` |
| Janela na barra | seleciona a janela clicada |

As teclas de função do notebook também funcionam: `Fn` + brilho/volume/mudo/mudo do microfone e play/pause/faixa (`brightnessctl`, `wpctl`, `playerctl`).

### Copiar e colar

- No tmux: `Ctrl-b [` entra no copy-mode; `Ctrl+C` copia e sai. O mouse também seleciona/copia.
- Fora do copy-mode, `Ctrl+C` continua interrompendo o comando.
- `Ctrl+V` cola o clipboard do sistema no painel ativo (em `nvim`/`vim`/`nano`/`emacs` o `Ctrl+V` é do próprio editor).
- O tmux usa `set-clipboard on` + `wl-copy`/`wl-paste` (OSC 52 + Wayland).

### Sair ou desligar

| Comando / ação | Efeito |
| :--- | :--- |
| `exit` na última aba | encerra a sessão e volta ao SDDM |
| `logout` | encerra a sessão do tmux (logind como fallback fora do Terminus) — volta ao SDDM |
| `shutdown` | confirma e desliga (`systemctl poweroff`, com fallback) |
| `Ctrl-b L` / `Ctrl-b Q` | equivalentes com confirmação |

`logout` e `shutdown` ficam em `/usr/local/bin` (instalados por `scripts/install-commands.sh`). Em bash de login, o builtin `logout` tem prioridade: use `command logout`.

## Ferramentas da stack

| Ferramenta | Uso e atalhos |
| :--- | :--- |
| `search` | **Atalho do navegador.** `search github.com` abre a URL; `search sqlite tutorial` pesquisa no Google; `search --split right URL` abre ao lado; `search` sozinho abre a página inicial. Reconhece `https://...`, `localhost:3000`, domínios e arquivos locais; o resto vira busca no Google. |
| `terminal-browser` | Chromium no terminal. `terminal-browser open URL` abre no painel atual; `--split right` abre ao lado; `new-tab URL` cria aba. `Ctrl+L` endereço, `Ctrl+T` aba, `Ctrl+Tab` troca, `Ctrl+[`/`]` histórico, `Ctrl+R` recarrega, `Ctrl+Shift+F` busca na página, `Ctrl+Q` fecha. |
| `elinks` | Navegador de texto em Catppuccin Mocha (true color, sem fundo branco). `g` abre URL; `d:termos` busca no DuckDuckGo Lite; `aw:termos` busca na Arch Wiki; `Esc` abre o menu; `q`/`Q` sai. Ideal para sites simples e documentação. |
| `yazi` | `y`/`yazi`: navegador de arquivos com preview (imagens/PDF via protocolo do kitty) e `cd` automático ao sair com `q`. `hjkl`/setas navegam (`h` volta, `l` entra), `Enter`/`o` entra em diretório ou abre arquivo/selecionados no app TUI, `Space`/`v` seleciona, `y`/`x`/`p` copia/corta/cola, `d` manda à lixeira, `r` renomeia, `a` cria, `f` filtra, `/` procura, `s`/`S` busca por nome/conteúdo, `cc` copia o caminho, `.` alterna ocultos; `E` edita no Neovim, `g p` vai a `~/PROJETOS`, `g a` às anotações; `~` mostra a ajuda. |
| `btop` | CPU, RAM, rede e processos. Setas/Tab; `q` sai. |
| `nmtui` | Wi-Fi (NetworkManager). Setas/Tab/Enter. |
| `bluetui` | Bluetooth (parear/conectar). Setas/Tab/Enter. |
| `pulsemixer` | Áudio. `j`/`k` navegam, `h`/`l` ajustam, `H`/`L` ±10%, `m` muta, `Space` trava canais, `Tab` troca de modo. |
| `ytm-player` | YouTube Music (`ytm`). Primeira execução pede setup na tela. A troca de faixa leva ~5–8 s porque o `ytm` resolve a URL com `yt-dlp` e transmite pelo `mpv` sem baixar o arquivo todo. A janela aparece como `music`. |
| `whatscli` | WhatsApp no terminal. Se o QR falhar com `err-client-outdated`, rode `scripts/update-whatscli.sh` (recompila `~/.local/bin/whatscli` com os patches de `patches/whatscli/`). O QR cabe em painéis de 76+ colunas. |
| `lazygit` | Git visual. `?` mostra atalhos; `q` sai. |
| `lazysql` | Banco/SQL. `n` cria conexão, `c`/`Enter` conecta, `Ctrl-E` editor SQL, `Ctrl-S` executa, `Backspace` volta, `?` ajuda, `q` sai. Para SQLite aponte para o `.db`. |
| `tdf` | PDF no terminal via protocolo gráfico do kitty. Para imagens avulsas: `kitty +kitten icat imagem.png`. |

## Identidade e decisões

- **Catppuccin Mocha** fixo em kitty/tmux/elinks; o Neovim-IDE segue o tema do dotctl (`TFMA_NVIM_THEME` força Mocha).
- **ABNT2** só nesta sessão, via `XKB_DEFAULT_LAYOUT=br`, `XKB_DEFAULT_VARIANT=abnt2`, `XKB_DEFAULT_MODEL=pc105` no `.desktop` — sem `localectl` e sem tocar no `keyd`.
- **Nerd Fonts**, true color 24-bit dentro e fora do tmux.
- Barra no **topo**, sem padding e sem decorações de janela (evita faixa preta do cage). A logo **Terminus** fica como fundo do terminal em opacidade baixa (~14%), menor e posicionada no **canto inferior direito** (`scaled` sobre um canvas 16:9). Mudanças de geometria valem após novo login/novo kitty.
- `~/.local/bin` é prependido ao `PATH` no `conf.d/tfma.fish` para o fish achar `~/.local/bin/whatscli` antes do `/usr/bin/whatscli` antigo do AUR.

Para o porquê de cada decisão e o histórico de implementação, veja `.opencode/skills/arch-terminal-focus-setup/SKILL.md`.

## Rollback

Se a sessão nova falhar no login:

1. No SDDM, escolha **Hyprland** ou outra sessão conhecida.
2. Para remover a opção: `sudo rm /usr/share/wayland-sessions/terminal-focus.desktop`.
3. Diagnóstico: `journalctl -b -u sddm --no-pager`.
4. Tema do SDDM: `/etc/sddm.conf.d/90-rice-arch.conf`.

## Validação e pendências manuais

```bash
tests/check.sh           # validação local (--strict trata pendências como falha)
tests/check.sh --strict  # exigida para release
```

O `check.sh` cobre manifests, scripts, comandos no PATH, fish (`tfma.fish`, `buscar`, `search`, wrappers `y`/`yazi`), kitty, tmux (atalhos, cliques, clipboard, janela vazia), `.desktop` do SDDM, `elinks` e Yazi (TOMLs, flavor Mocha, openers TUI e deploy isolado).

Ainda dependem de ação manual:

- [ ] `lazysql`: `yay -S lazysql` (é o único `[PENDENTE]` do `check.sh`).
- [ ] `python-dbus-fast` via `pacman` (o módulo `dbus_fast` já funciona via instalação local; o pacote oficial não está registrado).
- [ ] Neovim-IDE: rodar `:Lazy`, `:checkhealth` e instalar `jdtls` pelo `:Mason` (`java-debug-adapter` e `java-test` já estão lá); revisar/mergear a branch `feat/universal-editor`.
- [ ] Testes visuais na sessão real: teclas `Fn` (brilho/volume), `Ctrl+C`/`Ctrl+V` entre apps, preview de imagem no `yazi`/`icat` e `logout`/`shutdown` via polkit.
- [ ] `whatscli`: parear só é necessário em celular novo/reinstalação; se a lista de conversas não mostrar tudo, conferir a sincronização na janela do próprio `whatscli`.
