-- Todos los atajos. La ventana de F1 se genera con esta misma lista.
--
-- Cada fila: { texto de la ayuda, { teclas }, acción, descripción, terminal? }
-- Muchos terminales envían lo mismo para Ctrl+Shift+S que para Ctrl+S, o se
-- quedan con la versión con Shift. Por eso cada atajo tiene las dos formas.
-- terminal = true: también funciona dentro de la terminal integrada.
local A = require('code-t.acciones')
local M = {}

M.lista = {
  { 'Archivos', {
    { 'Ctrl+Shift+S  o  Ctrl+S', { '<C-S-s>', '<C-s>' }, A.guardar, 'Guardar' },
    { 'Ctrl+Shift+P  o  Ctrl+P', { '<C-S-p>', '<C-p>' }, A.abrir_archivo, 'Abrir archivo' },
    { 'Ctrl+Shift+W  o  Ctrl+W', { '<C-S-w>', '<C-w>' }, A.cerrar_pestana, 'Cerrar pestaña' },
    { 'Ctrl+Shift+Q  o  Ctrl+Q', { '<C-S-q>', '<C-q>' }, A.salir, 'Salir', true },
  } },
  { 'Editar', {
    { 'Ctrl+Shift+Z  o  Ctrl+Z', { '<C-S-z>', '<C-z>' }, A.deshacer, 'Deshacer' },
    { 'Ctrl+Shift+Y  o  Ctrl+Y', { '<C-S-y>', '<C-y>' }, A.rehacer, 'Rehacer' },
    { 'Ctrl+Shift+C  o  Ctrl+C', { '<C-S-c>', '<C-c>' }, A.copiar, 'Copiar (sin selección: la línea)' },
    { 'Ctrl+Shift+X  o  Ctrl+X', { '<C-S-x>', '<C-x>' }, A.cortar, 'Cortar (sin selección: la línea)' },
    { 'Ctrl+Shift+V  o  Ctrl+V', { '<C-S-v>', '<C-v>' }, A.pegar, 'Pegar', true },
    { 'Ctrl+Shift+A  o  Ctrl+A', { '<C-S-a>', '<C-a>' }, A.seleccionar_todo, 'Seleccionar todo' },
    { 'Ctrl+/  o  Alt+C', { '<C-/>', '<C-_>', '<C-S-/>', '<C-S-7>', '<A-c>' }, A.comentar, 'Comentar línea' },
    { 'Ctrl+Shift+D  o  Ctrl+D', { '<C-S-d>', '<C-d>' }, A.siguiente_ocurrencia, 'Elegir la siguiente igual (Esc aplica)' },
  } },
  { 'Buscar', {
    { 'Ctrl+Shift+F  o  Ctrl+F', { '<C-S-f>', '<C-f>' }, A.buscar, 'Buscar en este archivo' },
    { 'Ctrl+Shift+H  o  Ctrl+H', { '<C-S-h>', '<C-h>' }, A.reemplazar, 'Reemplazar' },
    { 'Alt+F', { '<A-f>', '<A-S-f>' }, A.buscar_proyecto, 'Buscar en todo el proyecto' },
  } },
  { 'Código', {
    { 'F12', { '<F12>' }, A.definicion, 'Ir a la definición' },
    { 'F2', { '<F2>' }, A.renombrar, 'Renombrar símbolo' },
    { 'Ctrl+.  o  Alt+.', { '<C-.>', '<C-S-.>', '<A-.>' }, A.acciones_rapidas, 'Acciones rápidas' },
  } },
  { 'Paneles', {
    { 'Ctrl+Shift+B, Ctrl+B o Alt+B', { '<C-S-b>', '<C-b>', '<A-b>' }, A.explorador, 'Explorador de archivos', true },
    { 'Ctrl+ñ, Ctrl+` o Alt+T', { '<C-ñ>', '<C-S-ñ>', '<C-`>', '<C-S-`>', '<A-t>' }, A.terminal, 'Terminal integrada', true },
    { 'Ctrl+Tab, Ctrl+RePág/AvPág', { '<C-Tab>', '<C-PageDown>' }, A.pestana_siguiente, 'Pestaña siguiente (AvPág)' },
    { 'Ctrl+Shift+Tab', { '<C-S-Tab>', '<C-PageUp>' }, A.pestana_anterior, 'Pestaña anterior (RePág)' },
    { 'Esc, Ctrl+Shift+K o Ctrl+K', { '<C-S-k>', '<C-k>' }, A.barra, 'Barra de comandos', true },
    { 'F1', { '<F1>' }, A.ayuda, 'Esta ayuda', true },
  } },
}

function M.activar()
  for _, grupo in ipairs(M.lista) do
    for _, fila in ipairs(grupo[2]) do
      local teclas, accion, descripcion, en_terminal = fila[2], fila[3], fila[4], fila[5]
      for _, tecla in ipairs(teclas) do
        local modos = { 'n', 'i', 'x', 's' }
        -- Ctrl+letra a secas se deja a la terminal (Ctrl+C debe parar programas).
        if en_terminal and not tecla:match('^<C%-%a>$') then table.insert(modos, 't') end
        vim.keymap.set(modos, tecla, function() accion() end, { desc = descripcion })
      end
    end
  end

  -- Tab y Shift+Tab: sangrar la selección o la línea.
  vim.keymap.set({ 'x', 's' }, '<Tab>', A.sangrar, { desc = 'Sangrar' })
  vim.keymap.set({ 'i', 'x', 's' }, '<S-Tab>', A.quitar_sangria, { desc = 'Quitar sangría' })

  -- Con un menú abierto o texto seleccionado, Esc solo cierra eso.
  vim.keymap.set({ 'n', 'i' }, '<Esc>', A.escape, { desc = 'Barra de comandos' })

  -- "/" fuera de la escritura abre la barra, nunca la búsqueda de Vim.
  vim.keymap.set('n', '/', A.barra, { desc = 'Barra de comandos' })

  -- Vim deshace de golpe todo lo escrito: se corta en cada palabra para que
  -- Ctrl+Z vaya paso a paso (en Enter lo hace plugins/editor.lua).
  vim.keymap.set('i', '<Space>', '<C-g>u<Space>')

  -- Pegar también dentro de la barra de comandos.
  vim.keymap.set('c', '<C-v>', '<C-r>+')
  vim.keymap.set('c', '<C-S-v>', '<C-r>+')
end

return M
