-- Comportamiento "no modal": en un archivo siempre se está escribiendo.
-- Se usa solo su función es_editor: "¿esto es un archivo que se edita?".
local A = require('code-t.acciones')
-- Un grupo para los avisos automáticos de este archivo. Si se carga otra vez, no
-- se duplican.
local grupo = vim.api.nvim_create_augroup('code-t-no-modal', {})

-- Pone el modo que toca según dónde esté el cursor.
local function ajustar()
  -- schedule: lo hace cuando Neovim termine lo que está haciendo ahora.
  vim.schedule(function()
    -- Modo actual: 'n' = normal (de órdenes), 'i' = inserción (de escribir).
    local modo = vim.fn.mode()
    -- Caso 1: es un archivo.
    if A.es_editor() then
      -- Si está en modo de órdenes, vuelve a escribir. Excepto con varios cursores
      -- (Ctrl+D), porque ese plugin necesita el modo normal.
      if modo == 'n' and not require('multicursor-nvim').hasCursors() then vim.cmd('startinsert') end
    -- Caso 2: es la terminal integrada.
    elseif vim.bo.buftype == 'terminal' then
      -- Al entrar en ella, deja listo para teclear.
      if modo == 'n' then vim.cmd('startinsert') end
    -- Caso 3: es algo que no se edita (explorador, ayuda...) y quedó en modo de escribir.
    elseif modo == 'i' and not vim.bo.modifiable then
      -- Sale de ese modo para que las teclas sirvan para moverse y abrir.
      vim.cmd('stopinsert') -- explorador, ayuda...
    end
  end)
end

-- Lo revisa al arrancar (VimEnter) y al entrar en un archivo (BufEnter) o en un
-- panel (WinEnter).
vim.api.nvim_create_autocmd({ 'VimEnter', 'BufEnter', 'WinEnter' }, { group = grupo, callback = ajustar })
-- Y también cada vez que cambia el modo.
vim.api.nvim_create_autocmd('ModeChanged', {
  -- Pertenece al grupo de arriba.
  group = grupo,
  -- Solo cuando se pasa de cualquier modo (*) al normal (n).
  pattern = '*:n',
  -- En la terminal no: ahí el modo normal sirve para subir y seleccionar con el ratón.
  -- Si es un archivo, vuelve a ponerlo en modo de escribir.
  callback = function() if A.es_editor() then ajustar() end end,
})
