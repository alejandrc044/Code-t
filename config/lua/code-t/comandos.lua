-- Barra de comandos "/". Para añadir uno, pon otra línea en M.lista.
local A = require('code-t.acciones')
local M = {}

M.lista = {
  exit = { 'Salir de code-t', A.salir },
  save = { 'Guardar el archivo', A.guardar },
  help = { 'Mostrar los atajos', A.ayuda },
}

function M.nombres()
  local nombres = vim.tbl_map(function(n) return '/' .. n end, vim.tbl_keys(M.lista))
  table.sort(nombres)
  return nombres
end

-- Ejecuta "/exit", "exit", " /EXIT "... Devuelve false si no existe.
function M.ejecutar(texto)
  local nombre = vim.trim(texto):gsub('^/+', ''):lower()
  if nombre == '' then return true end
  local comando = M.lista[nombre]
  if not comando then
    vim.notify(('No existe "/%s". Prueba: %s'):format(nombre, table.concat(M.nombres(), ' ')),
      vim.log.levels.WARN)
    return false
  end
  comando[2]()
  return true
end

-- Tab completa el nombre del comando.
function _G.CodeTCompletar(escrito)
  return vim.tbl_filter(function(n)
    return vim.startswith(n, '/' .. escrito:gsub('^/+', ''))
  end, M.nombres())
end

-- input() solo lee texto: nunca lanza una búsqueda de Vim.
function M.abrir()
  local texto = vim.fn.input({
    prompt = 'Comando (' .. table.concat(M.nombres(), ' ') .. '): ',
    completion = 'customlist,v:lua.CodeTCompletar',
    cancelreturn = '',
  })
  vim.cmd('redraw')
  M.ejecutar(texto)
end

return M
