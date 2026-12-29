-- lazy.nvim: se descarga solo la primera vez e instala los plugins.
-- Dónde se guarda: stdpath('data') es ~/.local/share/code-t.
local ruta = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
-- fs_stat pregunta si esa carpeta existe. Si no existe, hay que descargarla.
if not vim.uv.fs_stat(ruta) then
  -- Ejecuta un programa externo (git) y guarda lo que escriba.
  local salida = vim.fn.system({
    -- git clone copia un proyecto de internet.
    -- --filter=blob:none descarga solo lo necesario; --branch=stable, la versión estable.
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    -- De dónde se copia y en qué carpeta se deja.
    'https://github.com/folke/lazy.nvim.git', ruta,
  })
  -- shell_error es 0 si el programa terminó bien. Otro número es un fallo.
  if vim.v.shell_error ~= 0 then
    -- Se para y enseña lo que dijo git.
    error('No se pudo descargar lazy.nvim:\n' .. salida)
  end
end
-- Añade la carpeta a los sitios donde Neovim busca código ("rtp").
-- Va la primera para que la línea siguiente la encuentre.
vim.opt.rtp:prepend(ruta)

-- Pone en marcha lazy.nvim con estas opciones:
require('lazy').setup({
  -- Lee la lista de plugins de todos los archivos de lua/code-t/plugins/.
  spec = { { import = 'code-t.plugins' } },
  -- Carga los plugins al arrancar, sin esperar a que se usen.
  defaults = { lazy = false },
  -- Colores de la ventana que sale mientras se instalan plugins.
  install = { colorscheme = { 'vscode' } },
  -- No vigila los archivos de configuración para recargarlos solos.
  change_detection = { enabled = false },
  -- No usa LuaRocks, otro sistema de paquetes que aquí no hace falta.
  rocks = { enabled = false },
})
