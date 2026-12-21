# Patches do whatscli

O pacote AUR `whatscli 1.1.6` (e o `whatscli-git` até o commit `2dad103`) usa um
`go.mau.fi/whatsmeow` de 2026-07-30. O WhatsApp passou a rejeitar o pareamento
com `err-client-outdated QR code channel closed without success`, então o QR
nunca chega a ser exibido.

Estes patches são os dois primeiros commits do PR upstream
[normen/whatscli#142](https://github.com/normen/whatscli/pull/142):

1. `0001-update-whatsmeow.patch` — atualiza o `whatsmeow` (commit
   `64f1e9c15737`, 2026-12-16), troca `mattn/go-sqlite3` por
   `modernc.org/sqlite` e ajusta a sessão.
2. `0002-improve-qr-login.patch` — melhora a exibição do QR (área com borda,
   redimensionamento e status de conexão).
3. `0003-full-width-qr.patch` — ajuste local do TFMA: enquanto o QR está
   visível, o painel de mensagens ocupa também a coluna da sidebar; sem isso
   o QR só caberia em ~192 colunas e painéis de 80–160 mostravam apenas
   "QR code does not fit". Validado em pty de 76 a 192 colunas.

Eles são aplicados por `scripts/update-whatscli.sh` sobre o commit fixo
`2dad1031c714560ff18acfa3ab1d70f92c7e37b8` do upstream, compilando um binário
em `~/.local/bin/whatscli` (que tem prioridade sobre `/usr/bin` no PATH).
Quando o PR for mesclado e o pacote AUR atualizado, este workaround pode ser
removido.
