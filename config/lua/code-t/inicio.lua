-- Qué se abre: un archivo, o una carpeta con el explorador a la izquierda.
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function()
    local argumento = vim.fn.argv(0)
    local es_carpeta = argumento ~= '' and vim.fn.isdirectory(argumento) == 1
    if argumento ~= '' and not es_carpeta then return end
    if es_carpeta then
      local buf = vim.api.nvim_get_current_buf()
      vim.cmd.cd(vim.fn.fnameescape(argumento))
      vim.cmd.enew()
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
    vim.cmd('Neotree show left')
  end,
})
