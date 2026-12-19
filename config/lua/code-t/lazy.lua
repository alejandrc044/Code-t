-- lazy.nvim: se descarga solo la primera vez e instala los plugins.
local ruta = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(ruta) then
  local salida = vim.fn.system({
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', ruta,
  })
  if vim.v.shell_error ~= 0 then
    error('No se pudo descargar lazy.nvim:\n' .. salida)
  end
end
vim.opt.rtp:prepend(ruta)

require('lazy').setup({
  spec = { { import = 'code-t.plugins' } },
  defaults = { lazy = false },
  install = { colorscheme = { 'vscode' } },
  change_detection = { enabled = false },
  rocks = { enabled = false },
})
