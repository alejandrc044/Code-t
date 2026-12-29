-- Lenguajes: servidores (errores, autocompletado) y colores.
--
-- PARA AÑADIR UN LENGUAJE (ejemplo con Ruby):
--   1. En M.servidores:  ruby_lsp = 'ruby-lsp',
--   2. En M.colores:     'ruby',
--   3. Vuelve a abrir code-t: se instala solo.
-- Nombres: https://mason-registry.dev (servidor) y :help lspconfig-all
-- Lo que este archivo ofrece a los demás.
local M = {}

-- nombre en lspconfig = nombre del paquete en mason (false: lo instala conda)
M.servidores = {
  -- Python
  pyright = 'pyright',
  -- JavaScript y TypeScript
  ts_ls = 'typescript-language-server',
  -- HTML
  html = 'html-lsp',
  -- CSS
  cssls = 'css-lsp',
  -- JSON
  jsonls = 'json-lsp',
  -- Scripts de Bash
  bashls = 'bash-language-server',
  -- Lua, el lenguaje de esta configuración
  lua_ls = 'lua-language-server',
  -- Rust
  rust_analyzer = 'rust-analyzer', -- necesita tener Rust instalado (cargo)
  -- Go
  gopls = 'gopls',
  clangd = false,                  -- C y C++; lo instala conda (mason no lo tiene para ARM)
  intelephense = 'intelephense',   -- PHP
  jdtls = false,                   -- Java; el enlace de mason está roto
}

-- Lenguajes con colores. Cada nombre es un "analizador" de treesitter.
M.colores = {
  -- Los de la web, Python, Bash y Lua.
  'python', 'javascript', 'typescript', 'tsx', 'html', 'css', 'json', 'bash', 'lua',
  -- Documentos y archivos de configuración.
  'markdown', 'markdown_inline', 'yaml', 'toml',
  -- Los demás lenguajes de programación.
  'rust', 'go', 'c', 'cpp', 'php', 'java',
}

-- Devuelve los servidores de la lista que aún no están instalados.
local function faltan()
  -- Pregunta a mason qué tiene ya.
  local instalados = require('mason-registry').get_installed_package_names()
  -- tbl_filter se queda solo con los elementos para los que se devuelve "sí".
  return vim.tbl_filter(function(p)
    -- Se queda con los que tienen nombre (no son false) y no están instalados.
    return p and not vim.tbl_contains(instalados, p)
  -- tbl_values: los nombres de la derecha de la lista M.servidores.
  end, vim.tbl_values(M.servidores))
end

-- Instala lo que falte. Con esperar = true no vuelve hasta terminar, y sale con
-- error si algo no se ha podido instalar (lo usa install.sh).
function M.instalar(esperar)
  -- Pide los analizadores de colores. Los que ya están se saltan.
  local tarea = require('nvim-treesitter').install(M.colores)
  -- Si hay que esperar, lo hace hasta 10 minutos (600000 milisegundos).
  if esperar then tarea:wait(600000) end

  -- npm escribe avisos que Neovim toma por errores: se mira qué ha quedado instalado.
  -- Si falta algún servidor, pide a mason que lo instale. pcall ignora los avisos.
  if #faltan() > 0 then pcall(vim.cmd, 'MasonInstall ' .. table.concat(faltan(), ' ')) end

  -- Solo al instalar: comprueba que de verdad esté todo.
  if esperar then
    -- Lista de analizadores de colores instalados.
    local colores = require('nvim-treesitter').get_installed('parsers')
    -- Los que se pidieron y no están.
    local sin_color = vim.tbl_filter(function(c) return not vim.tbl_contains(colores, c) end, M.colores)
    -- Junta los servidores y los colores que faltan.
    local pendientes = vim.list_extend(faltan(), sin_color)
    -- Si falta algo...
    if #pendientes > 0 then
      -- ...lo escribe en la salida de errores...
      io.stderr:write('\nNo se ha podido instalar: ' .. table.concat(pendientes, ', ') .. '\n')
      -- ...y cierra Neovim con código de error, para que install.sh se entere.
      vim.cmd('cquit')
    end
  end
end

