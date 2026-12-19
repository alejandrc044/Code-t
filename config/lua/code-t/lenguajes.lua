-- Lenguajes: servidores (errores, autocompletado) y colores.
--
-- PARA AÑADIR UN LENGUAJE (ejemplo con Rust):
--   1. En M.servidores:  rust_analyzer = 'rust-analyzer',
--   2. En M.colores:     'rust',
--   3. Vuelve a abrir code-t: se instala solo.
-- Nombres: https://mason-registry.dev (servidor) y :help lspconfig-all
local M = {}

-- nombre en lspconfig = nombre del paquete en mason
M.servidores = {
  pyright = 'pyright',
  ts_ls = 'typescript-language-server',
  html = 'html-lsp',
  cssls = 'css-lsp',
  jsonls = 'json-lsp',
  bashls = 'bash-language-server',
  lua_ls = 'lua-language-server',
}

M.colores = {
  'python', 'javascript', 'typescript', 'tsx', 'html', 'css', 'json', 'bash', 'lua',
  'markdown', 'markdown_inline', 'yaml', 'toml',
}

local function faltan()
  local instalados = require('mason-registry').get_installed_package_names()
  return vim.tbl_filter(function(p)
    return not vim.tbl_contains(instalados, p)
  end, vim.tbl_values(M.servidores))
end

-- Instala lo que falte. Con esperar = true no vuelve hasta terminar, y sale con
-- error si algo no se ha podido instalar (lo usa install.sh).
function M.instalar(esperar)
  local tarea = require('nvim-treesitter').install(M.colores)
  if esperar then tarea:wait(600000) end

  -- npm escribe avisos que Neovim toma por errores: se mira qué ha quedado instalado.
  if #faltan() > 0 then pcall(vim.cmd, 'MasonInstall ' .. table.concat(faltan(), ' ')) end

  if esperar then
    local colores = require('nvim-treesitter').get_installed('parsers')
    local sin_color = vim.tbl_filter(function(c) return not vim.tbl_contains(colores, c) end, M.colores)
    local pendientes = vim.list_extend(faltan(), sin_color)
    if #pendientes > 0 then
      io.stderr:write('\nNo se ha podido instalar: ' .. table.concat(pendientes, ', ') .. '\n')
      vim.cmd('cquit')
    end
  end
end

function M.activar()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
  })

  -- Usa el Python que tenías activo al abrir code-t, no el del editor.
  vim.lsp.config('pyright', { settings = { python = { pythonPath = vim.env.CODE_T_PYTHON } } })
  vim.lsp.config('lua_ls', { settings = { Lua = { diagnostics = { globals = { 'vim' } } } } })
  vim.lsp.enable(vim.tbl_keys(M.servidores))

  vim.diagnostic.config({
    underline = true,
    virtual_text = false,
    update_in_insert = true, -- siempre estamos en inserción
    severity_sort = true,
    float = { border = 'rounded', header = '', source = true, focusable = false },
    signs = { text = { '●', '●', '●', '●' } },
  })

  -- Mensaje del error al dejar quieto el cursor de texto...
  vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
    callback = function() vim.diagnostic.open_float({ scope = 'cursor', focus = false }) end,
  })
  -- ...o el ratón encima.
  local reloj = vim.uv.new_timer()
  vim.keymap.set({ 'n', 'i' }, '<MouseMove>', function()
    reloj:start(400, 0, vim.schedule_wrap(function()
      local r = vim.fn.getmousepos()
      if r.line == 0 or r.winid ~= vim.api.nvim_get_current_win() then return end
      vim.diagnostic.open_float({
        scope = 'cursor', pos = { r.line - 1, r.column - 1 }, relative = 'mouse', focus = false,
      })
    end))
    return '<MouseMove>'
  end, { expr = true })

  if #vim.api.nvim_list_uis() > 0 then vim.schedule(M.instalar) end
end

return M
