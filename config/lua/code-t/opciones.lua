-- Opciones generales del editor.
-- Nombre corto para vim.opt, la tabla con todas las opciones de Neovim.
local o = vim.opt

-- El explorador de Vim (netrw) se apaga: usamos neo-tree.
-- Neovim carga netrw solo si estas marcas no existen. Al ponerlas cree que ya
-- está cargado y no lo abre.
vim.g.loaded_netrw = 1
-- Segunda marca: la parte de netrw que se activa al arrancar.
vim.g.loaded_netrwPlugin = 1

-- Aspecto
-- Muestra el número de cada línea a la izquierda.
o.number = true
-- Resalta la línea en la que está el cursor.
o.cursorline = true
-- Usa millones de colores en vez de los 256 antiguos.
o.termguicolors = true
-- Columna para los símbolos, siempre visible: así el texto no salta de sitio.
o.signcolumn = 'yes'        -- margen fijo para git y errores
-- Las líneas largas no se parten: se salen por la derecha.
o.wrap = false
-- Deja al menos 3 líneas visibles por encima y por debajo del cursor.
o.scrolloff = 3
-- Lo mismo a los lados: 5 columnas.
o.sidescrolloff = 5
-- 3 = una única barra de estado abajo, aunque haya varios paneles.
o.laststatus = 3            -- una sola barra de estado, como VSCode
-- No escribe "-- INSERTAR --" abajo: aquí siempre se está escribiendo.
o.showmode = false
-- Quita las virgulillas (~) que Vim pinta después del final del archivo.
o.fillchars = { eob = ' ' }
-- "I" quita la pantalla de bienvenida de Neovim.
o.shortmess:append('I')
-- Permite cambiar el título de la ventana del terminal.
o.title = true
-- Ese título: nombre del archivo (%t) y "code-t".
o.titlestring = '%t - code-t'

-- Sangría: 4 espacios
-- La tecla Tab escribe espacios, no un tabulador.
o.expandtab = true
-- Cada nivel de sangría son 4 espacios.
o.shiftwidth = 4
-- Un tabulador que ya esté en el archivo se ve con un ancho de 4.
o.tabstop = 4

-- Paneles nuevos abajo y a la derecha
-- Al dividir en horizontal, el panel nuevo va abajo.
o.splitbelow = true
-- Al dividir en vertical, el panel nuevo va a la derecha.
o.splitright = true

-- Ratón, y selección con Shift+flechas que se sustituye al escribir
-- Activa el ratón en todas partes ("a" = todos los modos).
o.mouse = 'a'
-- Avisa cuando el ratón se mueve: hace falta para mostrar errores al pasar.
o.mousemoveevent = true
-- startsel: Shift+flecha empieza a seleccionar.
-- stopsel: una flecha sin Shift quita la selección.
o.keymodel = 'startsel,stopsel'
-- Lo seleccionado con ratón o teclado se sustituye al escribir encima.
o.selectmode = 'mouse,key'
-- La selección llega hasta el cursor sin incluir la letra que tiene debajo.
o.selection = 'exclusive'
-- Deja poner el cursor justo después de la última letra de la línea.
o.virtualedit = 'onemore'
-- Las flechas izquierda y derecha pasan a la línea anterior o siguiente.
-- < y > son las flechas al mover; [ y ] son las flechas al escribir.
o.whichwrap:append('<,>,[,]')

-- Pasado este tiempo sin tocar nada, Neovim avisa y se muestra el error.
o.updatetime = 400          -- ms quieto hasta mostrar el mensaje de un error
