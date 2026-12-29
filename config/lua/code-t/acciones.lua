-- Lo que hace cada atajo o comando "/". Se enlazan en atajos.lua y comandos.lua.
-- Función que traduce un texto al idioma actual.
local T = require('code-t.idioma').T
-- Todas las acciones se guardan en M para que otros archivos las usen.
local M = {}

-- ¿Es un archivo que se puede editar? (no el explorador, la terminal, etc.)
-- "buf" es el número con el que Neovim identifica cada archivo abierto.
function M.es_editor(buf)
  -- Si no se indica ninguno, 0 significa "el actual".
  buf = buf or 0
  -- buftype vacío = archivo normal. modifiable = se puede cambiar.
  return vim.bo[buf].buftype == '' and vim.bo[buf].modifiable
end

-- 'i': van delante de lo que ya se haya tecleado, para no alterar el orden.
-- Hace como si el usuario pulsara unas teclas.
local function teclear(teclas)
  -- keycode convierte textos como '<BS>' en la tecla de verdad.
  -- 'n': usa el significado original de las teclas, no nuestros atajos.
  vim.api.nvim_feedkeys(vim.keycode(teclas), 'ni', false)
end

-- Devuelve inicio, fin y tipo de la selección, o nil si no hay.
-- Uso interno: solo la usan las funciones de este archivo.
local function seleccion()
  -- Modos con texto seleccionado y su tipo: v = por letras, V = por líneas,
  -- \22 = en bloque. Los de la "s" son los mismos en "modo selección", en el que
  -- escribir sustituye lo marcado.
  local tipos = { v = 'v', V = 'V', ['\22'] = '\22', s = 'v', S = 'V', ['\19'] = '\22' }
  -- Mira si el modo actual es uno de esos.
  local tipo = tipos[vim.fn.mode()]
  -- getpos('v') es donde empezó la selección y getpos('.') donde está el cursor.
  if tipo then return vim.fn.getpos('v'), vim.fn.getpos('.'), tipo end
end

-- Primera y última línea seleccionadas (o la línea actual).
-- La usan comentar y sangrar, que trabajan con líneas enteras.
local function lineas()
  -- a y b son los dos extremos de la selección.
  local a, b = seleccion()
  -- Sin selección: la línea del cursor es la primera y la última.
  if not a then
    -- Número de la línea del cursor.
    local l = vim.fn.line('.')
    -- La misma, dos veces: primera y última.
    return l, l
  end
  -- Si se seleccionó de abajo arriba, les da la vuelta. El elemento [2] es la línea.
  if a[2] > b[2] then a, b = b, a end
  -- Última línea seleccionada.
  local ultima = b[2]
  -- Si la selección acaba justo al principio de una línea, esa línea no cuenta.
  -- El elemento [3] es la columna.
  if ultima > a[2] and b[3] == 1 then ultima = ultima - 1 end
  -- Entrega las dos líneas.
  return a[2], ultima
end

---------------------------------------------------------------- Archivos

-- Devuelve true solo si el archivo ha quedado guardado.
function M.guardar()
  -- Si no es un archivo (explorador, terminal...), no hay nada que guardar.
  if vim.bo.buftype ~= '' then return false end
  -- Vacío significa "guárdalo con el nombre que ya tiene".
  local nombre = ''
  -- ¿Todavía no tiene nombre? Entonces hay que pedirlo.
  if vim.api.nvim_buf_get_name(0) == '' then
    -- Pregunta en la línea de abajo.
    nombre = vim.fn.input({
      -- Texto de la pregunta.
      prompt = T('Guardar como: '),
      -- Propone la carpeta actual (getcwd) para completar el nombre.
      default = vim.fn.getcwd() .. '/',
      -- Tab completa nombres de archivos y carpetas.
      completion = 'file',
      -- Con Esc devuelve un texto vacío.
      cancelreturn = '',
    })
    -- Si se canceló, o solo se dejó la carpeta, no guarda.
    if nombre == '' or nombre:sub(-1) == '/' then return false end
  end
  vim.cmd('redraw') -- si quedan mensajes en pantalla, Vim se para a pedir Enter
  -- "++p" crea las carpetas que falten
  -- write es la orden de guardar. pcall recoge el fallo si lo hay.
  -- fnameescape protege espacios y símbolos del nombre.
  local ok, fallo = pcall(vim.cmd, 'write ++p ' .. vim.fn.fnameescape(nombre))
  -- Si ha fallado (sin permiso, disco lleno...), lo dice y devuelve "no".
  if not ok then
    -- Enseña el motivo que ha dado Neovim.
    vim.notify(T('No se ha guardado: ') .. fallo, vim.log.levels.WARN)
    -- "No se ha guardado": quien llame sabrá que no debe cerrar nada.
    return false
  end
  -- Si el nombre es nuevo, averigua el lenguaje por su extensión.
  if nombre ~= '' then vim.cmd('filetype detect') end
  -- Todo ha ido bien.
  return true
