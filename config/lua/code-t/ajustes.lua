-- Preferencias que se cambian desde la barra de comandos (/tema, /idioma...).
-- Se guardan fuera de la configuración para que reinstalar no las borre.
-- El archivo: ~/.local/state/code-t/ajustes.json
local ruta = vim.fn.stdpath('state') .. '/ajustes.json'

-- Valores por defecto
-- Tema de VSCode oscuro, en español y con iconos.
local M = { tema = 'vscode', idioma = 'es', iconos = true }

-- Intenta leer el archivo. pcall evita que todo falle si aún no existe.
-- ok dice si ha ido bien; guardado es el contenido.
local ok, guardado = pcall(function()
  -- readfile lee las líneas, concat las une y json.decode las convierte en tabla.
  return vim.json.decode(table.concat(vim.fn.readfile(ruta), '\n'))
end)
-- Solo sigue si se ha leído bien y de verdad es una tabla.
if ok and type(guardado) == 'table' then
  -- Recorre las preferencias conocidas: tema, idioma e iconos.
  for clave, valor in pairs(M) do
    -- Usa el valor guardado solo si es del mismo tipo que el de por defecto.
    -- Así un archivo estropeado no rompe el editor.
    if type(guardado[clave]) == type(valor) then M[clave] = guardado[clave] end
  end
end

-- Devuelve una tabla vacía con dos comportamientos especiales:
return setmetatable({}, {
  -- Al leer (ajustes.tema), busca el valor en M.
  __index = M,
  -- Al escribir (ajustes.tema = 'dracula'), se ejecuta esta función.
  __newindex = function(_, clave, valor)
    -- Cambia el valor en memoria.
    M[clave] = valor
    -- Crea la carpeta si falta. ':h' es "la carpeta que contiene este archivo".
    -- 'p' crea también las carpetas intermedias.
    vim.fn.mkdir(vim.fn.fnamemodify(ruta, ':h'), 'p')
    -- Convierte las preferencias a texto JSON y las guarda en el disco.
    vim.fn.writefile({ vim.json.encode(M) }, ruta)
  end,
})
