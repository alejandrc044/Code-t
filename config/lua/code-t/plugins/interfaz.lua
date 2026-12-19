-- Lo que se ve: tema, pestañas, barra de estado, explorador y terminal.

-- Teclas de neo-tree que taparían los atajos de code-t.
local teclas_arbol = { ['<esc>'] = false, ['<C-b>'] = false, ['<C-f>'] = false }

return {
  { 'nvim-tree/nvim-web-devicons' },

  -- Tema Dark+ Modern
  {
    'Mofiqul/vscode.nvim',
    priority = 1000,
    config = function()
      require('vscode').setup({})
      vim.cmd.colorscheme('vscode')
    end,
  },

  -- Pestañas de arriba
  {
    'akinsho/bufferline.nvim',
    opts = function()
      local cerrar = function(buf) require('code-t.acciones').cerrar_pestana(buf) end
      return {
        options = {
          close_command = cerrar,
          right_mouse_command = cerrar,
          diagnostics = 'nvim_lsp',
          always_show_bufferline = true,
          offsets = { { filetype = 'neo-tree', text = 'EXPLORADOR', text_align = 'left' } },
        },
      }
    end,
  },

  -- Barra de estado
  {
    'nvim-lualine/lualine.nvim',
    opts = {
      options = {
        theme = 'vscode',
        globalstatus = true,
        section_separators = '',
        component_separators = '',
      },
      sections = {
        lualine_a = { function() return 'code-t' end },
        lualine_b = { 'branch', 'diagnostics' },
        lualine_c = { { 'filename', path = 1 } },
        lualine_x = { function() return 'Salir: Esc y /exit  |  Ayuda: F1' end },
        lualine_y = { 'filetype' },
        lualine_z = { 'location' },
      },
    },
  },

  -- Explorador de archivos
  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = 'v3.x',
    dependencies = { 'nvim-lua/plenary.nvim', 'MunifTanjim/nui.nvim' },
    opts = {
      close_if_last_window = false,
      window = { width = 30, mappings = teclas_arbol },
      filesystem = {
        hijack_netrw_behavior = 'disabled',
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        filtered_items = { visible = true, hide_dotfiles = false },
        window = { mappings = teclas_arbol },
      },
    },
  },

  -- Terminal integrada. Se abre con el PATH que tenías antes de entrar en code-t.
  {
    'akinsho/toggleterm.nvim',
    opts = {
      size = 15,
      direction = 'horizontal',
      env = {
        PATH = vim.env.CODE_T_PATH or vim.env.PATH,
        NVIM_APPNAME = '', -- para que un `nvim` lanzado aquí use su propia config
      },
    },
  },

  -- Git en el margen y guías de sangría
  { 'lewis6991/gitsigns.nvim', opts = {} },
  { 'lukas-reineke/indent-blankline.nvim', main = 'ibl', opts = { indent = { char = '│' } } },
}
