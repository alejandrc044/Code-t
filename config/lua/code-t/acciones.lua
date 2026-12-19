-- Lo que hace cada atajo o comando "/". Se enlazan en atajos.lua y comandos.lua.
local M = {}

-- ¿Es un archivo que se puede editar? (no el explorador, la terminal, etc.)
function M.es_editor(buf)
  buf = buf or 0
  return vim.bo[buf].buftype == '' and vim.bo[buf].modifiable
end

-- 'i': van delante de lo que ya se haya tecleado, para no alterar el orden.
local function teclear(teclas)
  vim.api.nvim_feedkeys(vim.keycode(teclas), 'ni', false)
end

-- Devuelve inicio, fin y tipo de la selección, o nil si no hay.
local function seleccion()
  local tipos = { v = 'v', V = 'V', ['\22'] = '\22', s = 'v', S = 'V', ['\19'] = '\22' }
  local tipo = tipos[vim.fn.mode()]
  if tipo then return vim.fn.getpos('v'), vim.fn.getpos('.'), tipo end
end

-- Primera y última línea seleccionadas (o la línea actual).
local function lineas()
  local a, b = seleccion()
  if not a then
    local l = vim.fn.line('.')
    return l, l
  end
  if a[2] > b[2] then a, b = b, a end
  local ultima = b[2]
  -- Si la selección acaba justo al principio de una línea, esa línea no cuenta.
  if ultima > a[2] and b[3] == 1 then ultima = ultima - 1 end
  return a[2], ultima
end

---------------------------------------------------------------- Archivos

-- Devuelve true solo si el archivo ha quedado guardado.
function M.guardar()
  if vim.bo.buftype ~= '' then return false end
  local nombre = ''
  if vim.api.nvim_buf_get_name(0) == '' then
    nombre = vim.fn.input({
      prompt = 'Guardar como: ',
      default = vim.fn.getcwd() .. '/',
      completion = 'file',
      cancelreturn = '',
    })
    if nombre == '' or nombre:sub(-1) == '/' then return false end
  end
  vim.cmd('redraw') -- si quedan mensajes en pantalla, Vim se para a pedir Enter
  -- "++p" crea las carpetas que falten
  local ok, fallo = pcall(vim.cmd, 'write ++p ' .. vim.fn.fnameescape(nombre))
  if not ok then
    vim.notify('No se ha guardado: ' .. fallo, vim.log.levels.WARN)
    return false
  end
  if nombre ~= '' then vim.cmd('filetype detect') end
  return true
end

-- Pregunta qué hacer con los cambios. Devuelve 'guardar', 'descartar' o nil.
local function preguntar(mensaje, verbo)
  local opciones = ('&Guardar y %s\n%s &sin guardar\n&Cancelar'):format(
    verbo, verbo:sub(1, 1):upper() .. verbo:sub(2))
  return ({ 'guardar', 'descartar' })[vim.fn.confirm(mensaje, opciones, 1, 'Question')]
end

function M.salir()
  local pendientes = vim.tbl_filter(function(b)
    return vim.bo[b].modified and vim.bo[b].buftype == ''
  end, vim.api.nvim_list_bufs())

  if #pendientes > 0 then
    local nombres = vim.tbl_map(function(b)
      local n = vim.api.nvim_buf_get_name(b)
      return '  ' .. (n == '' and '(sin nombre)' or vim.fn.fnamemodify(n, ':~:.'))
    end, pendientes)
    local r = preguntar('Hay cambios sin guardar:\n' .. table.concat(nombres, '\n'), 'salir')
    if not r then return end
    if r == 'guardar' then
      for _, b in ipairs(pendientes) do
        -- Si uno no se puede guardar, no se sale: así no se pierde nada.
        if not vim.api.nvim_buf_call(b, M.guardar) then return end
      end
    end
  end
  vim.cmd('qall!')
end

