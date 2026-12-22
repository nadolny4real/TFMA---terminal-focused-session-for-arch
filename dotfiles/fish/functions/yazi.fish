# TFMA/Terminus: wrapper do yazi que vira `cd` ao sair.
#
#   yazi [caminho]   abre o yazi; ao sair com `q`, o shell entra no
#                    diretório onde o yazi estava. `Q` sai sem mudar o
#                    diretório. O binário real é chamado com `command yazi`.
#
# Depende de `yazi --cwd-file` (gravado no quit normal): o wrapper lê o arquivo
# e faz `builtin cd`, então o diretório atual do shell acompanha a navegação.
function yazi --wraps=yazi --description 'Yazi com cd automático ao sair (q)'
    set -l cwd_file (command mktemp -t yazi-cwd.XXXXXX)
    command yazi --cwd-file="$cwd_file" $argv
    set -l rc $status

    set -l target (command cat -- "$cwd_file" 2>/dev/null | string collect)
    if test -n "$target"; and test "$target" != "$PWD"
        builtin cd -- "$target"
    end

    command rm -f -- "$cwd_file"
    return $rc
end
