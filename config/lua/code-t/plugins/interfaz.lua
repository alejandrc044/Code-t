-- Lo que se ve: tema, pestañas, barra de estado, explorador y terminal.

-- Función que traduce un texto.
local T = require('code-t.idioma').T
-- Preferencia de iconos.
local iconos = require('code-t.ajustes').iconos -- /iconos: false = solo letras normales

-- Teclas de neo-tree que taparían los atajos de code-t.
-- "false" le quita esa tecla al explorador, y entonces funciona la nuestra.
-- <LeftRelease> (soltar el clic izquierdo) abre el archivo con un solo clic, como VSCode.
local teclas_arbol = { ['<esc>'] = false, ['<C-b>'] = false, ['<C-f>'] = false, ['<LeftRelease>'] = 'open' }

-- Cada elemento { 'autor/nombre', ... } es un plugin de github.com/autor/nombre.
-- "opts" son sus opciones; "config" es una función, para cuando hace falta más.
return {
  -- Iconos de archivos. cond: si los iconos están quitados, no se carga.
  { 'nvim-tree/nvim-web-devicons', cond = iconos },

  -- Temas (se eligen con /tema; ver temas.lua)
  -- VSCode oscuro y claro, y base del tema Konsole.
  { 'Mofiqul/vscode.nvim' },
  -- Dracula.
  { 'Mofiqul/dracula.nvim' },
  -- Catppuccin. Se le pone nombre porque su proyecto se llama solo "nvim".
  { 'catppuccin/nvim', name = 'catppuccin' },

  -- Pestañas de arriba
  {
    -- bufferline: dibuja las pestañas.
    'akinsho/bufferline.nvim',
    -- Función para poder usar aquí otras partes de code-t.
    opts = function()
      -- Qué hacer al cerrar una pestaña: nuestra acción, que pregunta antes.
      local cerrar = function(buf) require('code-t.acciones').cerrar_pestana(buf) end
      -- Con iconos no se cambia nada. Sin iconos, se usan letras normales:
      local sin_iconos = iconos and {} or {
        -- Sin icono de tipo de archivo.
        show_buffer_icons = false,
        -- La X de cada pestaña.
        buffer_close_icon = 'x',
        -- La X general.
        close_icon = 'x',
        -- Marca de "tiene cambios sin guardar".
        modified_icon = '*',
        -- Marca de "hay más pestañas a la izquierda".
        left_trunc_marker = '<',
        -- Marca de "hay más pestañas a la derecha".
        right_trunc_marker = '>',
      }
      -- Entrega las opciones al plugin:
      return {
        -- tbl_extend junta dos tablas. 'force': si algo se repite, gana la segunda.
        options = vim.tbl_extend('force', {
          -- Clic en la X.
          close_command = cerrar,
          -- Clic derecho en la pestaña.
          right_mouse_command = cerrar,
          -- Señala en la pestaña los archivos con errores.
          diagnostics = 'nvim_lsp',
          -- La barra de pestañas se ve siempre, aunque solo haya una.
          always_show_bufferline = true,
          -- Deja hueco encima del explorador y escribe ahí su título.
          offsets = { { filetype = 'neo-tree', text = function() return T('EXPLORADOR') end, text_align = 'left' } },
        -- Añade los cambios de "sin iconos", si los hay.
        }, sin_iconos),
      }
    end,
  },

  -- Barra de estado
  {
    -- lualine: dibuja la barra de abajo.
    'nvim-lualine/lualine.nvim',
    -- Opciones del plugin:
    opts = {
      -- Generales:
      options = {
        -- Colores de la barra.
        theme = 'auto', -- sigue al tema elegido
        -- Con iconos o sin ellos.
        icons_enabled = iconos,
        -- Una sola barra para toda la pantalla.
        globalstatus = true,
        -- Sin flechas entre los apartados.
        section_separators = '',
        -- Sin separadores dentro de cada apartado.
        component_separators = '',
      },
      -- Los apartados, de izquierda (a, b, c) a derecha (x, y, z):
      sections = {
        -- El nombre del programa.
        lualine_a = { function() return 'code-t' end },
        -- La rama de git y el número de errores y avisos.
        lualine_b = { 'branch', 'diagnostics' },
        -- El archivo. path = 1: con su carpeta.
        lualine_c = { { 'filename', path = 1 } },
        -- La pista de cómo salir y pedir ayuda, en el idioma elegido.
        lualine_x = { function() return T('Salir: Esc y /exit  |  Ayuda: F1') end },
        -- El lenguaje del archivo.
        lualine_y = { 'filetype' },
        -- Línea y columna.
        lualine_z = { 'location' },
      },
    },
  },

  -- Explorador de archivos
  {
    -- neo-tree: el árbol de carpetas.
    'nvim-neo-tree/neo-tree.nvim',
    -- Usa la versión 3, la estable.
    branch = 'v3.x',
    -- Otros plugins que necesita para funcionar.
    dependencies = { 'nvim-lua/plenary.nvim', 'MunifTanjim/nui.nvim' },
    -- Opciones del plugin:
    opts = {
      -- No cierra el editor aunque el explorador sea lo último que queda.
      close_if_last_window = false,
      -- Solo sin iconos: los cambia por letras. Con iconos (nil), deja los suyos.
      default_component_configs = not iconos and {
        -- Carpeta cerrada, abierta, vacía, y archivo.
        icon = { folder_closed = '+', folder_open = '-', folder_empty = '-', default = ' ' },
        -- Archivo con cambios.
        modified = { symbol = '*' },
        -- Flechas para desplegar.
        indent = { expander_collapsed = '+', expander_expanded = '-' },
        -- Estado de cada archivo en git:
        git_status = { symbols = {
          -- Añadido, modificado, borrado y renombrado.
          added = 'A', modified = 'M', deleted = 'D', renamed = 'R',
          -- Nuevo sin registrar, ignorado, sin preparar, preparado y en conflicto.
          untracked = '?', ignored = '', unstaged = '', staged = 'S', conflict = '!',
        } },
      -- nil = "no digo nada": el plugin usa lo suyo.
      } or nil,
      -- 30 columnas de ancho, y sin las teclas que molestan.
      window = { width = 30, mappings = teclas_arbol },
      -- Cómo trata los archivos:
      filesystem = {
        -- No intenta abrirse él al abrir una carpeta: de eso se ocupa inicio.lua.
        hijack_netrw_behavior = 'disabled',
        -- Señala en el árbol el archivo que estás editando.
        follow_current_file = { enabled = true },
        -- Vigila la carpeta y se actualiza si algo cambia desde fuera.
        use_libuv_file_watcher = true,
        -- Muestra también los archivos ocultos (los que empiezan por punto).
        filtered_items = { visible = true, hide_dotfiles = false },
        -- Quita las mismas teclas en esta vista, que tiene las suyas.
        window = { mappings = teclas_arbol },
      },
    },
  },

  -- Terminal integrada. Se abre con el PATH que tenías antes de entrar en code-t.
  {
    -- toggleterm: una terminal que se abre y se cierra.
    'akinsho/toggleterm.nvim',
    -- Opciones del plugin:
    opts = {
      -- 15 líneas de alto.
      size = 15,
      -- Abajo, a lo ancho.
      direction = 'horizontal',
      -- Variables que recibe la terminal:
      env = {
        -- Tu PATH original: así "python" es el tuyo y no el del editor.
        PATH = vim.env.CODE_T_PATH or vim.env.PATH,
        -- El idioma que tuvieras, o ninguno.
        LC_MESSAGES = vim.env.LC_MESSAGES or '', -- /idioma no cambia tus programas
        -- Vacío: sin configuración especial.
        NVIM_APPNAME = '', -- para que un `nvim` lanzado aquí use su propia config
      },
    },
  },

  -- Git en el margen y guías de sangría
  -- Líneas nuevas, cambiadas o borradas desde el último commit.
  { 'lewis6991/gitsigns.nvim', opts = {} },
  -- Líneas verticales que marcan cada nivel de sangría. El plugin se carga como "ibl".
  { 'lukas-reineke/indent-blankline.nvim', main = 'ibl', opts = { indent = { char = '│' } } },
}