end

-- Pregunta qué hacer con los cambios. Devuelve 'guardar', 'descartar' o nil.
local function preguntar(mensaje, opciones)
  -- confirm muestra la pregunta y devuelve el número de la opción elegida.
  -- 1 = guardar, 2 = descartar. Con 3 (o Esc) la lista no tiene nada: nil.
  -- El 1 del final es la opción por defecto al pulsar Enter.
  return ({ 'guardar', 'descartar' })[vim.fn.confirm(mensaje, opciones, 1, 'Question')]
end

-- La usan /exit y Ctrl+Q.
function M.salir()
  -- Busca los archivos con cambios sin guardar.
  local pendientes = vim.tbl_filter(function(b)
    -- modified = tiene cambios. buftype vacío = es un archivo de verdad.
    return vim.bo[b].modified and vim.bo[b].buftype == ''
  -- La lista de todo lo que hay abierto.
  end, vim.api.nvim_list_bufs())

  -- Solo pregunta si hay alguno.
  if #pendientes > 0 then
    -- Prepara los nombres para enseñarlos.
    local nombres = vim.tbl_map(function(b)
      -- Ruta completa del archivo.
      local n = vim.api.nvim_buf_get_name(b)
      -- La acorta: ':~:.' quita la carpeta actual o pone ~ en lugar de /home/usuario.
      return '  ' .. (n == '' and T('(sin nombre)') or vim.fn.fnamemodify(n, ':~:.'))
    -- Se aplica a cada archivo pendiente.
    end, pendientes)
    -- Pregunta, con la lista de archivos debajo. La letra tras "&" es la que se pulsa.
    local r = preguntar(T('Hay cambios sin guardar:') .. '\n' .. table.concat(nombres, '\n'),
      -- Las tres opciones, separadas por saltos de línea (\n).
      T('&Guardar y salir\nSalir &sin guardar\n&Cancelar'))
    -- Cancelado: se queda en el editor.
    if not r then return end
    -- Si ha elegido guardar...
    if r == 'guardar' then
      -- ...guarda uno a uno.
      for _, b in ipairs(pendientes) do
        -- Si uno no se puede guardar, no se sale: así no se pierde nada.
        -- buf_call ejecuta la función como si ese archivo fuera el actual.
        if not vim.api.nvim_buf_call(b, M.guardar) then return end
      end
    end
  end
  -- Cierra todo. La "!" evita otra pregunta: aquí ya está todo decidido.
  vim.cmd('qall!')
end

