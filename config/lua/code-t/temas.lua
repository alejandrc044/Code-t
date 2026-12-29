-- Temas de color. Para añadir uno: su plugin en plugins/interfaz.lua y una fila aquí.
-- Las preferencias guardadas: de aquí sale el tema elegido.
local ajustes = require('code-t.ajustes')
-- Función que traduce un texto al idioma actual.
local T = require('code-t.idioma').T
-- Lo que este archivo ofrece a los demás.
local M = {}

-- Temas disponibles: { nombre que se escribe, texto que se ve en la lista }.
M.lista = {
  -- El de siempre: Dark+ Modern.
  { 'vscode', 'VSCode oscuro' },
  -- El mismo, con fondo claro.
  { 'claro', 'VSCode claro' },
  -- El que copia los colores de tu Konsole.
  { 'konsole', 'Konsole (los colores de tu terminal)' },
  -- Morado y rosa sobre fondo oscuro.
  { 'dracula', 'Dracula' },
  -- Tonos pastel sobre fondo oscuro.
  { 'catppuccin', 'Catppuccin' },
}

-- Lee un archivo .ini de KDE: devuelve { seccion = { clave = valor } } o nil.
local function leer_ini(ruta)
  -- Si el archivo no existe o no se puede leer, devuelve "nada".
  if vim.fn.filereadable(ruta) == 0 then return nil end
  -- datos: lo que se va leyendo. seccion: el último [título] encontrado.
  local datos, seccion = {}, ''
  -- Lee el archivo línea a línea.
  for _, linea in ipairs(vim.fn.readfile(ruta)) do
    -- ¿Es un título, como [Background]? Se queda con lo de dentro de los corchetes.
    local s = linea:match('^%[(.-)%]%s*$')
    -- ¿Es un dato, como Color=35,38,39? Separa lo de antes y lo de después del "=".
    local clave, valor = linea:match('^([^=#]+)=(.*)$')
    -- Si es un título, lo recuerda. Si es un dato, lo guarda en su sección.
    if s then seccion = s elseif clave then
      -- Crea la sección la primera vez que aparece.
      datos[seccion] = datos[seccion] or {}
      -- Guarda el dato. trim quita los espacios sobrantes.
      datos[seccion][vim.trim(clave)] = vim.trim(valor)
    end
  end
  -- Entrega todo lo leído.
  return datos
end

-- Colores del perfil por defecto de Konsole: { Background = '#232627', ... } o nil.
function M.colores_konsole()
  -- Carpeta de configuración del usuario: normalmente ~/.config.
  local config = vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. '/.config')
  -- Carpeta de datos del usuario: normalmente ~/.local/share.
  local datos = vim.env.XDG_DATA_HOME or (vim.env.HOME .. '/.local/share')
  -- Busca un archivo de Konsole, primero en los del usuario y luego en los del sistema.
  local function buscar(nombre)
    -- "or": si el primero no existe, prueba con el segundo.
    return leer_ini(datos .. '/konsole/' .. nombre) or leer_ini('/usr/share/konsole/' .. nombre)
  end
  -- konsolerc es la configuración general de Konsole. Si no está, tabla vacía.
  local general = leer_ini(config .. '/konsolerc') or {}
  -- Nombre del perfil que Konsole usa por defecto.
  local perfil = (general['Desktop Entry'] or {}).DefaultProfile
  -- Abre ese perfil y se queda con su sección [Appearance] (aspecto).
  local apariencia = perfil and (buscar(perfil) or {}).Appearance or {}
  -- Abre el esquema de colores del perfil. Si no indica ninguno, usa Breeze.
  local esquema = buscar((apariencia.ColorScheme or 'Breeze') .. '.colorscheme')
  -- Sin esquema no hay colores que usar.
  if not esquema then return nil end

  -- Aquí se guardan los colores ya convertidos.
  local colores = {}
  -- Cada sección del esquema es un color: Background, Color1, Color2...
  for seccion, valores in pairs(esquema) do
    -- Formato con números: "35,38,39" (rojo, verde y azul, de 0 a 255).
    local r, g, b = (valores.Color or ''):match('^(%d+),(%d+),(%d+)')
    -- Si tiene ese formato...
    if r then
      -- ...lo convierte a #rrggbb, el que entiende Neovim. %02x = número hexadecimal.
      colores[seccion] = ('#%02x%02x%02x'):format(r, g, b)
    -- Si ya viene como #rrggbb...
    elseif (valores.Color or ''):match('^#%x%x%x%x%x%x$') then
      -- ...se usa tal cual.
      colores[seccion] = valores.Color
    end
  end
  -- Sin estos no se puede construir el tema
  -- Comprueba uno a uno los colores imprescindibles.
  for _, n in ipairs({ 'Background', 'Foreground', 'Color0Intense', 'Color1', 'Color2', 'Color3',
    -- (sigue la lista)
    'Color3Intense', 'Color4', 'Color5', 'Color6' }) do
    -- Si falta alguno, se considera que no se han encontrado.
    if not colores[n] then return nil end
  end
  -- Entrega los colores ya listos.
  return colores
