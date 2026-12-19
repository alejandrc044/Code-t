-- Comportamiento "no modal": en un archivo siempre se está escribiendo.
local A = require('code-t.acciones')
local grupo = vim.api.nvim_create_augroup('code-t-no-modal', {})

local function ajustar()
  vim.schedule(function()
    local modo = vim.fn.mode()
    if A.es_editor() then
      if modo == 'n' and not require('multicursor-nvim').hasCursors() then vim.cmd('startinsert') end
    elseif vim.bo.buftype == 'terminal' then
      if modo == 'n' then vim.cmd('startinsert') end
    elseif modo == 'i' and not vim.bo.modifiable then
      vim.cmd('stopinsert') -- explorador, ayuda...
    end
  end)
end

vim.api.nvim_create_autocmd({ 'VimEnter', 'BufEnter', 'WinEnter' }, { group = grupo, callback = ajustar })
vim.api.nvim_create_autocmd('ModeChanged', {
  group = grupo,
  pattern = '*:n',
  -- En la terminal no: ahí el modo normal sirve para subir y seleccionar con el ratón.
  callback = function() if A.es_editor() then ajustar() end end,
})