-- La usan Ctrl+W, /cerrar y la X de cada pestaña.
function M.cerrar_pestana(buf)
  -- Sin número, cierra la pestaña actual.
  buf = buf or vim.api.nvim_get_current_buf()
  -- El explorador y la terminal no son pestañas.
  if vim.bo[buf].buftype ~= '' then return end
  -- Si tiene cambios, pregunta antes.
  if vim.bo[buf].modified then
    -- Pregunta igual que al salir.
    local r = preguntar(T('Este archivo tiene cambios sin guardar.'),
      -- Sus tres opciones.
      T('&Guardar y cerrar\nCerrar &sin guardar\n&Cancelar'))
    -- Si se cancela, o si no se ha podido guardar, no cierra.
    if not r or (r == 'guardar' and not vim.api.nvim_buf_call(buf, M.guardar)) then return end
  end
  -- Pone otro archivo en sus ventanas para no descolocar los paneles.
  -- Los demás archivos abiertos en pestañas.
  local otros = vim.tbl_filter(function(b)
    -- buflisted = aparece en las pestañas.
    return b ~= buf and vim.bo[b].buflisted and vim.bo[b].buftype == ''
  -- Busca entre todo lo que hay abierto.
  end, vim.api.nvim_list_bufs())
  -- '#' es el archivo que se estaba viendo antes de este.
  local previo = vim.fn.bufnr('#')
  -- Qué enseñar ahora: el anterior si sigue abierto; si no, el último de la lista...
  local destino = vim.tbl_contains(otros, previo) and previo or otros[#otros]
    -- ...y si no queda ninguno, uno nuevo vacío.
    or vim.api.nvim_create_buf(true, false)
  -- Busca todos los paneles donde se ve el archivo que se cierra.
  for _, ventana in ipairs(vim.fn.win_findbuf(buf)) do
    -- Y pone en ellos el otro.
    vim.api.nvim_win_set_buf(ventana, destino)
  end
  -- Ya se puede cerrar. force: sin volver a preguntar.
  vim.api.nvim_buf_delete(buf, { force = true })
end

---------------------------------------------------------------- Edición

-- undo es deshacer. silent evita el mensaje de abajo.
function M.deshacer() if M.es_editor() then vim.cmd('silent undo') end end
-- redo es rehacer.
function M.rehacer() if M.es_editor() then vim.cmd('silent redo') end end

-- Sin selección copia la línea entera, como VSCode.
function M.copiar()
  -- Mira si hay algo seleccionado.
  local a, b, tipo = seleccion()
  -- Con selección:
  if a then
    -- getregion da el texto marcado y setreg lo guarda. '+' es el portapapeles
    -- del sistema, el mismo que usan los demás programas.
    vim.fn.setreg('+', vim.fn.getregion(a, b, { type = tipo }), tipo)
  else
    -- Sin selección: copia la línea del cursor. 'V' indica que es una línea entera.
    vim.fn.setreg('+', { vim.fn.getline('.') }, 'V')
  end
end

-- La usan Ctrl+X y Ctrl+Shift+X.
function M.cortar()
  -- En el explorador o la terminal no se corta nada.
  if not M.es_editor() then return end
  -- Cortar es copiar...
  M.copiar()
  -- ...y después borrar. Sin selección, borra la línea.
  if not seleccion() then
    -- El "_" es una papelera: así no se pierde lo que se acaba de copiar.
    vim.cmd('delete _')
  -- Selección en modo visual:
  elseif vim.fn.mode():find('[vV\22]') then
    -- La tecla "d" borra. "_ la manda a la papelera.
    teclear('"_d')
  else
    -- Selección normal (con Shift o ratón): la tecla Retroceso la borra.
    teclear('<BS>')
  end
end

-- La usan Ctrl+V y Ctrl+Shift+V.
function M.pegar()
  -- Lee el portapapeles y lo inserta. Si hay algo seleccionado, lo sustituye.
  vim.api.nvim_paste(vim.fn.getreg('+'), true, -1)
end

-- La usa Ctrl+A.
function M.seleccionar_todo()
  -- Va al principio (Ctrl+Inicio) y selecciona hasta el final (Ctrl+Shift+Fin).
  if M.es_editor() then teclear('<C-Home><C-S-End>') end
end

-- La usan Ctrl+/ y Alt+C.
function M.comentar()
  -- Solo en archivos.
  if not M.es_editor() then return end
  -- Primera y última línea afectadas.
  local l1, l2 = lineas()
  -- shortcut: función interna de Neovim (la de `gc`), la única que conserva la
  -- selección; si una versión nueva la quita, usar el operador `gc`.
  -- Pone o quita el comentario. Neovim sabe qué símbolo usa cada lenguaje.
  require('vim._comment').toggle_lines(l1, l2, vim.api.nvim_win_get_cursor(0))
end

-- Crea una función de sangrar. signo: '>' añade sangría y '<' la quita.
local function sangrar(signo)
  -- Devuelve la función ya preparada, que es la que se conecta a la tecla.
  return function()
    -- Solo en archivos.
    if not M.es_editor() then return end
    -- Líneas afectadas.
    local l1, l2 = lineas()
    -- Recuerda dónde está el cursor.
    local pos = vim.fn.getcurpos()
    -- Y cuántas letras tiene la línea antes del cambio.
    local antes = #vim.fn.getline('.')
    -- Ejecuta, por ejemplo, "3,7>": sangra de la línea 3 a la 7.
    vim.cmd(('silent %d,%d%s'):format(l1, l2, signo))
    -- Mueve el cursor lo mismo que se ha movido el texto, sin salirse por la izquierda.
    pos[3] = math.max(1, pos[3] + #vim.fn.getline('.') - antes)
    -- Coloca el cursor.
    vim.fn.setpos('.', pos)
  end
end
-- Acción de la tecla Tab.
M.sangrar = sangrar('>')
-- Acción de Shift+Tab.
M.quitar_sangria = sangrar('<')

---------------------------------------------------------------- Buscar

-- Crea una función que abre una de las búsquedas de Telescope con un título.
local function telescope(nombre, titulo)
  -- Devuelve una función: el buscador no se carga hasta que se usa.
  return function()
    -- El título se traduce al abrir, para que siga al idioma actual.
    require('telescope.builtin')[nombre]({ prompt_title = titulo and T(titulo) })
  end
end

-- La usan Ctrl+F y /buscar.
function M.buscar()
  -- Solo en archivos.
  if not M.es_editor() then return end
  -- Lista con las líneas del archivo, que se filtra mientras escribes.
  require('telescope.builtin').current_buffer_fuzzy_find({
    -- Título de la ventana.
    prompt_title = T('Buscar en este archivo'),
    -- Busca el texto exacto. Por defecto, Telescope acepta letras salteadas.
    sorter = require('telescope.sorters').get_substr_matcher(),
  })
end
-- Ctrl+P: lista de archivos del proyecto.
M.abrir_archivo = telescope('find_files', 'Abrir archivo')
-- Alt+F: busca un texto en todos los archivos, con ripgrep.
M.buscar_proyecto = telescope('live_grep', 'Buscar en todo el proyecto')

-- La usa Ctrl+H.
function M.reemplazar()
  -- Solo en archivos.
  if not M.es_editor() then return end
  -- Una marca imposible de escribir, para distinguir "cancelar" de "vacío".
  -- Reemplazar por nada (borrar) es válido; cancelar es otra cosa.
  local CANCELADO = '\27'
  -- Pregunta qué buscar.
  local viejo = vim.fn.input({ prompt = T('Buscar: '), cancelreturn = CANCELADO })
  -- Cancelado o vacío: termina.
  if viejo == CANCELADO or viejo == '' then return end
  -- Pregunta por qué cambiarlo.
  local nuevo = vim.fn.input({ prompt = T('Reemplazar por: '), cancelreturn = CANCELADO })
  -- Cancelado: termina. Vacío sí vale.
  if nuevo == CANCELADO then return end
  -- \V: el texto se busca tal cual, sin símbolos especiales.
  -- Monta la orden "/busca/cambia/gc". g = todas las de cada línea; c = preguntar
  -- en cada una. escape protege los símbolos que para Vim significan otra cosa.
  local orden = ('/\\V%s/%s/gc'):format(vim.fn.escape(viejo, '/\\'), vim.fn.escape(nuevo, '/\\&~'))
  -- Ejecuta la orden recogiendo el fallo si lo hay.
  local ok, fallo = pcall(vim.api.nvim_cmd,
    -- substitute es "buscar y reemplazar", de la línea 1 a la última ('$').
    { cmd = 'substitute', range = { 1, vim.fn.line('$') }, args = { orden },
      -- keeppatterns: no deja rastro en el historial de búsquedas de Vim.
      mods = { keeppatterns = true } }, {})
  -- Si ha fallado...
  if not ok then
    -- ...E486 es "no encontrado", y se dice claro. Cualquier otro fallo se enseña igual.
    vim.notify(fallo:find('E486') and (T('No se ha encontrado: ') .. viejo) or fallo, vim.log.levels.WARN)
  end
end

---------------------------------------------------------------- Código

-- F12: va a donde se creó la función o variable.
M.definicion = telescope('lsp_definitions')
-- F2: cambia el nombre en todos los sitios donde se usa.
function M.renombrar() vim.lsp.buf.rename() end
-- Alt+H: muestra la explicación en una ventana.
function M.documentacion() vim.lsp.buf.hover({ border = 'rounded' }) end
-- Ctrl+. : arreglos que propone el servidor de lenguaje.
function M.acciones_rapidas() vim.lsp.buf.code_action() end

-- Primera vez: selecciona la palabra. Siguientes: suma la próxima igual.
-- El plugin copia lo escrito a los demás sitios al pulsar Esc (no en vivo).
-- La usa Ctrl+D.
function M.siguiente_ocurrencia()
  -- Solo en archivos.
  if not M.es_editor() then return end
  -- Primera pulsación: no hay nada seleccionado.
  if not seleccion() then
    -- Línea y columna del cursor.
    local lin, col = vim.fn.line('.'), vim.fn.col('.')
    -- Envía varias teclas seguidas:
    --   <C-\><C-n>         pasa al modo normal
    --   call cursor(...)   vuelve al sitio exacto, porque al salir se mueve una letra
    --   viw                selecciona la palabra
    --   <C-g>              modo selección: escribir la sustituye
    teclear(('<C-\\><C-n><Cmd>call cursor(%d,%d)<CR>viw<C-g>'):format(lin, col))
    -- Termina: la siguiente pulsación buscará otra igual.
    return
  end
  -- Pasa de "modo selección" a "modo visual".
  if vim.fn.mode():find('[sS\19]') then teclear('<C-g>') end -- el plugin necesita modo visual
  -- Espera a que se procese esa tecla.
  vim.schedule(function()
    -- El plugin de varios cursores.
    local mc = require('multicursor-nvim')
    -- Busca la siguiente palabra igual y pone otro cursor ahí.
    mc.matchAddCursor(1)
    -- Explica abajo cuántos sitios hay y cómo terminar.
    vim.api.nvim_echo({ { T('%d sitios: escribe el texto nuevo y pulsa Esc para aplicarlo', mc.numCursors()) } }, false, {})
  end)
end

-- ¿Estamos dentro del selector? Es el explorador (neo-tree) en una ventana
-- flotante: las flotantes tienen "relative" con algo escrito; las normales, vacío.
local function selector_abierto()
  return vim.bo.filetype == 'neo-tree' and vim.api.nvim_win_get_config(0).relative ~= ''
end

-- Ctrl+Tab: si el selector está abierto lo cierra; si no, lo abre en el centro.
-- "float" = ventana flotante centrada; "reveal" = marca el archivo que tienes abierto.
function M.selector()
  if selector_abierto() then vim.api.nvim_win_close(0, true) else vim.cmd('Neotree float reveal') end
end

-- Esc: termina con los cursores múltiples o abre la barra de comandos.
-- La usa Esc.
function M.escape()
  -- El plugin de varios cursores.
  local mc = require('multicursor-nvim')
  -- En la ventana del selector (Ctrl+Tab), Esc solo la cierra.
  if selector_abierto() then return vim.api.nvim_win_close(0, true) end
  -- Lo normal: solo hay un cursor, así que abre la barra.
  if not mc.hasCursors() then return M.barra() end
  -- Con varios: un Esc de verdad, que hace que el plugin copie el texto en todos.
  if vim.fn.mode() == 'i' then teclear('<Esc>') end
  -- Espera 50 milisegundos a que termine.
  vim.defer_fn(function()
    -- Quita los cursores de más.
    mc.clearCursors()
    -- Vuelve a dejarlo listo para escribir.
    if M.es_editor() then vim.cmd('startinsert') end
  -- Los 50 milisegundos de espera.
  end, 50)
end

---------------------------------------------------------------- Paneles

-- toggle: si está abierto lo cierra, y si está cerrado lo abre.
function M.explorador() vim.cmd('Neotree toggle left') end
-- Lo mismo con la terminal de abajo.
function M.terminal() require('toggleterm').toggle() end
-- Pasa a la pestaña de la derecha.
function M.pestana_siguiente() if M.es_editor() then vim.cmd('BufferLineCycleNext') end end
-- Pasa a la de la izquierda.
function M.pestana_anterior() if M.es_editor() then vim.cmd('BufferLineCyclePrev') end end
-- Abre la barra "/". Se carga aquí porque comandos.lua necesita este archivo.
function M.barra() require('code-t.comandos').abrir() end
-- Abre la ventana de F1.
function M.ayuda() require('code-t.ayuda').abrir() end

return M
