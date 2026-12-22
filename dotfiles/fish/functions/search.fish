# TFMA: atalho único para o navegador do terminal (terminal-browser).
#
#   search                      abre o terminal-browser na página inicial
#   search github.com           abre a URL (domínio, esquema, localhost ou arquivo)
#   search sqlite tutorial      pesquisa "sqlite tutorial" no Google
#   search --split right sqlite tutorial
#                               idem, mas num painel ao lado
#
# Regra: o que parece endereço vira URL; o resto vira busca no Google.
function search --description 'abre URL ou pesquisa no Google no terminal-browser'
    set -l opts
    # Opções do terminal-browser vêm antes do termo: --split <dir>, --size <n>,
    # --ssh <user@host> levam valor; as demais são bandeiras simples.
    while set -q argv[1]; and string match -qr '^-' -- $argv[1]
        switch $argv[1]
            case --split --size --ssh
                set -a opts $argv[1]
                set -e argv[1]
                if set -q argv[1]
                    set -a opts $argv[1]
                    set -e argv[1]
                end
            case '*'
                set -a opts $argv[1]
                set -e argv[1]
        end
    end

    if not set -q argv[1]
        command terminal-browser open $opts
        return
    end

    set -l target (string join ' ' -- $argv)
    set -l url

    if string match -qr '^[A-Za-z][A-Za-z0-9+.-]*://' -- $target
        # https://..., file://..., etc.
        set url $target
    else if string match -qr '^(localhost|127\.0\.0\.1|\[::1\])(:[0-9]+)?(/.*)?$' -- $target
        # Servidor local de desenvolvimento.
        set url $target
    else if test -e -- $target
        # Arquivo local (HTML ou qualquer coisa que o navegador aceite).
        set url (realpath -- $target)
    else if string match -qr '^([A-Za-z0-9-]+\.)+[A-Za-z]{2,}(:[0-9]+)?([/?#][^[:space:]]*)?$' -- $target
        # Domínio com TLD alfabético: github.com, archlinux.org/wiki, etc.
        set url $target
    else
        set -l q (string escape --style=url -- $target)
        set url "https://www.google.com/search?q=$q"
    end

    command terminal-browser open $url $opts
end
