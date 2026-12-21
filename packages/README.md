# Pacotes

Manifestos declarativos. O TFMA não instala pacote "por costume": ele compara `pacman -Qq` com o manifesto e instala só o que falta com `pacman -Syu --needed` — o mesmo mecanismo do `dot update`.

Arquivo planejado (item 4): `terminal-focus.txt`.

`jdtls` **não** entra no manifesto: ele é instalado pelo Mason através do extra `lang.java` do Neovim-IDE. Pacotes AUR são tratados como pré-requisito checado, nunca instalados escondido.
