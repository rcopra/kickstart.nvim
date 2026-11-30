-- REPL integration for Clojure and other Lisps
-- Connects to a running nREPL (auto-detects .nrepl-port in the project)

-- Leave K to LSP hover, which works without a REPL; Conjure's REPL doc lookup
-- moves to <localleader>K. Must be set before Conjure loads.
vim.g['conjure#mapping#doc_word'] = 'K' -- strings get the <localleader> prefix

vim.pack.add { 'https://github.com/Olical/conjure' }

-- Conjure's mappings use <localleader> (which is `,` in this config).
-- Evaluate the form under the cursor with ,ee; see :help conjure
-- for the rest, or run :ConjureSchool for an interactive tutorial.
-- Connect manually with :ConjureConnect, check status with :ConjureStatus.
