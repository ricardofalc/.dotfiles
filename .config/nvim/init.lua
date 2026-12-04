-- Neovim as the IDE; Vim stays the minimal editor on servers.
-- Plugins use the built-in vim.pack (0.12+); versions are pinned in
-- nvim-pack-lock.json. Update with :lua vim.pack.update().

vim.g.mapleader = ' '

-- nvim-tree replaces netrw in Neovim; Vim keeps netrw.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local o = vim.opt
o.number = true
o.cursorline = true
o.cursorcolumn = true
o.signcolumn = 'yes'
o.scrolloff = 3
o.sidescrolloff = 5
o.splitright = true
o.splitbelow = true
o.ignorecase = true
o.smartcase = true
o.expandtab = true
o.tabstop = 2
o.shiftwidth = 2
o.softtabstop = 2
o.shiftround = true
o.undofile = true
o.clipboard = 'unnamedplus'
o.wildmode = 'noselect:lastused,full'
o.wildoptions = 'pum,fuzzy'
o.timeoutlen = 500
o.showmode = false -- lualine shows the mode

local autocmd = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup('init', {})

autocmd('FileType', {
  group = group,
  pattern = 'go',
  command = 'setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0',
})

-- Command-line completion pops up while typing.
autocmd('CmdlineChanged', { group = group, pattern = ':', callback = function() vim.fn.wildtrigger() end })

-- :grep uses ripgrep and fills the quickfix list (]q / [q).
if vim.fn.executable('rg') == 1 then
  o.grepprg = 'rg --vimgrep --smart-case --hidden --glob=!.git'
end
autocmd('QuickFixCmdPost', { group = group, pattern = '[^l]*', command = 'cwindow' })

-- Helm templates: tree-sitter's helm parser understands the {{ }} blocks.
vim.filetype.add({
  pattern = {
    ['.*/templates/.*%.ya?ml'] = function(path)
      return vim.fs.root(path, 'Chart.yaml') and 'helm' or nil
    end,
    ['.*/templates/.*%.tpl'] = 'helm',
  },
})

-- Rebuild parsers after nvim-treesitter itself updates.
autocmd('PackChanged', {
  group = group,
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  'https://github.com/ellisonleao/gruvbox.nvim',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/ibhagwan/fzf-lua',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/nvim-tree/nvim-tree.lua',
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/nvim-lualine/lualine.nvim',
})

-- Gruvbox Dark Hard, the same palette as Ghostty, tmux and VS Code.
require('gruvbox').setup({ contrast = 'hard' })
vim.o.background = 'dark'
vim.cmd.colorscheme('gruvbox')

-- Parsers are compiled locally with tree-sitter-cli and a C compiler.
-- Lua, Vimscript, Markdown and C ship with Neovim.
require('nvim-treesitter').install({
  'bash', 'dockerfile', 'go', 'hcl', 'helm', 'json', 'python', 'terraform', 'toml', 'yaml',
})
autocmd('FileType', {
  group = group,
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
})

-- File-type icons as in VS Code. The glyphs come from Ghostty's built-in
-- Nerd Font symbols; no patched font is needed.
require('nvim-web-devicons').setup()

-- VS Code-style explorer that follows the current file and the working
-- directory. Inside it: f finds a file, Tab previews, a/r/d create, rename
-- and delete, g? lists every key.
require('nvim-tree').setup({
  update_focused_file = { enable = true },
  sync_root_with_cwd = true,
  -- The live filter only searches expanded folders, so f searches the whole
  -- repository with the file picker instead.
  on_attach = function(bufnr)
    local api = require('nvim-tree.api')
    api.config.mappings.default_on_attach(bufnr)
    vim.keymap.set('n', 'f', function()
      require('fzf-lua').files({ cwd = vim.fs.root(vim.fn.getcwd(), '.git') })
    end, { buffer = bufnr, desc = 'Find file in repository' })
    vim.keymap.del('n', 'F', { buffer = bufnr })
  end,
  renderer = {
    indent_markers = { enable = true },
    -- Git status as colored names, as in VS Code, not as extra symbols.
    highlight_git = 'name',
    icons = { show = { git = false } },
  },
})

-- Changed lines as bars in the sign column, as in VS Code; a little wider
-- than gitsigns' default ┃.
require('gitsigns').setup({
  signs = { add = { text = '▍' }, change = { text = '▍' } },
  signs_staged = { add = { text = '▍' }, change = { text = '▍' } },
})

-- Status line: mode, branch and changes, file, file type, position. Square
-- sections without Powerline glyphs, like the tmux status line.
require('lualine').setup({
  options = {
    theme = 'gruvbox',
    globalstatus = true,
    section_separators = '',
    component_separators = '│',
  },
  sections = { lualine_x = { 'filetype' } },
  extensions = { 'nvim-tree' },
})

