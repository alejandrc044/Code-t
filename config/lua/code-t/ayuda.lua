-- Ventana de ayuda (F1). Se genera con las listas de atajos.lua y comandos.lua.
-- Función que traduce un texto.
local T = require('code-t.idioma').T
-- Lo que este archivo ofrece a los demás.
local M = {}

-- Crea y muestra la ventana.
function M.abrir()
  -- El texto de la ventana, una línea por elemento.
  local lineas = {}
  -- Añade una línea con dos columnas: la tecla y lo que hace.
  local function fila(tecla, texto)
    -- Traduce el nombre de la tecla, por si lleva palabras ("Shift+flechas").
    tecla = T(tecla)
    -- Espacios hasta la columna 32, como mínimo uno. strdisplaywidth mide el ancho en
    -- pantalla: un carácter chino ocupa dos huecos.
    local hueco = math.max(1, 32 - vim.fn.strdisplaywidth(tecla))
    -- rep repite el espacio tantas veces como haga falta.
    table.insert(lineas, '  ' .. tecla .. (' '):rep(hueco) .. T(texto))
  end

  -- Primer apartado: los comandos "/".
  table.insert(lineas, T('Comandos (pulsa Esc, escribe y Enter)'))
  -- Se carga aquí y no arriba porque comandos.lua y este archivo se necesitan
  -- el uno al otro.
  local comandos = require('code-t.comandos')
  -- Una fila por comando: nombre y descripción.
  for _, c in ipairs(comandos.lista) do fila(comandos.nombre(c), c[1]) end

  -- Después, un apartado por cada grupo de atajos.
  for _, grupo in ipairs(require('code-t.atajos').lista) do
    -- Una línea en blanco y el título del grupo.
    vim.list_extend(lineas, { '', T(grupo[1]) })
    -- Una fila por atajo: f[1] es la tecla y f[4] la descripción.
    for _, f in ipairs(grupo[2]) do fila(f[1], f[4]) end
  end

  -- Teclas que no están en atajos.lua porque las gestionan Neovim o los plugins.
  vim.list_extend(lineas, { '', T('Escribir') })
  -- Cada fila: la tecla y lo que hace.
  fila('Shift+flechas', 'Seleccionar texto')
  -- Mueve el texto a la derecha o a la izquierda.
  fila('Tab / Shift+Tab', 'Sangrar / quitar sangría')
  -- Con el menú de sugerencias abierto.
  fila('Tab o Enter (menú abierto)', 'Aceptar sugerencia')
  -- Para abrir el menú a mano.
  fila('Ctrl+Espacio', 'Pedir sugerencias')
  -- Teclas del explorador de archivos (a = crear, r = renombrar, d = borrar).
  vim.list_extend(lineas, { '', T('Explorador') })
  -- Abre un archivo o despliega una carpeta.
  fila('Enter o clic', 'Abrir')
  -- Retroceso: sube a la carpeta de arriba (así se ven otras carpetas).
  fila('Retroceso', 'Ir a la carpeta de arriba')
  -- Las tres letras, en ese orden.
  fila('a / r / d', 'Crear / renombrar / borrar')
  -- Un consejo al final.
  vim.list_extend(lineas, { '', T('Si tu terminal se queda con un atajo, usa la otra forma.') })

  -- Crea un "archivo" temporal: fuera de las pestañas (false) y sin guardar (true).
  local buf = vim.api.nvim_create_buf(false, true)
  -- Mete el texto dentro: desde la línea 0 hasta el final (-1).
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lineas)
  -- No deja modificarlo.
  vim.bo[buf].modifiable = false
  -- Al cerrar la ventana, se borra de la memoria.
  vim.bo[buf].bufhidden = 'wipe'
  -- Ancho: 74 columnas, o menos si el terminal es más estrecho.
  local ancho = math.min(74, vim.o.columns - 4)
  -- Alto: lo que ocupe el texto, sin pasarse de la pantalla.
  local alto = math.min(#lineas, vim.o.lines - 6)
  -- Abre la ventana flotante y pone el cursor en ella (true).
  local ventana = vim.api.nvim_open_win(buf, true, {
    -- Se coloca respecto a toda la pantalla, sin números de línea y con borde redondo.
    relative = 'editor', style = 'minimal', border = 'rounded',
    -- Título, centrado arriba.
    title = T(' Atajos de code-t '), title_pos = 'center',
    -- Pie, centrado abajo.
    footer = T(' Flechas: ver más  |  Esc: cerrar '), footer_pos = 'center',
    -- Tamaño calculado antes.
    width = ancho, height = alto,
    -- Centrada en horizontal: la mitad del espacio que sobra. floor quita decimales.
    col = math.floor((vim.o.columns - ancho) / 2),
    -- Centrada en vertical, sin salirse por arriba.
    row = math.max(0, math.floor((vim.o.lines - alto) / 2) - 1),
  })
  -- Colorea como título las líneas que no empiezan por un espacio (^\\S).
  vim.fn.matchadd('Title', '^\\S.*$', 10, -1, { window = ventana })
  -- Con cualquiera de estas tres teclas...
  for _, tecla in ipairs({ '<Esc>', 'q', '<F1>' }) do
    -- ...se cierra la ventana.
    vim.keymap.set({ 'n', 'i' }, tecla, function() vim.api.nvim_win_close(ventana, true) end,
      -- Solo dentro de esta ventana (buffer), y sin esperar a otra tecla (nowait).
      { buffer = buf, nowait = true })
  end
end

return M
