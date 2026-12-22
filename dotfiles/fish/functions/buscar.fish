# TFMA: busca no DuckDuckGo Lite abrindo o elinks (já configurado em Mocha).
# Uso: buscar termos da busca
function buscar
    set query (string escape --style=url -- "$argv")
    set dominio (string join "." "lite" "duckduckgo" "com")
    elinks "https://$dominio/lite/?q=$query"
end
