-- Lo que ayuda a escribir: autocompletado, buscador, lenguajes y edición.
-- Preferencia de iconos.
local iconos = require('code-t.ajustes').iconos

-- Lista de plugins, con el mismo formato que en interfaz.lua.
return {
  -- Resaltado de sintaxis (los lenguajes se eligen en lenguajes.lua)
  -- build: al actualizar el plugin, actualiza también los analizadores.
  { 'nvim-treesitter/nvim-treesitter', branch = 'main', build = ':TSUpdate' },

  -- Servidores de lenguaje: los mismos que usa VSCode
  -- Trae la receta para arrancar cada servidor.
  { 'neovim/nvim-lspconfig' },
  -- Descarga e instala los servidores.
  { 'mason-org/mason.nvim', opts = {} },

  -- Autocompletado tipo IntelliSense
  {
    -- blink.cmp: el menú de sugerencias.
    'saghen/blink.cmp',
    -- Cualquier versión 1.x: con ella se descarga ya compilado.
    version = '1.*',
    -- Colección de plantillas de código para muchos lenguajes.
    dependencies = { 'rafamadriz/friendly-snippets' },
    -- Opciones del plugin:
    opts = {
      -- Teclas del menú. En cada lista se prueba de izquierda a derecha hasta que una
      -- acción sirva. 'fallback' es "haz lo que la tecla haría normalmente".
      keymap = {
        -- No usa ninguna combinación ya hecha: solo las de aquí.
        preset = 'none',
        -- Ctrl+Espacio: abre el menú, o muestra u oculta la explicación.
        ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
        -- Enter:
        ['<CR>'] = {
          -- Si el menú está abierto, acepta la sugerencia.
          'accept',
          -- Si no, pone un punto de deshacer. Como no devuelve nada, sigue con lo siguiente.
          function() vim.api.nvim_feedkeys(vim.keycode('<C-g>u'), 'n', false) end, -- corte para Ctrl+Z
          -- Y hace el salto de línea normal.
          'fallback',
        },
        -- Tab: acepta la sugerencia, o salta al siguiente hueco de una plantilla, o sangra.
        ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
        -- Shift+Tab: hueco anterior de la plantilla, o quita sangría.
        ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
        -- Flecha arriba: sugerencia anterior, o mueve el cursor.
        ['<Up>'] = { 'select_prev', 'fallback' },
        -- Flecha abajo: sugerencia siguiente, o mueve el cursor.
        ['<Down>'] = { 'select_next', 'fallback' },
        -- Esc: cierra el menú. Si no hay menú, hace lo de siempre: abrir la barra.
        ['<Esc>'] = { 'hide', 'fallback' },
      },
      -- Aspecto del menú:
      completion = {
        -- Muestra la explicación al lado tras 200 milisegundos.
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        -- La ventana del menú:
        menu = {
          -- Borde redondo.
          border = 'rounded',
          -- Solo sin iconos: elige qué columnas se ven.
          draw = not iconos and {
            -- El nombre con su detalle, y el tipo (función, variable...) con palabras.
            columns = { { 'label', 'label_description', gap = 1 }, { 'kind' } },
          -- nil = "no digo nada": el plugin usa sus columnas, con iconos.
          } or nil,
        },
      },
      -- Muestra los datos que pide una función al escribir el paréntesis.
      signature = { enabled = true },
      -- De dónde salen las sugerencias:
      sources = {
        -- Dentro de un comentario no se sugiere nada, como en VSCode.
        -- Se decide cada vez, según dónde esté el cursor.
        default = function()
          -- Línea y columna del cursor. unpack separa los dos valores.
          local l, c = unpack(vim.api.nvim_win_get_cursor(0))
          -- Pregunta a treesitter qué hay justo antes del cursor. Cuenta desde 0.
          local ok, nodo = pcall(vim.treesitter.get_node, { pos = { l - 1, math.max(0, c - 1) } })
          -- Si es un comentario, ninguna sugerencia.
          if ok and nodo and nodo:type():find('comment') then return {} end
          -- Si no: servidor de lenguaje, rutas de archivos, plantillas y palabras del archivo.
          return { 'lsp', 'path', 'snippets', 'buffer' }
        end,
        -- Ajustes de cada fuente:
        providers = {
          snippets = { -- tras un punto ("os.") solo interesan los miembros
            -- Decide si se enseñan las plantillas.
            should_show_items = function(ctx)
              -- Sí, salvo que el menú se haya abierto por un símbolo como el punto.
              return ctx.trigger.initial_kind ~= 'trigger_character'
            end,
          },
        },
      },
      -- No actúa en la línea de abajo: la barra "/" tiene su propio Tab.
      cmdline = { enabled = false },
    },
  },

  -- Buscador de archivos y texto
  {
    -- telescope: ventana de búsqueda con vista previa.
    'nvim-telescope/telescope.nvim',
    -- Lo que necesita, y un añadido para usarlo como menú de elegir.
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-telescope/telescope-ui-select.nvim' },
    -- Aquí hace falta una función porque son varios pasos.
    config = function()
      -- La acción de cerrar el buscador.
      local cerrar = require('telescope.actions').close
      -- Opciones:
      require('telescope').setup({
        -- Para todas las búsquedas:
        defaults = {
          -- <C-v> = false deja pasar nuestro "pegar" también en el buscador
          -- Esc cierra el buscador a la primera.
          mappings = { i = { ['<Esc>'] = cerrar, ['<C-v>'] = false } },
          -- No busca en estas carpetas: son de git, de Node y de Python.
          file_ignore_patterns = { '^%.git/', 'node_modules/', '__pycache__/' },
        },
        -- Al abrir archivos, muestra también los ocultos.
        pickers = { find_files = { hidden = true } },
      })
      -- Activa el añadido: se usa en /tema, /idioma y Ctrl+.
      require('telescope').load_extension('ui-select') -- menús de acciones rápidas
    end,
  },

  -- Al escribir ( [ { o comillas, añade la pareja.
  { 'windwp/nvim-autopairs', opts = {} },

  -- Varios cursores (Ctrl+D)
  {
    -- multicursor: escribir en varios sitios.
    'jake-stewart/multicursor.nvim',
    -- Versión 1.0 del plugin.
    branch = '1.0',
    -- Aquí hace falta una función porque son varios pasos.
    config = function()
      -- Carga el plugin.
      local mc = require('multicursor-nvim')
      -- Lo pone en marcha.
      mc.setup()
      -- Con varios cursores, escribir sustituye lo seleccionado en todos.
      -- shortcut: el plugin pierde teclas si llegan de golpe (texto pegado justo
      -- tras Ctrl+D); revisar cuando su rama nueva sea estable.
      -- Crea la función que se conecta a cada letra.
      local function borrar_y_escribir(tecla)
        -- Devuelve la función ya preparada para esa tecla.
        return function()
          -- Hace algo con todos los cursores a la vez.
          mc.action(function(ctx)
            -- En cada uno, borra lo seleccionado ("_ = sin copiarlo).
            ctx:forEachCursor(function(cursor) cursor:feedkeys('"_d') end)
          end)
          -- Después entra en modo de escribir (i) y escribe la letra. El plugin la
          -- repetirá en los demás al pulsar Esc.
          vim.api.nvim_feedkeys(vim.keycode('i' .. tecla), 'nti', false)
        end
      end
      -- Teclas que solo existen mientras hay varios cursores.
      mc.addKeymapLayer(function(poner)
        -- Letras españolas, separadas una a una.
        local letras = vim.fn.split('áéíóúüñçÁÉÍÓÚÜÑÇ¿¡', '\\zs')
        -- Más los símbolos, números y letras básicos: del 33 al 126 de la tabla ASCII.
        for i = 33, 126 do table.insert(letras, string.char(i)) end
        -- Conecta cada letra:
        for _, letra in ipairs(letras) do
          -- Estos tres símbolos tienen un nombre especial en Neovim.
          local tecla = ({ ['<'] = '<lt>', ['|'] = '<Bar>', ['\\'] = '<Bslash>' })[letra] or letra
          -- 'x' = con texto seleccionado.
          poner('x', tecla, borrar_y_escribir(tecla))
        end
        -- El espacio se conecta aparte, porque tiene nombre propio.
        poner('x', '<Space>', borrar_y_escribir('<Space>'))
        -- Retroceso: borra en todos y no escribe nada.
        poner('x', '<BS>', borrar_y_escribir(''))
        -- Suprimir: lo mismo.
        poner('x', '<Del>', borrar_y_escribir(''))
      end)
    end,
  },
}