-- Pone al día los servidores de lenguaje y los colores (lo usa update.sh).
-- Sale con error si algo no se ha podido actualizar.
function M.actualizar()
  -- Descarga la lista nueva de versiones de mason. Sin pantalla, espera a que acabe.
  vim.cmd('MasonUpdate')
  -- Devuelve los servidores instalados que tienen una versión más nueva.
  local function viejos()
    -- Lista de los nombres que se van llenando.
    local nombres = {}
    -- Recorre cada servidor instalado...
    for _, p in ipairs(require('mason-registry').get_installed_packages()) do
      -- ...y apunta los que no tienen la última versión.
      if p:get_installed_version() ~= p:get_latest_version() then table.insert(nombres, p.name) end
    end
    return nombres
  end
  -- Instalar otra vez un servidor pone su última versión. pcall ignora los avisos de npm.
  if #viejos() > 0 then pcall(vim.cmd, 'MasonInstall ' .. table.concat(viejos(), ' ')) end
  -- Si alguno sigue con la versión vieja, lo dice y sale con error.
  if #viejos() > 0 then
    io.stderr:write('\nNo se ha podido actualizar: ' .. table.concat(viejos(), ', ') .. '\n')
    vim.cmd('cquit')
  end
  -- Actualiza los colores de todos los lenguajes y espera hasta 10 minutos.
  require('nvim-treesitter').update():wait(600000)
  -- Instala lo que falte (por ejemplo, un lenguaje nuevo) y comprueba que esté todo.
  M.instalar(true)
end

-- Pone en marcha los colores, los servidores y los avisos de errores.
function M.activar()
  -- Cada vez que se abre un archivo y se sabe su tipo...
  vim.api.nvim_create_autocmd('FileType', {
    -- ...activa sus colores. Si ese tipo no tiene analizador, no pasa nada.
    callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
  })

  -- Usa el Python que tenías activo al abrir code-t, no el del editor.
  -- CODE_T_PYTHON lo prepara el script bin/code-t.
  vim.lsp.config('pyright', { settings = { python = { pythonPath = vim.env.CODE_T_PYTHON } } })
  -- Le dice al servidor de Lua que "vim" existe, para que no lo marque como error.
  vim.lsp.config('lua_ls', { settings = { Lua = { diagnostics = { globals = { 'vim' } } } } })
  -- El jdtls de conda busca sus archivos en CONDA_PREFIX.
  -- progpath es la ruta de Neovim. ':h:h' sube dos carpetas: la del entorno conda.
  vim.lsp.config('jdtls', { cmd_env = { CONDA_PREFIX = vim.fn.fnamemodify(vim.v.progpath, ':h:h') } })
  -- Activa todos los servidores. Cada uno arranca al abrir un archivo de su lenguaje.
  vim.lsp.enable(vim.tbl_keys(M.servidores))

  -- Cómo se ven los errores:
  vim.diagnostic.config({
    -- Subrayados en el código.
    underline = true,
    -- Sin escribir el mensaje al lado del código.
    virtual_text = false,
    -- Se actualizan mientras escribes.
    update_in_insert = true, -- siempre estamos en inserción
    -- Si hay varios en un sitio, primero el más grave.
    severity_sort = true,
    -- Ventana del mensaje: borde redondo, sin título, con el nombre del servidor que
    -- avisa, y sin poder entrar en ella.
    float = { border = 'rounded', header = '', source = true, focusable = false },
    -- El símbolo del margen. Son cuatro: error, aviso, información y consejo.
    signs = { text = { '●', '●', '●', '●' } },
  })

  -- Mensaje del error al dejar quieto el cursor de texto...
  -- CursorHold se dispara al dejar quieto el cursor; CursorHoldI, al escribir.
  vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
    -- Muestra el mensaje del punto exacto del cursor, sin mover el cursor a la ventana.
    callback = function() vim.diagnostic.open_float({ scope = 'cursor', focus = false }) end,
  })
  -- ...o el ratón encima.
  -- Un temporizador, para esperar a que el ratón se pare.
  local reloj = vim.uv.new_timer()
  -- Esta función se ejecuta con cada movimiento del ratón.
  vim.keymap.set({ 'n', 'i' }, '<MouseMove>', function()
    -- Pone el reloj en 400 ms. Si el ratón se mueve otra vez, la cuenta vuelve a
    -- empezar. schedule_wrap permite usar funciones de Neovim desde el reloj.
    reloj:start(400, 0, vim.schedule_wrap(function()
      -- Dónde está el ratón: ventana, línea y columna.
      local r = vim.fn.getmousepos()
      -- Si no está sobre texto o está en otro panel, no hace nada.
      if r.line == 0 or r.winid ~= vim.api.nvim_get_current_win() then return end
      -- Muestra el error que haya en ese punto.
      vim.diagnostic.open_float({
        -- Neovim cuenta aquí desde 0 y el ratón desde 1: por eso se resta 1.
        -- La ventana sale junto al ratón.
        scope = 'cursor', pos = { r.line - 1, r.column - 1 }, relative = 'mouse', focus = false,
      })
    end))
    -- Devuelve el mismo movimiento, para que los demás plugins también lo reciban.
    return '<MouseMove>'
  -- expr: lo que devuelve la función se trata como una tecla.
  end, { expr = true })

  -- Si hay pantalla (no es una prueba ni la instalación), instala lo que falte.
  -- Por eso un lenguaje nuevo se instala solo al abrir code-t.
  if #vim.api.nvim_list_uis() > 0 then vim.schedule(M.instalar) end
end

return M
