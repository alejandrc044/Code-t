-- Ventana de ayuda (F1). Se genera con las listas de atajos.lua y comandos.lua.
local M = {}

function M.abrir()
  local lineas = {}
  local function fila(tecla, texto)
    local hueco = math.max(1, 32 - vim.fn.strdisplaywidth(tecla))
    table.insert(lineas, '  ' .. tecla .. (' '):rep(hueco) .. texto)
  end

  table.insert(lineas, 'Comandos (pulsa Esc, escribe y Enter)')
  local comandos = require('code-t.comandos')
  for _, n in ipairs(comandos.nombres()) do fila(n, comandos.lista[n:sub(2)][1]) end

  for _, grupo in ipairs(require('code-t.atajos').lista) do
    vim.list_extend(lineas, { '', grupo[1] })
    for _, f in ipairs(grupo[2]) do fila(f[1], f[4]) end
  end

  vim.list_extend(lineas, { '', 'Escribir' })
  fila('Shift+flechas', 'Seleccionar texto')
  fila('Tab / Shift+Tab', 'Sangrar / quitar sangría')
  fila('Tab o Enter (menú abierto)', 'Aceptar sugerencia')
  fila('Ctrl+Espacio', 'Pedir sugerencias')
  vim.list_extend(lineas, { '', 'Explorador' })
  fila('Enter o doble clic', 'Abrir')
  fila('a / r / d', 'Crear / renombrar / borrar')
  vim.list_extend(lineas, { '', 'Si tu terminal se queda con un atajo, usa la otra forma.' })

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lineas)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'
  local ancho = math.min(74, vim.o.columns - 4)
  local alto = math.min(#lineas, vim.o.lines - 6)
  local ventana = vim.api.nvim_open_win(buf, true, {
    relative = 'editor', style = 'minimal', border = 'rounded',
    title = ' Atajos de code-t ', title_pos = 'center',
    footer = ' Flechas: ver más  |  Esc: cerrar ', footer_pos = 'center',
    width = ancho, height = alto,
    col = math.floor((vim.o.columns - ancho) / 2),
    row = math.max(0, math.floor((vim.o.lines - alto) / 2) - 1),
  })
  vim.fn.matchadd('Title', '^\\S.*$', 10, -1, { window = ventana })
  for _, tecla in ipairs({ '<Esc>', 'q', '<F1>' }) do
    vim.keymap.set({ 'n', 'i' }, tecla, function() vim.api.nvim_win_close(ventana, true) end,
      { buffer = buf, nowait = true })
  end
end

return M
