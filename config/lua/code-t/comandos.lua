-- Barra de comandos "/". Para añadir uno, pon otra fila en M.lista:
--   { es = nombre, en = nombre en inglés, descripción, acción, opciones? }
-- Los dos nombres valen siempre. Con "opciones" (lista de { valor, texto }), la
-- acción recibe el valor: "/tema dracula" lo usa y "/tema" a secas pregunta.
-- Las acciones del editor: guardar, salir, buscar...
local A = require('code-t.acciones')
-- Las preferencias, para /iconos.
local ajustes = require('code-t.ajustes')
-- Las traducciones, para /idioma.
local idioma = require('code-t.idioma')
-- Los colores, para /tema.
local temas = require('code-t.temas')
-- Función que traduce un texto.
local T = idioma.T
-- Lo que este archivo ofrece a los demás.
local M = {}

-- LA LISTA DE COMANDOS. Dentro de cada fila:
--   es y en           el nombre en español y en inglés
--   primer texto      la descripción que sale en F1
--   segundo elemento  lo que se ejecuta
--   tercer elemento   (opcional) las opciones entre las que elegir
M.lista = {
  -- /exit: salir. Pregunta si hay cambios sin guardar.
  { es = 'exit', en = 'exit', 'Salir de code-t', A.salir },
  -- /save: guardar.
  { es = 'save', en = 'save', 'Guardar el archivo', A.guardar },
  -- /help: la ventana de atajos.
  { es = 'help', en = 'help', 'Mostrar los atajos', A.ayuda },
  -- /cerrar: va dentro de una función para llamarla sin datos: cierra la actual.
  { es = 'cerrar', en = 'close', 'Cerrar la pestaña', function() A.cerrar_pestana() end },
  -- /buscar: busca texto en el archivo abierto.
  { es = 'buscar', en = 'find', 'Buscar en este archivo', A.buscar },
  -- /terminal: abre o cierra la terminal de abajo.
  { es = 'terminal', en = 'terminal', 'Terminal integrada', A.terminal },
  -- /tema: cambia los colores. Las opciones salen de la lista de temas.lua.
  { es = 'tema', en = 'theme', 'Cambiar los colores', temas.cambiar,
    -- El título de la lista y los temas disponibles.
    { titulo = 'Elige un tema', lista = temas.lista } },
  -- /idioma: cambia el idioma. Las opciones salen de idioma.lua.
  { es = 'idioma', en = 'language', 'Cambiar el idioma', idioma.cambiar,
    -- El título de la lista y los idiomas disponibles.
    { titulo = 'Elige un idioma', lista = idioma.lista } },
  -- /iconos: cada vez que se usa, los activa o los quita.
  { es = 'iconos', en = 'icons', 'Activar o quitar los iconos', function()
    -- "not" invierte el valor: de sí a no, y de no a sí. Queda guardado.
    ajustes.iconos = not ajustes.iconos
    -- Avisa de que hay que volver a abrir, porque los plugins leen esto al arrancar.
    vim.notify(T('Vuelve a abrir code-t para ver el cambio.'))
  end },
}

-- Nombre del comando en el idioma actual (en chino se usan los ingleses).
function M.nombre(comando)
  -- Pone la barra delante y elige el nombre según el idioma.
  return '/' .. (ajustes.idioma == 'es' and comando.es or comando.en)
end

-- Busca un comando por cualquiera de sus dos nombres.
local function buscar(nombre)
  -- Recorre la lista entera.
  for _, c in ipairs(M.lista) do
    -- Si coincide, devuelve la fila. Si no coincide ninguna, no devuelve nada.
    if nombre == c.es or nombre == c.en then return c end
  end
end

