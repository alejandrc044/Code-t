-- Escribe los textos que no tengan traducción. Sin salida = todo bien.
-- Las tablas de traducciones.
local idioma = require('code-t.idioma')
-- Textos que usa el programa. Se guardan como claves para que no se repitan.
local usados = {}
-- Apunta un texto como usado.
local function usa(t) usados[t] = true end

-- T('...') en el código
-- Recorre todos los archivos .lua de la configuración instalada.
for _, archivo in ipairs(vim.fn.globpath(vim.fn.stdpath('config'), '**/*.lua', false, true)) do
  -- Lee el archivo entero como un solo texto.
  local codigo = table.concat(vim.fn.readfile(archivo), '\n')
  -- Se salta el propio archivo de traducciones.
  if not archivo:find('idioma.lua', 1, true) then
    -- Busca cada llamada a la función T y se queda con el texto entre comillas.
    -- gsub convierte los "\n" escritos en saltos de línea de verdad.
    for t in codigo:gmatch("%f[%w]T%('(.-)'[,)]") do usa((t:gsub('\\n', '\n'))) end
  end
end
-- Textos que vienen de listas
-- Atajos: el título de cada grupo...
for _, grupo in ipairs(require('code-t.atajos').lista) do
  -- Lo apunta.
  usa(grupo[1])
  -- ...y la descripción de cada atajo.
  for _, fila in ipairs(grupo[2]) do usa(fila[4]) end
end
-- Comandos "/": la descripción...
for _, c in ipairs(require('code-t.comandos').lista) do
  -- Lo apunta.
  usa(c[1])
  -- ...y el título de su lista de opciones, si la tiene.
  if c[3] then usa(c[3].titulo) end
end

-- Para cada idioma...
for codigo, textos in pairs(idioma.textos) do
  -- ...y cada texto usado...
  for t in pairs(usados) do
    -- ...si no hay traducción, lo escribe.
    if not textos[t] then io.write(('[%s] falta: %s\n'):format(codigo, t)) end
  end
end
