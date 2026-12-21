# elinks

Destino (item 13): `~/.config/elinks/elinks.conf` (o ELinks 0.20 do Arch lê em `$XDG_CONFIG_HOME/elinks/`, não em `~/.elinks/`).

Configuração: homepage `https://lite.duckduckgo.com/lite/` e smart prefixes `d` (DuckDuckGo Lite) e `aw` (Arch Wiki). Mantém a lógica da stack: navegar sem abrir navegador gráfico.

## Deploy

```bash
scripts/deploy-elinks.sh
```

O script valida a sintaxe estática das diretivas, testa o parser com um diretório isolado quando o `elinks` está instalado, cria backup do destino anterior e instala o arquivo.

## Uso rápido

| Ação | Tecla / comando |
| :--- | :--- |
| Abrir a homepage | `elinks` |
| Ir para URL ou prefixo | `g` |
| Buscar no DuckDuckGo Lite | `d:termos` |
| Buscar na Arch Wiki | `aw:termos` |
| Menu (bookmarks, setup) | `Esc` |

A suíte de atalhos da stack TUI está no `README.md` raiz do TFMA.
