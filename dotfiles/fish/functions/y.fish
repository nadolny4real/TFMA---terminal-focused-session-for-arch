# TFMA/Terminus: atalho curto para o yazi (que faz cd ao sair com `q`).
#   y          abre o yazi no diretório atual
#   y ~/foo    abre o yazi em ~/foo
#   y .        idem
function y --wraps=yazi --description 'Atalho para o yazi (cd automático ao sair)'
    yazi $argv
end
