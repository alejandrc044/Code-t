-- Opciones generales del editor.
local o = vim.opt

-- El explorador de Vim (netrw) se apaga: usamos neo-tree.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Aspecto
o.number = true
o.cursorline = true
o.termguicolors = true
o.signcolumn = 'yes'        -- margen fijo para git y errores
o.wrap = false
o.scrolloff = 3
o.sidescrolloff = 5
o.laststatus = 3            -- una sola barra de estado, como VSCode
o.showmode = false
o.fillchars = { eob = ' ' }
o.shortmess:append('I')
o.title = true
o.titlestring = '%t - code-t'

-- Sangría: 4 espacios
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4

-- Paneles nuevos abajo y a la derecha
o.splitbelow = true
o.splitright = true

-- Ratón, y selección con Shift+flechas que se sustituye al escribir
o.mouse = 'a'
o.mousemoveevent = true
o.keymodel = 'startsel,stopsel'
o.selectmode = 'mouse,key'
o.selection = 'exclusive'
o.virtualedit = 'onemore'
o.whichwrap:append('<,>,[,]')

o.updatetime = 400          -- ms quieto hasta mostrar el mensaje de un error
