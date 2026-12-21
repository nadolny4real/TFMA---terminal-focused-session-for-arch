# elinks

Destino (item 13): `~/.config/elinks/elinks.conf` (o ELinks 0.20 do Arch lê em `$XDG_CONFIG_HOME/elinks/`, não em `~/.elinks/`).

Configuração: homepage `https://lite.duckduckgo.com/lite/` e smart prefixes `d` (DuckDuckGo Lite) e `aw` (Arch Wiki). Mantém a lógica da stack: navegar sem abrir navegador gráfico.

Tema: além da paleta dos documentos (`document.colors.*`), o arquivo define `ui.colors.color.*` para desktop/margens, título, barra de status, menus, diálogos, abas, clipboard e busca, tudo em Catppuccin Mocha (`#1e1e2e`/`#181825` de fundo, `#cdd6f4` de texto, `#89b4fa` de destaque), com `terminal._template_.transparency = 1`. Sem essas chaves a UI do ELinks usa branco e azul fixos, que apareciam atrás da página mesmo com `use_document_colors = 0`; o deploy e o `tests/check.sh` rejeitam `white`/`blue` no arquivo.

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
