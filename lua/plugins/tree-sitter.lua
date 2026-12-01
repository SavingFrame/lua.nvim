require('nvim-treesitter').setup({
  -- Directory to install parsers and queries to (prepended to `runtimepath` to have priority)
  install_dir = vim.fn.stdpath('data') .. '/site',
})

local ts_runtime = vim.fn.stdpath('data') .. '/site/pack/core/opt/nvim-treesitter/runtime'
if vim.fn.isdirectory(ts_runtime) == 1 then
  vim.opt.runtimepath:append(ts_runtime)
end
local languages = {
  'c',
  'lua',
  'rust',
  'python',
  'javascript',
  'typescript',
  'html',
  'css',
  'json',
  'bash',
  'go',
  'gomod',
  'gowork',
  'gosum',
  'regex',
  'dockerfile',
  'markdown',
  'latex',
  'yaml',
  'svelte',
  'ron',
  'nu',
  'qmljs',
}
-- replicate `ensure_installed`, runs asynchronously, skips existing languages
require('nvim-treesitter').install(languages)

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('treesitter.setup', {}),
  callback = function(args)
    local buf = args.buf
    local filetype = args.match

    -- you need some mechanism to avoid running on buffers that do not
    -- correspond to a language (like oil.nvim buffers), this implementation
    -- checks if a parser exists for the current language
    local language = vim.treesitter.language.get_lang(filetype) or filetype
    if not vim.treesitter.language.add(language) then
      return
    end

    -- Folding disabled temporarily while debugging E316/E317 crashes on scratch/floating buffers.

    vim.wo.foldmethod = 'expr'
    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'

    -- replicate `highlight = { enable = true }`
    vim.treesitter.start(buf, language)

    -- Keep the existing indenters for Python and QML (qmljs has no indent queries).
    if language ~= 'python' and language ~= 'qmljs' then
      vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- configuration
require('nvim-treesitter-textobjects').setup({
  select = {
    -- Automatically jump forward to textobj, similar to targets.vim
    lookahead = true,
    -- You can choose the select mode (default is charwise 'v')
    --
    -- Can also be a function which gets passed a table with the keys
    -- * query_string: eg '@function.inner'
    -- * method: eg 'v' or 'o'
    -- and should return the mode ('v', 'V', or '<c-v>') or a table
    -- mapping query_strings to modes.
    selection_modes = {
      ['@parameter.outer'] = 'v', -- charwise
      ['@function.outer'] = 'V',  -- linewise
      -- ['@class.outer'] = '<c-v>', -- blockwise
    },
    -- If you set this to `true` (default is `false`) then any textobject is
    -- extended to include preceding or succeeding whitespace. Succeeding
    -- whitespace has priority in order to act similarly to eg the built-in
    -- `ap`.
    --
    -- Can also be a function which gets passed a table with the keys
    -- * query_string: eg '@function.inner'
    -- * selection_mode: eg 'v'
    -- and should return true of false
    include_surrounding_whitespace = false,
  },
})

-- Select keymaps
-- Function
vim.keymap.set({ 'x', 'o' }, 'af', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@function.outer', 'textobjects')
end)
vim.keymap.set({ 'x', 'o' }, 'if', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@function.inner', 'textobjects')
end)
-- Class
vim.keymap.set({ 'x', 'o' }, 'ac', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@class.outer', 'textobjects')
end)
vim.keymap.set({ 'x', 'o' }, 'ic', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@class.inner', 'textobjects')
end)
-- Block/conditional/loop
vim.keymap.set({ 'x', 'o' }, 'ao', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@block.outer', 'textobjects')
end)
vim.keymap.set({ 'x', 'o' }, 'io', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@block.inner', 'textobjects')
end)
-- Parameter
vim.keymap.set({ 'x', 'o' }, 'aa', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@parameter.outer', 'textobjects')
end)
vim.keymap.set({ 'x', 'o' }, 'ia', function()
  require('nvim-treesitter-textobjects.select').select_textobject('@parameter.inner', 'textobjects')
end)
-- configuration
require('nvim-treesitter-textobjects').setup({
  move = {
    -- whether to set jumps in the jumplist
    set_jumps = true,
  },
})

-- keymaps
-- Function movements
vim.keymap.set({ 'n', 'x', 'o' }, ']f', function()
  require('nvim-treesitter-textobjects.move').goto_next_start('@function.outer', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, '[f', function()
  require('nvim-treesitter-textobjects.move').goto_previous_start('@function.outer', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, ']F', function()
  require('nvim-treesitter-textobjects.move').goto_next_end('@function.outer', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, '[F', function()
  require('nvim-treesitter-textobjects.move').goto_previous_end('@function.outer', 'textobjects')
end)

-- Class movements
vim.keymap.set({ 'n', 'x', 'o' }, ']c', function()
  require('nvim-treesitter-textobjects.move').goto_next_start('@class.outer', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, '[c', function()
  require('nvim-treesitter-textobjects.move').goto_previous_start('@class.outer', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, ']C', function()
  require('nvim-treesitter-textobjects.move').goto_next_end('@class.outer', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, '[C', function()
  require('nvim-treesitter-textobjects.move').goto_previous_end('@class.outer', 'textobjects')
end)

-- Parameter movements
vim.keymap.set({ 'n', 'x', 'o' }, ']a', function()
  require('nvim-treesitter-textobjects.move').goto_next_start('@parameter.inner', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, '[a', function()
  require('nvim-treesitter-textobjects.move').goto_previous_start('@parameter.inner', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, ']A', function()
  require('nvim-treesitter-textobjects.move').goto_next_end('@parameter.inner', 'textobjects')
end)
vim.keymap.set({ 'n', 'x', 'o' }, '[A', function()
  require('nvim-treesitter-textobjects.move').goto_previous_end('@parameter.inner', 'textobjects')
end)
