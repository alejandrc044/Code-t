-- Todos los atajos. La ventana de F1 se genera con esta misma lista.
--
-- Cada fila: { texto de la ayuda, { teclas }, acción, descripción, terminal? }
-- Muchos terminales envían lo mismo para Ctrl+Shift+S que para Ctrl+S, o se
-- quedan con la versión con Shift. Por eso cada atajo tiene las dos formas.
-- terminal = true: también funciona dentro de la terminal integrada.
-- Las acciones que se conectan a las teclas.
local A = require('code-t.acciones')
-- Lo que este archivo ofrece a los demás.
local M = {}

-- Cómo se escriben las teclas en Neovim:
--   <C-s>    Ctrl+S            <C-S-s>  Ctrl+Shift+S
--   <A-f>    Alt+F             <F2>     la tecla F2
M.lista = {
  -- Grupo "Archivos": cada grupo es un apartado de la ventana de F1.
  { 'Archivos', {
    -- Guarda el archivo. Si no tiene nombre, lo pide.
    { 'Ctrl+Shift+S / Ctrl+S', { '<C-S-s>', '<C-s>' }, A.guardar, 'Guardar' },
    -- Busca un archivo del proyecto por su nombre.
    { 'Ctrl+Shift+P / Ctrl+P', { '<C-S-p>', '<C-p>' }, A.abrir_archivo, 'Abrir archivo' },
    -- Cierra la pestaña y pregunta si hay cambios.
    { 'Ctrl+Shift+W / Ctrl+W', { '<C-S-w>', '<C-w>' }, A.cerrar_pestana, 'Cerrar pestaña' },
    -- Sale del editor. "true": también desde la terminal integrada.
    { 'Ctrl+Shift+Q / Ctrl+Q', { '<C-S-q>', '<C-q>' }, A.salir, 'Salir', true },
  } },
  -- Grupo "Editar".
  { 'Editar', {
    -- Deshace, palabra a palabra.
    { 'Ctrl+Shift+Z / Ctrl+Z', { '<C-S-z>', '<C-z>' }, A.deshacer, 'Deshacer' },
    -- Rehace lo deshecho.
    { 'Ctrl+Shift+Y / Ctrl+Y', { '<C-S-y>', '<C-y>' }, A.rehacer, 'Rehacer' },
    -- Copia al portapapeles del sistema.
    { 'Ctrl+Shift+C / Ctrl+C', { '<C-S-c>', '<C-c>' }, A.copiar, 'Copiar (sin selección: la línea)' },
    -- Corta al portapapeles del sistema.
    { 'Ctrl+Shift+X / Ctrl+X', { '<C-S-x>', '<C-x>' }, A.cortar, 'Cortar (sin selección: la línea)' },
    -- Pega. También en la terminal integrada, con Shift.
    { 'Ctrl+Shift+V / Ctrl+V', { '<C-S-v>', '<C-v>' }, A.pegar, 'Pegar', true },
    -- Selecciona el archivo entero.
    { 'Ctrl+Shift+A / Ctrl+A', { '<C-S-a>', '<C-a>' }, A.seleccionar_todo, 'Seleccionar todo' },
    -- Comenta o descomenta. Tantas teclas porque cada terminal envía Ctrl+/ a su
    -- manera. <C-S-7> es por el teclado español, donde "/" es Shift+7.
    { 'Ctrl+/ / Alt+C', { '<C-/>', '<C-_>', '<C-S-/>', '<C-S-7>', '<A-c>' }, A.comentar, 'Comentar línea' },
    -- Selecciona la palabra y va sumando las que son iguales.
    { 'Ctrl+Shift+D / Ctrl+D', { '<C-S-d>', '<C-d>' }, A.siguiente_ocurrencia, 'Elegir la siguiente igual (Esc aplica)' },
  } },
  -- Grupo "Buscar".
  { 'Buscar', {
    -- Busca dentro del archivo abierto.
    { 'Ctrl+Shift+F / Ctrl+F', { '<C-S-f>', '<C-f>' }, A.buscar, 'Buscar en este archivo' },
    -- Busca y reemplaza, preguntando en cada caso.
    { 'Ctrl+Shift+H / Ctrl+H', { '<C-S-h>', '<C-h>' }, A.reemplazar, 'Reemplazar' },
    -- Busca en todos los archivos de la carpeta.
    { 'Alt+F', { '<A-f>', '<A-S-f>' }, A.buscar_proyecto, 'Buscar en todo el proyecto' },
  } },
  -- Grupo "Código": lo responde el servidor de cada lenguaje.
  { 'Código', {
    -- Salta a donde se definió.
    { 'F12', { '<F12>' }, A.definicion, 'Ir a la definición' },
    -- Cambia un nombre en todos los sitios.
    { 'F2', { '<F2>' }, A.renombrar, 'Renombrar símbolo' },
    -- Explica la función que hay bajo el cursor.
    { 'Alt+H', { '<A-h>' }, A.documentacion, 'Ver documentación' },
    -- Propone arreglos.
    { 'Ctrl+. / Alt+.', { '<C-.>', '<C-S-.>', '<A-.>' }, A.acciones_rapidas, 'Acciones rápidas' },
  } },
  -- Grupo "Paneles".
  { 'Paneles', {
    -- Abre o cierra el explorador.
    { 'Ctrl+Shift+B, Ctrl+B, Alt+B', { '<C-S-b>', '<C-b>', '<A-b>' }, A.explorador, 'Explorador de archivos', true },
    -- Abre o cierra la terminal. Ctrl+ñ no llega desde todos los terminales.
    { 'Ctrl+ñ, Ctrl+`, Alt+T', { '<C-ñ>', '<C-S-ñ>', '<C-`>', '<C-S-`>', '<A-t>' }, A.terminal, 'Terminal integrada', true },
    -- Abre o cierra la ventana del centro con las carpetas y sus archivos.
    -- Konsole se queda Ctrl+Tab (vuelve a su última pestaña): por eso también Alt+A.
    { 'Ctrl+Tab, Alt+A', { '<C-Tab>', '<C-S-Tab>', '<A-a>', '<A-S-a>' }, A.selector, 'Selector de archivos', true },
    -- Pasa a la pestaña siguiente.
    { 'Ctrl+PgDn', { '<C-PageDown>' }, A.pestana_siguiente, 'Pestaña siguiente' },
    -- Pasa a la anterior.
    { 'Ctrl+PgUp', { '<C-PageUp>' }, A.pestana_anterior, 'Pestaña anterior' },
    -- Abre la barra "/". Esc se conecta más abajo, porque hace más cosas.
    { 'Esc, Ctrl+Shift+K, Ctrl+K', { '<C-S-k>', '<C-k>' }, A.barra, 'Barra de comandos', true },
    -- Muestra la ayuda.
    { 'F1', { '<F1>' }, A.ayuda, 'Esta ayuda', true },
  } },
}