-- Ejecuta "/exit", "exit", "/tema dracula"... Devuelve false si no existe.
function M.ejecutar(texto)
  -- Prepara lo escrito, paso a paso:
  --   trim          quita los espacios de los extremos
  --   gsub          quita las barras del principio
  --   lower         lo pasa a minúsculas
  --   match         separa la primera palabra (nombre) del resto (valor)
  local nombre, valor = vim.trim(texto):gsub('^/+', ''):lower():match('^(%S*)%s*(.*)$')
  -- Si no se ha escrito nada, no hay nada que hacer.
  if nombre == '' then return true end
  -- Busca la fila de ese comando.
  local comando = buscar(nombre)
  -- Si no existe, lo dice y termina.
  if not comando then
    -- Dice qué nombre no existe y cómo ver los que hay.
    vim.notify(T('No existe "/%s". Escribe /help para ver los comandos.', nombre), vim.log.levels.WARN)
    -- "No se ha podido ejecutar".
    return false
  end
  -- Saca de la fila la acción y sus opciones.
  local accion, opciones = comando[2], comando[3]
  -- Comando sencillo, sin opciones: se ejecuta y listo.
  if not opciones then
    -- Hace lo que toque: guardar, salir...
    accion()
    -- "Se ha ejecutado".
    return true
  end
  -- Comando con opciones: mira si lo escrito detrás es una de ellas.
  for _, o in ipairs(opciones.lista) do
    -- o[1] es el valor de la opción; por ejemplo, 'dracula'.
    if o[1] == valor then
      -- Lo es: ejecuta la acción con ese valor.
      accion(valor)
      -- Ya está: no hace falta enseñar la lista.
      return true
    end
  end
  -- No se ha escrito una opción válida: enseña la lista para elegir.
  vim.ui.select(opciones.lista, {
    -- Título de la lista.
    prompt = T(opciones.titulo),
    -- Cómo se ve cada opción: su texto, traducido.
    format_item = function(o) return T(o[2]) end,
  -- Al elegir una, ejecuta la acción. Si se cancela, "o" es nil y no hace nada.
  }, function(o) if o then accion(o[1]) end end)
  -- El comando existe, aunque todavía se esté eligiendo.
  return true
end

-- Tab completa el nombre del comando y, después, sus opciones.
-- _G la hace visible para todo Neovim, que es quien la llama al pulsar Tab.
-- linea es lo escrito hasta ahora. El primer dato no se usa, y por eso es "_".
function _G.CodeTCompletar(_, linea)
  -- ¿Hay ya un nombre, un espacio y quizá parte de una opción?
  local nombre, valor = linea:match('^%s*/*(%S+)%s+(%S*)$')
  -- Aquí se juntan las propuestas.
  local candidatos = {}
  -- Caso 1: se está escribiendo la opción.
  if nombre then
    -- Busca el comando para saber qué opciones tiene.
    local comando = buscar(nombre:lower())
    -- Recorre sus opciones. Si no tiene, recorre una lista vacía.
    for _, o in ipairs(comando and comando[3] and comando[3].lista or {}) do
      -- Propone las que empiezan por lo que ya se ha escrito.
      if vim.startswith(o[1], valor) then table.insert(candidatos, '/' .. nombre .. ' ' .. o[1]) end
    end
  -- Caso 2: se está escribiendo el nombre del comando.
  else
    -- Deja exactamente una barra delante, se haya escrito o no.
    local escrito = '/' .. vim.trim(linea):gsub('^/+', '')
    -- Recorre todos los comandos.
    for _, c in ipairs(M.lista) do
      -- Propone los que empiezan igual.
      if vim.startswith(M.nombre(c), escrito) then table.insert(candidatos, M.nombre(c)) end
    end
  end
  -- Entrega las propuestas a Neovim, que las enseña.
  return candidatos
end

-- input() solo lee texto: nunca lanza una búsqueda de Vim.
-- Abre la barra de abajo y espera a que escribas.
function M.abrir()
  -- input() para todo hasta que se pulsa Enter o Esc, y devuelve el texto.
  local texto = vim.fn.input({
    -- Lo que se lee a la izquierda de la barra.
    prompt = T('Comando (/help: ver todos, Tab: completar): '),
    -- Qué función da las propuestas al pulsar Tab: la de arriba.
    completion = 'customlist,v:lua.CodeTCompletar',
    -- Con Esc devuelve un texto vacío, y entonces no se ejecuta nada.
    cancelreturn = '',
  })
  -- Limpia la barra de la pantalla.
  vim.cmd('redraw')
  -- Ejecuta lo escrito.
  M.ejecutar(texto)
end

return M
