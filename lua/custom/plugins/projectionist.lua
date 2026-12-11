-- Alternate files: jump between a source file and its test with :A
-- (:AV / :AS / :AT open it in a vertical split / split / tab). If the test
-- doesn't exist yet, :A opens a new buffer at the right path.
-- Mirrored in IntelliJ by ~/.ideavimrc (GotoTest, Cmd+Shift+T).
vim.pack.add { 'https://github.com/tpope/vim-projectionist' }

-- Clojure projections, enabled per project by which test directory exists.
-- `*` matches across directories, so src/foo/bar.clj ↔ tests/unit/foo/bar_test.clj.
local function clojure_projections(test_dir)
  local p = {}
  for _, ext in ipairs { 'clj', 'cljc', 'cljs' } do
    p['src/*.' .. ext] = { type = 'source', alternate = test_dir .. '/{}_test.' .. ext }
    p[test_dir .. '/*_test.' .. ext] = { type = 'test', alternate = 'src/{}.' .. ext }
  end
  return p
end

local work = clojure_projections 'tests/unit' -- the work services
-- e2e tests have no unit counterpart, but can still jump back to the source
for _, ext in ipairs { 'clj', 'cljc', 'cljs' } do
  work['tests/e2e/*_test.' .. ext] = { type = 'test', alternate = 'src/{}.' .. ext }
end

vim.g.projectionist_heuristics = {
  ['src/&tests/unit/'] = work,
  ['src/&test/'] = clojure_projections 'test', -- standard Clojure layout
}

vim.keymap.set('n', '<leader>ta', function()
  if vim.fn.exists ':A' == 2 then
    vim.cmd 'A'
  else
    vim.notify('No alternate file: this project has no projections', vim.log.levels.WARN)
  end
end, { desc = '[T]est [A]lternate: jump between source and test' })
