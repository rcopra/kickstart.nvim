-- autopairs
-- https://github.com/windwp/nvim-autopairs

vim.pack.add { 'https://github.com/windwp/nvim-autopairs' }
local npairs = require 'nvim-autopairs'
npairs.setup {}

-- ' and ` are reader macros in Lisps, not paired delimiters
for _, quote in ipairs { "'", '`' } do
  for _, rule in ipairs(npairs.get_rules(quote)) do
    rule.not_filetypes = vim.list_extend(rule.not_filetypes or {}, { 'clojure', 'fennel', 'lisp', 'scheme', 'janet' })
  end
end
