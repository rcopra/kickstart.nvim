-- REPL integration for Clojure and other Lisps
-- Connects to a running nREPL (auto-detects .nrepl-port in the project)

-- Leave K to LSP hover, which works without a REPL; Conjure's REPL doc lookup
-- moves to <localleader>K. Must be set before Conjure loads.
vim.g['conjure#mapping#doc_word'] = 'K' -- strings get the <localleader> prefix

-- The work services run plain nREPL (no CIDER middleware), so pretty-print with
-- nREPL's own printer; Conjure's default, cider.nrepl.pprint, isn't always there.
vim.g['conjure#client#clojure#nrepl#eval#print_function'] = 'nrepl.util.print/pprint'
-- With no REPL running, don't quietly start a Babashka one and eval into that.
vim.g['conjure#client#clojure#nrepl#connection#auto_repl#enabled'] = false

vim.pack.add { 'https://github.com/Olical/conjure' }

-- Conjure's mappings use <localleader> (which is `,` in this config).
-- Evaluate the form under the cursor with ,ee; see :help conjure
-- for the rest, or run :ConjureSchool for an interactive tutorial.
-- Connect manually with :ConjureConnect, check status with :ConjureStatus.
--
-- Cursive equivalents:
--   ,ee  form under cursor   (Send form before caret to REPL)
--   ,er  top-level form      (Send top form to REPL)
--   ,ef  whole file          (Load file in REPL)
--   ,ir  save all + (user/reset)  (the ig-reset REPL command)
--   ,tc / ,tn / ,ta  test under cursor / ns / all loaded  (Run tests in REPL)

-- Dockerised REPLs: the nREPL in the container writes its *internal* port to
-- .nrepl-port, but docker-compose may publish it on another host port
-- (content-service: 7889 -> 7888). Conjure would connect to that internal
-- number, i.e. to whichever project owns it on the host. When the project's
-- compose file maps the .nrepl-port port, connect to the host side instead.
local function compose_host_port()
  local port_file = vim.fs.find('.nrepl-port', { upward = true, path = vim.fn.expand '%:p:h' })[1]
  if not port_file then return nil end
  local root = vim.fs.dirname(port_file)
  local container_port = vim.trim(table.concat(vim.fn.readfile(port_file), ''))
  if container_port == '' then return nil end
  for _, name in ipairs { 'docker-compose.yml', 'docker-compose.yaml', 'compose.yml', 'compose.yaml' } do
    local path = root .. '/' .. name
    if vim.uv.fs_stat(path) then
      for _, line in ipairs(vim.fn.readfile(path)) do
        -- e.g. `- 127.0.0.1:7889:7888` or `- "7889:7888"`
        -- Not after a digit or `.`, so the `1` ending 127.0.0.1 never matches
        local host_port = (' ' .. line):match('[^%d%.](%d+):' .. container_port .. '%f[%D]')
        if host_port then return tonumber(host_port) end
      end
    end
  end
end

-- Conjure has no setting for this, so wrap the function it uses both on load
-- and when an eval finds no connection. Falls through to the stock behaviour
-- if there is no compose mapping (or Conjure renames the function).
local ok_action, action = pcall(require, 'conjure.client.clojure.nrepl.action')
if ok_action and type(action['connect-port-file']) == 'function' then
  local connect_port_file = action['connect-port-file']
  action['connect-port-file'] = function(opts)
    local port = compose_host_port()
    if not port then return connect_port_file(opts) end
    require('conjure.client.clojure.nrepl.server').connect {
      host = require('conjure.config')['get-in'] { 'client', 'clojure', 'nrepl', 'connection', 'default_host' },
      port = port,
      cb = function()
        if opts and opts.cb then opts.cb() end
        action['passive-ns-require']()
      end,
    }
  end
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'clojure',
  group = vim.api.nvim_create_augroup('custom-conjure-clojure', { clear = true }),
  callback = function(args)
    local function map(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { buffer = args.buf, desc = desc }) end

    -- Integrant REPL (dev/src/user.clj). integrant.repl's reset reloads changed
    -- files from disk via tools.namespace, so save everything first, like
    -- Cursive's "Sync all modified files".
    local function user_eval(form)
      return function()
        vim.cmd 'silent! wall'
        vim.cmd('ConjureEval ' .. form)
      end
    end
    map('<localleader>ir', user_eval '(user/reset)', '[I]ntegrant [R]eset')
    map('<localleader>iR', user_eval '(user/reset-all)', '[I]ntegrant reset all')
    map('<localleader>ig', user_eval '(user/go)', '[I]ntegrant [G]o')
    map('<localleader>ih', user_eval '(user/halt)', '[I]ntegrant [H]alt')

    -- vim-test has no Clojure runner, so <leader>t* runs tests in the REPL here
    map('<leader>tn', '<Cmd>ConjureCljRunCurrentTest<CR>', '[T]est [N]earest (REPL)')
    map('<leader>tf', '<Cmd>ConjureCljRunCurrentNsTests<CR>', '[T]est [F]ile (REPL)')
    map('<leader>ts', '<Cmd>ConjureCljRunAllTests<CR>', '[T]est [S]uite: all loaded (REPL)')
  end,
})