-- Conecta todas las teclas de la lista. Se llama una vez, al arrancar.
function M.activar()
  -- Recorre los grupos...
  for _, grupo in ipairs(M.lista) do
    -- ...y los atajos de cada grupo.
    for _, fila in ipairs(grupo[2]) do
      -- Saca los datos de la fila: fila[1] es el texto de la ayuda y aquí no se usa.
      local teclas, accion, descripcion, en_terminal = fila[2], fila[3], fila[4], fila[5]
      -- Un atajo puede tener varias teclas: se conectan todas.
      for _, tecla in ipairs(teclas) do
        -- Dónde funciona: n = normal, i = escribiendo, x y s = con texto seleccionado.
        local modos = { 'n', 'i', 'x', 's' }
        -- Ctrl+letra a secas se deja a la terminal (Ctrl+C debe parar programas).
        -- t = dentro de la terminal. El patrón reconoce Ctrl+letra sin Shift.
        if en_terminal and not tecla:match('^<C%-%a>$') then table.insert(modos, 't') end
        -- Conecta la tecla con la acción. La función intermedia evita que Neovim le pase
        -- datos que la acción no espera.
        vim.keymap.set(modos, tecla, function() accion() end, { desc = descripcion })
      end
    end
  end

  -- Tab y Shift+Tab: sangrar la selección o la línea.
  -- Con texto seleccionado, Tab añade sangría.
  vim.keymap.set({ 'x', 's' }, '<Tab>', A.sangrar, { desc = 'Sangrar' })
  -- Shift+Tab la quita, con selección o sin ella.
  vim.keymap.set({ 'i', 'x', 's' }, '<S-Tab>', A.quitar_sangria, { desc = 'Quitar sangría' })

  -- Con un menú abierto o texto seleccionado, Esc solo cierra eso.
  -- La función escape decide: terminar con varios cursores o abrir la barra.
  vim.keymap.set({ 'n', 'i' }, '<Esc>', A.escape, { desc = 'Barra de comandos' })

  -- "/" fuera de la escritura abre la barra, nunca la búsqueda de Vim.
  -- Solo en modo normal ('n'): escribiendo, "/" es una barra corriente.
  vim.keymap.set('n', '/', A.barra, { desc = 'Barra de comandos' })

  -- Vim deshace de golpe todo lo escrito: se corta en cada palabra para que
  -- Ctrl+Z vaya paso a paso (en Enter lo hace plugins/editor.lua).
  -- <C-g>u es la orden de Vim para "pon aquí un punto de deshacer".
  vim.keymap.set('i', '<Space>', '<C-g>u<Space>')

  -- Pegar también dentro de la barra de comandos.
  -- 'c' es la línea de abajo. <C-r>+ significa "escribe lo del portapapeles".
  vim.keymap.set('c', '<C-v>', '<C-r>+')
  -- Lo mismo con Shift.
  vim.keymap.set('c', '<C-S-v>', '<C-r>+')
end

return M