function M.cerrar_pestana(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype ~= '' then return end
  if vim.bo[buf].modified then
    local r = preguntar('Este archivo tiene cambios sin guardar.', 'cerrar')
    if not r or (r == 'guardar' and not vim.api.nvim_buf_call(buf, M.guardar)) then return end
  end
  -- Pone otro archivo en sus ventanas para no descolocar los paneles.
  local otros = vim.tbl_filter(function(b)
    return b ~= buf and vim.bo[b].buflisted and vim.bo[b].buftype == ''
  end, vim.api.nvim_list_bufs())
  local previo = vim.fn.bufnr('#')
  local destino = vim.tbl_contains(otros, previo) and previo or otros[#otros]
    or vim.api.nvim_create_buf(true, false)
  for _, ventana in ipairs(vim.fn.win_findbuf(buf)) do
    vim.api.nvim_win_set_buf(ventana, destino)
  end
  vim.api.nvim_buf_delete(buf, { force = true })
end

---------------------------------------------------------------- Edición

function M.deshacer() if M.es_editor() then vim.cmd('silent undo') end end
function M.rehacer() if M.es_editor() then vim.cmd('silent redo') end end

-- Sin selección copia la línea entera, como VSCode.
function M.copiar()
  local a, b, tipo = seleccion()
  if a then
    vim.fn.setreg('+', vim.fn.getregion(a, b, { type = tipo }), tipo)
  else
    vim.fn.setreg('+', { vim.fn.getline('.') }, 'V')
  end
end

function M.cortar()
  if not M.es_editor() then return end
  M.copiar()
  if not seleccion() then
    vim.cmd('delete _')
  elseif vim.fn.mode():find('[vV\22]') then
    teclear('"_d')
  else
    teclear('<BS>')
  end
end

function M.pegar()
  vim.api.nvim_paste(vim.fn.getreg('+'), true, -1)
end

function M.seleccionar_todo()
  if M.es_editor() then teclear('<C-Home><C-S-End>') end
end

function M.comentar()
  if not M.es_editor() then return end
  local l1, l2 = lineas()
  -- shortcut: función interna de Neovim (la de `gc`), la única que conserva la
  -- selección; si una versión nueva la quita, usar el operador `gc`.
  require('vim._comment').toggle_lines(l1, l2, vim.api.nvim_win_get_cursor(0))
end

local function sangrar(signo)
  return function()
    if not M.es_editor() then return end
    local l1, l2 = lineas()
    local pos = vim.fn.getcurpos()
    local antes = #vim.fn.getline('.')
    vim.cmd(('silent %d,%d%s'):format(l1, l2, signo))
    pos[3] = math.max(1, pos[3] + #vim.fn.getline('.') - antes)
    vim.fn.setpos('.', pos)
  end
end
M.sangrar = sangrar('>')
M.quitar_sangria = sangrar('<')

---------------------------------------------------------------- Buscar

local function telescope(nombre, opciones)
  return function() require('telescope.builtin')[nombre](opciones or {}) end
end

function M.buscar()
  if not M.es_editor() then return end
  require('telescope.builtin').current_buffer_fuzzy_find({
    prompt_title = 'Buscar en este archivo',
    sorter = require('telescope.sorters').get_substr_matcher(),
  })
end
M.abrir_archivo = telescope('find_files', { prompt_title = 'Abrir archivo' })
M.buscar_proyecto = telescope('live_grep', { prompt_title = 'Buscar en todo el proyecto' })

function M.reemplazar()
  if not M.es_editor() then return end
  local CANCELADO = '\27'
  local viejo = vim.fn.input({ prompt = 'Buscar: ', cancelreturn = CANCELADO })
  if viejo == CANCELADO or viejo == '' then return end
  local nuevo = vim.fn.input({ prompt = 'Reemplazar por: ', cancelreturn = CANCELADO })
  if nuevo == CANCELADO then return end
  -- \V: el texto se busca tal cual, sin símbolos especiales.
  local orden = ('/\\V%s/%s/gc'):format(vim.fn.escape(viejo, '/\\'), vim.fn.escape(nuevo, '/\\&~'))
  local ok, fallo = pcall(vim.api.nvim_cmd,
    { cmd = 'substitute', range = { 1, vim.fn.line('$') }, args = { orden },
      mods = { keeppatterns = true } }, {})
  if not ok then
    vim.notify(fallo:find('E486') and ('No se ha encontrado: ' .. viejo) or fallo, vim.log.levels.WARN)
  end
end

---------------------------------------------------------------- Código

M.definicion = telescope('lsp_definitions')
function M.renombrar() vim.lsp.buf.rename() end
function M.acciones_rapidas() vim.lsp.buf.code_action() end

-- Primera vez: selecciona la palabra. Siguientes: suma la próxima igual.
-- El plugin copia lo escrito a los demás sitios al pulsar Esc (no en vivo).
function M.siguiente_ocurrencia()
  if not M.es_editor() then return end
  if not seleccion() then
    local lin, col = vim.fn.line('.'), vim.fn.col('.')
    teclear(('<C-\\><C-n><Cmd>call cursor(%d,%d)<CR>viw<C-g>'):format(lin, col))
    return
  end
  if vim.fn.mode():find('[sS\19]') then teclear('<C-g>') end -- el plugin necesita modo visual
  vim.schedule(function()
    local mc = require('multicursor-nvim')
    mc.matchAddCursor(1)
    vim.api.nvim_echo({ { ('%d sitios: escribe el texto nuevo y pulsa Esc para aplicarlo'):format(mc.numCursors()) } }, false, {})
  end)
end

-- Esc: termina con los cursores múltiples o abre la barra de comandos.
function M.escape()
  local mc = require('multicursor-nvim')
  if not mc.hasCursors() then return M.barra() end
  if vim.fn.mode() == 'i' then teclear('<Esc>') end
  vim.defer_fn(function()
    mc.clearCursors()
    if M.es_editor() then vim.cmd('startinsert') end
  end, 50)
end

---------------------------------------------------------------- Paneles

function M.explorador() vim.cmd('Neotree toggle left') end
function M.terminal() require('toggleterm').toggle() end
function M.pestana_siguiente() if M.es_editor() then vim.cmd('BufferLineCycleNext') end end
function M.pestana_anterior() if M.es_editor() then vim.cmd('BufferLineCyclePrev') end end
function M.barra() require('code-t.comandos').abrir() end
function M.ayuda() require('code-t.ayuda').abrir() end

return M
