# Testes

Validação leve do TFMA (item 14), sem instalar nada e sem mexer em arquivos do dotctl.

## Uso

```bash
tests/check.sh            # pendências de ambiente não fazem o script falhar
tests/check.sh --strict   # qualquer pendência/aviso também conta como falha
```

Saída com `[OK]`, `[PENDENTE]`, `[AVISO]` e `[FALHA]`; termina com resumo. O código de saída é `1` quando há `[FALHA]` (ou qualquer pendência/aviso em `--strict`), `2` para opção inválida e `0` caso contrário.

## O que é verificado

- Arquivos obrigatórios, manifests oficiais/AUR (nomes válidos, sem duplicados, pacotes esperados, `lazysql`/`jdtls` fora do manifesto oficial) e sintaxe `bash -n`/permissão dos scripts.
- Comandos esperados no PATH (oficiais, AUR e `logout`/`shutdown` instalados em `/usr/local/bin` ou `TFMA_BIN_DIR`); ausentes viram `[PENDENTE]`, sem instalar nada.
- Camada kitty com `kitty +runpy load_config` (confere `#1e1e2e`/`#cdd6f4` e fonte/shell), quando `kitty` existe.
- `tmux.conf` renderizado com `__TFMA_SCRIPTS__` resolvido; se `tmux` existe, sobe um servidor isolado (`-L tfma-check-$$`) e confere `default-terminal`, `allow-passthrough` e `status-position`.
- Entrypoint SDDM resolvido (caminho absoluto da camada kitty e `XKB_DEFAULT_*`) validado com `desktop-file-validate`, aceitando só o falso positivo conhecido de `DesktopNames`; avisa se `cage`/`tmux` estiverem ausentes.
- `elinks.conf`: estrutura estática/diretivas e, se `elinks` existe, parser em diretório isolado com `-config-dir`.
- `dot check` no dotctl (repo `~/dotctl` ou `DOTFILES_REPO`), somente leitura; falha externa/ausência do repo viram aviso/pendência, não `[FALHA]` do TFMA.

Nada aqui substitui o teste real de login no SDDM, acentos e preview de imagem dentro do tmux; `tmux`/`elinks` ausentes no PATH deixam os respectivos parsers como `[PENDENTE]` até instalar os pacotes do manifesto.
