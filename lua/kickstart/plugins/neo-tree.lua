-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}

vim.keymap.set('n', '\\', '<Cmd>Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })

require('neo-tree').setup {
  window = {
    width = 35, -- default is 40
  },
  filesystem = {
    -- Show dotfiles normally, and gitignored files dimmed rather than hidden.
    -- `H` still toggles the dimmed ones off if the tree gets noisy.
    filtered_items = {
      visible = true,
      hide_dotfiles = false,
      hide_gitignored = true, -- with visible = true this means "dim"
      never_show = { '.DS_Store', '.git' },
    },
    window = {
      mappings = {
        ['\\'] = 'close_window',
      },
    },
  },
}
