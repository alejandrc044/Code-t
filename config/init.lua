-- code-t: punto de entrada. Cada parte vive en su archivo dentro de lua/code-t/.
--
-- GUÍA RÁPIDA PARA LEER ESTOS ARCHIVOS (están escritos en Lua)
--   -- texto            un comentario: el programa lo ignora
--   local x = 1         crea una variable que solo existe en este archivo o bloque
--   function ... end    una función: instrucciones con nombre que se pueden repetir
--   if ... then ... end "si se cumple esto, haz aquello"
--   for ... do ... end  repite algo con cada elemento de una lista
--   { ... }             una tabla: sirve de lista y también de ficha con nombres
--   a .. b              une dos textos
--   #lista              cuántos elementos tiene
--   a ~= b              "a es distinto de b"
--   nil                 "nada", "no existe"
--   require('x')        carga el archivo x.lua y devuelve lo que ofrece
--   local M = {} ... return M   todo lo que se mete en M lo pueden usar otros archivos
--   vim.algo            funciones del propio Neovim
--   pcall(f, ...)       ejecuta f y, si falla, sigue adelante en vez de pararse
--
-- El orden de las líneas de abajo importa: cada una necesita las anteriores.
--
-- 1. Opciones: números de línea, sangría, ratón...
require('code-t.opciones')   -- aspecto y comportamiento general
-- 2. Gestor de plugins: carga el explorador, las pestañas, el buscador...
require('code-t.lazy')       -- plugins (lista en lua/code-t/plugins/)
-- 3. Colores: aplica el tema que elegiste la última vez.
require('code-t.temas').aplicar()
-- 4. Idioma de los mensajes propios de Neovim.
require('code-t.idioma').aplicar()
-- 5. Hace que siempre estés escribiendo.
require('code-t.no_modal')   -- escribir directamente, sin los modos de Vim
-- 6. Conecta cada tecla con su acción.
require('code-t.atajos').activar()
-- 7. Arranca los servidores que dan errores y sugerencias.
require('code-t.lenguajes').activar()
-- 8. Abre el archivo o la carpeta que has pedido.
require('code-t.inicio')     -- qué se abre según: archivo, carpeta o nada
