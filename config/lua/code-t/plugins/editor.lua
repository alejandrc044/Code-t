-- Lo que ayuda a escribir: autocompletado, buscador, lenguajes y edición.
return {
  -- Resaltado de sintaxis (los lenguajes se eligen en lenguajes.lua)
  { 'nvim-treesitter/nvim-treesitter', branch = 'main', build = ':TSUpdate' },

  -- Servidores de lenguaje: los mismos que usa VSCode
  { 'neovim/nvim-lspconfig' },
  { 'mason-org/mason.nvim', opts = {} },

  -- Autocompletado tipo IntelliSense
  {
    'saghen/blink.cmp',
    version = '1.*',
    dependencies = { 'rafamadriz/friendly-snippets' },
    opts = {
      keymap = {
        preset = 'none',
        ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
        ['<CR>'] = {
          'accept',
          function() vim.api.nvim_feedkeys(vim.keycode('<C-g>u'), 'n', false) end, -- corte para Ctrl+Z
          'fallback',
        },
        ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
        ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
        ['<Up>'] = { 'select_prev', 'fallback' },
        ['<Down>'] = { 'select_next', 'fallback' },
        ['<Esc>'] = { 'hide', 'fallback' },
      },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        menu = { border = 'rounded' },
      },
      signature = { enabled = true },
      sources = {
        -- Dentro de un comentario no se sugiere nada, como en VSCode.
        default = function()
          local l, c = unpack(vim.api.nvim_win_get_cursor(0))
          local ok, nodo = pcall(vim.treesitter.get_node, { pos = { l - 1, math.max(0, c - 1) } })
          if ok and nodo and nodo:type():find('comment') then return {} end
          return { 'lsp', 'path', 'snippets', 'buffer' }
        end,
        providers = {
          snippets = { -- tras un punto ("os.") solo interesan los miembros
            should_show_items = function(ctx)
              return ctx.trigger.initial_kind ~= 'trigger_character'
            end,
          },
        },
      },
      cmdline = { enabled = false },
    },
  },

  -- Buscador de archivos y texto
  {
    'nvim-telescope/telescope.nvim',
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-telescope/telescope-ui-select.nvim' },
    config = function()
      local cerrar = require('telescope.actions').close
      require('telescope').setup({
        defaults = {
          -- <C-v> = false deja pasar nuestro "pegar" también en el buscador
          mappings = { i = { ['<Esc>'] = cerrar, ['<C-v>'] = false } },
          file_ignore_patterns = { '^%.git/', 'node_modules/', '__pycache__/' },
        },
        pickers = { find_files = { hidden = true } },
      })
      require('telescope').load_extension('ui-select') -- menús de acciones rápidas
    end,
  },

  { 'windwp/nvim-autopairs', opts = {} },

  -- Varios cursores (Ctrl+D)
  {
    'jake-stewart/multicursor.nvim',
    branch = '1.0',
    config = function()
      local mc = require('multicursor-nvim')
      mc.setup()
      -- Con varios cursores, escribir sustituye lo seleccionado en todos.
      -- shortcut: el plugin pierde teclas si llegan de golpe (texto pegado justo
      -- tras Ctrl+D); revisar cuando su rama nueva sea estable.
      local function borrar_y_escribir(tecla)
        return function()
          mc.action(function(ctx)
            ctx:forEachCursor(function(cursor) cursor:feedkeys('"_d') end)
          end)
          vim.api.nvim_feedkeys(vim.keycode('i' .. tecla), 'nti', false)
        end
      end
      mc.addKeymapLayer(function(poner)
        local letras = vim.fn.split('áéíóúüñçÁÉÍÓÚÜÑÇ¿¡', '\\zs')
        for i = 33, 126 do table.insert(letras, string.char(i)) end
        for _, letra in ipairs(letras) do
          local tecla = ({ ['<'] = '<lt>', ['|'] = '<Bar>', ['\\'] = '<Bslash>' })[letra] or letra
          poner('x', tecla, borrar_y_escribir(tecla))
        end
        poner('x', '<Space>', borrar_y_escribir('<Space>'))
        poner('x', '<BS>', borrar_y_escribir(''))
        poner('x', '<Del>', borrar_y_escribir(''))
      end)
    end,
  },
}
