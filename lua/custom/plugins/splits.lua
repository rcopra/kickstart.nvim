-- Alt+arrow moves between nvim splits, then crosses into the adjacent Rex pane
-- at a split edge. Outside Rex it just moves between nvim splits.
--
-- smart-splits v3 ships no backends. The Rex backend also carries the Rex-side
-- action that ~/.config/rex/init.lua loads to forward Cmd+Alt+arrow here as
-- Alt+arrow.
vim.pack.add {
  { src = 'https://github.com/smart-splits-nvim/smart-splits.nvim', version = vim.version.range '3' },
  'https://github.com/rawnly/smart-splits-backend-rex',
}

local splits = require 'smart-splits'
-- No warning outside Rex (e.g. Ghostty): plain split movement is expected there.
splits.setup { mux = { backend = { 'smart-splits-backend-rex' }, warn_if_unusable = false } }

vim.keymap.set('n', '<M-Left>', splits.move_cursor_left, { desc = 'Move to left split/pane' })
vim.keymap.set('n', '<M-Down>', splits.move_cursor_down, { desc = 'Move to lower split/pane' })
vim.keymap.set('n', '<M-Up>', splits.move_cursor_up, { desc = 'Move to upper split/pane' })
vim.keymap.set('n', '<M-Right>', splits.move_cursor_right, { desc = 'Move to right split/pane' })

-- Alt+N/E/U/I (Colemak left/down/up/right): one-modifier chord for the
-- Svalboard; Rex forwards these the same way as Alt+arrows.
vim.keymap.set('n', '<M-n>', splits.move_cursor_left, { desc = 'Move to left split/pane' })
vim.keymap.set('n', '<M-e>', splits.move_cursor_down, { desc = 'Move to lower split/pane' })
vim.keymap.set('n', '<M-u>', splits.move_cursor_up, { desc = 'Move to upper split/pane' })
vim.keymap.set('n', '<M-i>', splits.move_cursor_right, { desc = 'Move to right split/pane' })
