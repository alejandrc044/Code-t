-- Qué se abre: un archivo, o una carpeta con el explorador a la izquierda.
-- VimEnter ocurre una vez, cuando Neovim ha terminado de arrancar.
vim.api.nvim_create_autocmd('VimEnter', {
  -- Se ejecuta una sola vez y se olvida.
  once = true,
  -- Lo que se hace en ese momento:
  callback = function()
    -- Lo primero que se escribió detrás de "code-t". Vacío si no se escribió nada.
    local argumento = vim.fn.argv(0)
    -- ¿Se escribió algo, y es una carpeta que existe?
    local es_carpeta = argumento ~= '' and vim.fn.isdirectory(argumento) == 1
    -- Es un archivo: Neovim ya lo ha abierto. No hay que hacer nada más.
    if argumento ~= '' and not es_carpeta then return end
    -- Es una carpeta:
    if es_carpeta then
      -- Recuerda el "archivo" que Neovim ha creado para ella, que no sirve.
      local buf = vim.api.nvim_get_current_buf()
      -- Entra en la carpeta. fnameescape protege espacios y símbolos del nombre.
      vim.cmd.cd(vim.fn.fnameescape(argumento))
      -- Crea un archivo nuevo vacío.
      vim.cmd.enew()
      -- Borra el que no servía.
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
    -- Muestra el explorador a la izquierda y deja el cursor donde estaba.
    vim.cmd('Neotree show left')
  end,
})

-- Vuelve a la última posición en la que estabas en cada archivo.
-- BufReadPost ocurre justo después de leer un archivo del disco.
vim.api.nvim_create_autocmd('BufReadPost', {
  -- ev trae los datos del aviso; ev.buf es el archivo que se ha leído.
  callback = function(ev)
    -- En los mensajes de git se empieza siempre por el principio.
    if vim.bo[ev.buf].filetype == 'gitcommit' then return end
    -- Falla sin más si el archivo ahora es más corto.
    -- La marca '"' es la última posición, que Neovim guarda por su cuenta.
    -- Se lleva el cursor ahí.
    pcall(vim.api.nvim_win_set_cursor, 0, vim.api.nvim_buf_get_mark(ev.buf, '"'))
  end,
})
