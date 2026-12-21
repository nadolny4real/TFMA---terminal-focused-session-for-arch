# TFMA — Terminal Focus para Arch Linux

Sessão alternativa de **terminal puro** para o SDDM do ThinkPad E14 Gen 2: `cage` → `kitty` → `tmux`, com uma stack 100% TUI/CLI para estudar, programar em C/Java/SQLite e ler notas/PDFs sem distrações.

> **Estado atual:** Fase 0 em andamento. O único arquivo versionado até agora é a skill revisada (`.opencode/skills/arch-terminal-focus-setup/SKILL.md`). Os diretórios `packages/`, `dotfiles/`, `scripts/` e `tests/` e os comandos abaixo estão **planejados**, não instalados. O checklist no fim mostra o que já foi feito.

Repositório:

```bash
git clone git@github.com:nadolny4real/TFMA---terminal-focused-session-for-arch.git
cd TFMA---terminal-focused-session-for-arch
```

Branch principal: `main`.

## O que esta sessão é

Cada ferramenta substitui uma distração específica: `ytm-player` no lugar do YouTube, `whatscli` no lugar do app/web do WhatsApp, `elinks` no lugar de um navegador completo. Nenhuma janela gráfica é aberta fora do kiosk.

Identidade a preservar em qualquer ajuste:

- **Catppuccin Mocha** fixo na camada kitty/tmux, mesmo que o tema do desktop mude; o Neovim-IDE segue o `current-theme` do dotctl (exceção deliberada, com `TFMA_NVIM_THEME` para forçar Mocha).
- **US-International** (`pc105`, `intl`) aplicado **somente** a esta sessão, via `XKB_DEFAULT_*` no entrypoint — sem `localectl`, sem mexer no `keyd`.
- **Nerd Fonts** nos glyphs (`ttf-jetbrains-mono-nerd` já é declarado pelo dotctl).
- **24-bit** dentro e fora do tmux (`tmux-256color` + `xterm-kitty:RGB`).
- Barra no **rodapé**, sempre visível: workspaces, relógio centralizado, bateria, internet, Bluetooth e desligar.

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
- Pacotes oficiais do manifesto `packages/terminal-focus.txt`: `cage`, `kitty`, `tmux`, `yazi`, `btop`, `networkmanager`, `pulsemixer`, `elinks`, `lazygit`, `jdk21-openjdk`.
- AUR (`packages/terminal-focus-aur.txt`): `bluetui`, `whatscli`, `ytm-player`, `tdf` **e `lazysql`** (que não está nos repos oficiais — `pacman -Si lazysql` falha). O `jdtls` **não** vem do AUR: é instalado pelo Mason através do extra `lang.java` do LazyVim.
- `scripts/install-packages.sh --check` mostra o que falta sem instalar; a execução normal pede confirmação antes do `-Syu`.
- `scripts/check-prerequisites.sh` reporta helper, pacotes AUR e serviços; `--install` só atua com helper presente e confirmação explícita.
- Serviços `bluetooth.service`, `pipewire.socket`, `pipewire-pulse.socket` e `wireplumber.service` já estão `enabled` — são validados, não re-habilitados.

Vinculação do `whatscli`: rode `whatscli` uma vez dentro da sessão `foco`, escaneie o QR com o WhatsApp do celular e deixe o processo no painel `media/docs`. É a única etapa que nenhum script pode fazer; o verificador lembra isso ao final.
- O `keyd` é global e pertence ao dotctl; não altere `/etc/keyd/default.conf` daqui.

## Ordem de aplicação (quando a implementação estiver pronta)

1. Clone este repo e leia a skill.
2. No dotctl: corrija as URLs antigas, depois rode `dot update` e `dot check`. Use `dot apply` somente depois de revisar a prévia.
3. Aplique o TFMA (instalador planejado em `scripts/`): pacotes, camada kitty, tmux, scripts de status, comandos de saída e entrypoint do SDDM.
4. Faça logout, escolha **Terminal Focus** no menu do SDDM e valide: acentos funcionando, barra no rodapé, preview de imagem do `yazi`/`icat` dentro do tmux.
5. No Neovim-IDE: branch temática com Java, `obsidian.nvim` e Mocha; push para revisão — preservando o diff local de `lua/plugins/code_runner.lua`.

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
- [ ] Item 13 — `dotfiles/elinks/elinks.conf` e notas da stack TUI.
- [ ] Item 14 — `tests/check.sh` e validação final.
- [ ] Item 15 — commits incrementais com mensagens `tipo(escopo): descrição`.

A ordem protege duas coisas: nenhum arquivo é escrito antes de seu dono estar definido, e o entrypoint do SDDM (item 11) só aparece quando tmux e kitty já estão prontos.
