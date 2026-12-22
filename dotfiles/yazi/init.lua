-- Terminus — Yazi init.lua
-- Destino: ~/.config/yazi/init.lua (deploy: scripts/deploy-yazi.sh)
-- Linemode `size_and_mtime` usada em yazi.toml: tamanho legível + data de
-- modificação, no espírito do `ls -lh`.

-- Smart-enter: Enter/o entra em diretório ou abre arquivo (plugin vendorizado).
-- open_multi = true respeita seleção múltipla (Space/v) ao abrir arquivos.
require("smart-enter"):setup {
    open_multi = true,
}

function Linemode:size_and_mtime()
    local time = math.floor(self._file.cha.mtime or 0)
    if time == 0 then
        time = ""
    elseif os.date("%Y", time) == os.date("%Y") then
        time = os.date("%b %d %H:%M", time)
    else
        time = os.date("%b %d  %Y", time)
    end

    local size = self._file:size()
    return string.format("%s %s", size and ya.readable_size(size) or "-", time)
end