-- fzf-lua drives the fzf binary, so pickers behave like the shell and tmux ones.
local fzf = require('fzf-lua')
fzf.setup({
  defaults = { git_icons = false },
  fzf_colors = true,
})

-- Search from the Git root, so starting Neovim in a subdirectory hides nothing.
local function in_repo(picker)
  return function() fzf[picker]({ cwd = vim.fs.root(0, '.git') }) end
end

-- Space fp: the repositories of tmux prefix + f (bin/git-repos). Choosing one
-- makes it the working directory and opens its file picker.
local function projects()
  fzf.fzf_exec('git-repos', {
    prompt = 'Project> ',
    fzf_opts = { ['--ansi'] = true, ['--delimiter'] = '\t', ['--with-nth'] = '2' },
    preview = "git -C {1} log --color=always -n 40 --format='%C(yellow)%h%C(reset) %s %C(brightblack)%cr%C(reset)'",
    actions = {
      default = function(selected)
        local path = selected[1]:match('^[^\t]+')
        vim.cmd('silent cd ' .. vim.fn.fnameescape(path))
        fzf.files({ cwd = path })
      end,
    },
  })
end

local gitsigns = require('gitsigns')

-- Space e: from a file, go to the tree (opening it if needed, on the current
-- file); from the tree, close it.
local function tree()
  local api = require('nvim-tree.api')
  if api.tree.is_tree_buf() then
    api.tree.close()
  else
    api.tree.open({ find_file = true })
  end
end

-- Space shows this list after a short pause.
require('which-key').setup({ icons = { mappings = false } })
require('which-key').add({ { '<leader>f', group = 'find' }, { '<leader>g', group = 'git' } })

-- One table drives the mappings and the Space h list.
local keys = {
  { '<leader>ff', in_repo('files'), 'Files in repository' },
  { '<C-p>', in_repo('files'), 'Files in repository' },
  { '<leader>fg', in_repo('live_grep'), 'Grep repository' },
  { '<leader>fw', in_repo('grep_cword'), 'Grep word under cursor' },
  { '<leader>fb', fzf.buffers, 'Open buffers' },
  { '<leader>fr', fzf.oldfiles, 'Recent files' },
  { '<leader>fh', fzf.helptags, 'Neovim help' },
  { '<leader>fp', projects, 'Projects under ~/git' },
  { '<leader>e', tree, 'File tree: focus or close (f finds, Tab previews, g? help)' },
  { '-', '<Cmd>NvimTreeFindFile<CR>', 'Show current file in tree' },
  { ']h', function() gitsigns.nav_hunk('next') end, 'Next change' },
  { '[h', function() gitsigns.nav_hunk('prev') end, 'Previous change' },
  { '<leader>gp', gitsigns.preview_hunk, 'Preview change' },
  { '<leader>gr', gitsigns.reset_hunk, 'Undo change' },
  { '<leader>gb', gitsigns.blame_line, 'Blame line' },
  -- Splits mirror tmux (prefix % " x) under the leader key.
  { '<leader>|', '<C-w>v', 'Split right' },
  { '<leader>-', '<C-w>s', 'Split below' },
  { '<leader>x', '<C-w>c', 'Close split' },
  { '<C-h>', '<C-w>h', 'Go to left split' },
  { '<C-j>', '<C-w>j', 'Go to lower split' },
  { '<C-k>', '<C-w>k', 'Go to upper split' },
  { '<C-l>', '<C-w>l', 'Go to right split' },
}
for _, k in ipairs(keys) do
  vim.keymap.set('n', k[1], k[2], { desc = k[3] })
end

-- Space h: the shortcuts above, then every mapping Neovim knows.
local function shortcuts()
  local advanced = 'All shortcuts (advanced)'
  local lines = {}
  for i, k in ipairs(keys) do
    local lhs = k[1]:gsub('<leader>', 'Space '):gsub('<C%-(.)>', 'Ctrl-%1')
    lines[i] = string.format('%-10s %s', lhs, k[3])
  end
  table.insert(lines, advanced)
  fzf.fzf_exec(lines, {
    prompt = 'Shortcuts> ',
    actions = {
      default = function(selected)
        if selected[1] == advanced then
          return fzf.keymaps()
        end
        for i, line in ipairs(lines) do
          if line == selected[1] then
            vim.api.nvim_feedkeys(vim.keycode(keys[i][1]), 'm', false)
          end
        end
      end,
    },
  })
end
vim.keymap.set('n', '<leader>h', shortcuts, { desc = 'Shortcuts' })

vim.keymap.set('n', '<Esc>', '<Cmd>nohlsearch<CR>')