end

-- Dice si un color es claro, para saber si el fondo del terminal es claro u oscuro.
local function es_claro(color)
  -- Separa los tres componentes del color #rrggbb.
  local r, g, b = color:match('#(%x%x)(%x%x)(%x%x)')
  -- Calcula el brillo. El ojo nota más el verde que el rojo, y el rojo más que el
  -- azul: por eso cada uno pesa distinto. Más de 128 (la mitad de 255) es claro.
  return tonumber(r, 16) * 0.3 + tonumber(g, 16) * 0.59 + tonumber(b, 16) * 0.11 > 128
end

-- Aplica el tema de VSCode con unas opciones y fondo 'dark' (oscuro) o 'light' (claro).
local function vscode(opciones, fondo)
  -- Pasa las opciones al plugin.
  require('vscode').setup(opciones)
  -- Indica si el fondo es claro u oscuro.
  vim.o.background = fondo
  -- Pinta el editor. Las pestañas y la barra de estado se actualizan solas.
  vim.cmd.colorscheme('vscode')
end

-- Konsole: los colores de tu esquema y el fondo (y transparencia) de la ventana.
local function konsole()
  -- k guarda los colores de Konsole.
  local k = M.colores_konsole()
  -- Si no se han encontrado, avisa y usa los de VSCode con fondo transparente.
  if not k then
    -- Muestra el aviso en el idioma actual.
    vim.notify(T('No encuentro los colores de Konsole: uso los de VSCode con fondo transparente.'),
      -- WARN: es un aviso, no un error grave.
      vim.log.levels.WARN)
    -- Aplica VSCode oscuro sin pintar el fondo, y termina.
    return vscode({ transparent = true }, 'dark')
  end
  -- Terminal con fondo claro: se cambian los colores "l_" (light) del tema.
  if es_claro(k.Background) then
    -- transparent: no pinta el fondo, y se ve el del terminal.
    -- color_overrides: cambia colores del tema por otros.
    vscode({ transparent = true, color_overrides = {
      -- Fondo, letra normal y negro.
      l_white_30 = k.Background, l_gray_10 = k.Foreground, l_black_10 = k.Foreground,
      l_green_20 = k.Color0Intense,                        -- comentarios
      l_red_20 = k.Color2, l_green_50 = k.Color3,          -- textos y números
      l_blue_30 = k.Color4, l_purple_10 = k.Color5,        -- palabras clave
      l_yellow_20 = k.Color3, l_blue_70 = k.Color6,        -- funciones y tipos
      l_blue_20 = k.Foreground, l_red_50 = k.Color1,       -- variables y errores
    -- 'light': tema claro.
    } }, 'light')
  -- Terminal con fondo oscuro: lo mismo con los colores "d_" (dark).
  else
    -- Igual que arriba: fondo transparente y colores cambiados.
    vscode({ transparent = true, color_overrides = {
      -- Fondo, letra normal y blanco.
      d_black_10 = k.Background, d_gray_170 = k.Foreground, d_white_10 = k.Foreground,
      d_green_30 = k.Color0Intense,                        -- comentarios
      d_orange_10 = k.Color2, d_green_70 = k.Color3,       -- textos y números
      d_blue_60 = k.Color4, d_pink_10 = k.Color5,          -- palabras clave
      d_yellow_30 = k.Color3Intense, d_green_50 = k.Color6, -- funciones y tipos
      d_blue_110 = k.Foreground, d_blue_100 = k.Foreground, -- variables
      d_red_40 = k.Color1, d_red_50 = k.Color1,            -- errores
    -- 'dark': tema oscuro.
    } }, 'dark')
  end
end

-- Aplica el tema guardado en las preferencias. Se usa al arrancar.
function M.aplicar()
  -- Nombre del tema elegido.
  local tema = ajustes.tema
  -- El de Konsole se construye con la función de arriba.
  if tema == 'konsole' then
    -- Aplica el tema construido.
    konsole()
  -- Estos dos son plugins completos: basta con pedirlos por su nombre.
  elseif tema == 'dracula' or tema == 'catppuccin' then
    -- Los dos se usan en su versión oscura.
    vim.o.background = 'dark'
    -- Carga el plugin del tema por su nombre.
    vim.cmd.colorscheme(tema)
  -- Para todo lo demás, VSCode: claro si se ha pedido, y si no oscuro.
  else
    -- {} = sin cambiar ninguna opción.
    vscode({}, tema == 'claro' and 'light' or 'dark')
  end
end

-- Cambia de tema. Es lo que hace el comando /tema.
function M.cambiar(tema)
  -- Al asignarlo, ajustes.lua lo guarda en el disco.
  ajustes.tema = tema
  -- Y se aplica en el momento.
  M.aplicar()
end

-- Entrega M a quien cargue este archivo con require.
return M
