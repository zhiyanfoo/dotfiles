vim.pack.add({
  'https://github.com/zenbro/mirror.vim',
  'https://github.com/rust-lang/rust.vim',
  'https://github.com/tpope/vim-commentary',
  'https://github.com/wesQ3/vim-windowswap',
  'https://github.com/tpope/vim-repeat',
  'https://github.com/svermeulen/vim-easyclip',
  'https://github.com/christoomey/vim-tmux-navigator',
  'https://github.com/vim-scripts/UnconditionalPaste',
  'https://github.com/terryma/vim-multiple-cursors',
  'https://github.com/chrisbra/Recover.vim',
  'https://github.com/junegunn/fzf',
  'https://github.com/junegunn/fzf.vim',
  'https://github.com/maxbrunsfeld/vim-emacs-bindings',
  'https://github.com/drmikehenry/vim-headerguard',
  'https://github.com/svermeulen/vimpeccable',
  'https://github.com/Shougo/ddc.vim',
  'https://github.com/vim-denops/denops.vim',
  'https://github.com/Shougo/ddc-nvim-lsp',
  'https://github.com/Shougo/ddc-source-around',
  'https://github.com/Shougo/ddc-matcher_head',
  'https://github.com/Shougo/ddc-sorter_rank',
  'https://github.com/Shougo/ddc-ui-native',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/Julian/lean.nvim',
  -- 'https://github.com/github/copilot.vim',
})

-- Disable unused language providers (silences :checkhealth warnings)
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0

-- Register gotmpl filetype so gopls config doesn't warn
vim.filetype.add({ extension = { gotmpl = 'gotmpl' } })

-- Stop nvim probing the terminal for OSC 52 support (`:h clipboard-osc52`).
-- The probe is an XTGETTCAP DCS -- ESC P + q 4D73 ESC \ , 4D73 being hex for the
-- `Ms` capability. screen's DCS handling is passthrough: it strips the wrapper
-- and writes the payload to the display as plain text, so `+q4D73` appears as
-- garbage on the terminal. It lands straight on the display, bypassing screen's
-- window buffer, so screen never knows to repaint over it.
--
-- Nothing is lost by turning it off: the detected provider is only used when no
-- clipboard tool is found *and* 'clipboard' is unset, and both are set below.
-- Inside screen the detection can't work anyway (no reply comes back, and screen
-- drops OSC 52 regardless -- which is why osc52-copy writes to the display tty).
-- Must be set early, before the TUI would send the query.
local termfeatures = vim.g.termfeatures or {}
termfeatures.osc52 = false
vim.g.termfeatures = termfeatures

-- Over SSH there's no X server, so xclip can't reach the laptop's clipboard.
-- Use OSC 52 escape sequences instead, sent by bin/osc52-copy -- which writes
-- them to the tty *screen* is attached to. Emitting them from in here (with
-- nvim_ui_send) routes them through screen, which drops OSC 52 outright and
-- truncates its DCS passthrough at ~500 bytes, so all but tiny yanks vanished.
local osc52_copy = vim.fn.expand('~/.local/bin/osc52-copy')

-- Synchronous on purpose: with vim.system() a yank followed straight by :q can
-- reap the child before it writes.
local function osc52_send(text)
  vim.fn.system({ osc52_copy }, text)
end

-- STY means we're in screen on the dev box; SSH_TTY, a bare ssh session.
local function remote()
  return vim.env.STY ~= nil or vim.env.SSH_TTY ~= nil
end

-- copy_path: used by :CP/:CF/:CL — direct OSC 52 since setreg('+', ...)
-- doesn't reliably invoke vim.g.clipboard.copy for scalar assignments.
_G.copy_path = function(text)
  if remote() then
    osc52_send(text)
  else
    vim.fn.setreg('+', text)
  end
  vim.notify('Copied: ' .. text)
end

if remote() then
  -- Don't append a newline for linewise yanks: nvim already terminates the
  -- register with a final empty element, so the concat below supplies it.
  local function copy(lines, _)
    osc52_send(table.concat(lines, '\n'))
  end
  local function paste()
    return { vim.fn.split(vim.fn.getreg('"'), '\n'), vim.fn.getregtype('"') }
  end
  vim.g.clipboard = {
    name = 'OSC 52 (display tty)',
    copy = { ['+'] = copy, ['*'] = copy },
    paste = { ['+'] = paste, ['*'] = paste },
  }
end

-- OPTIONS
vim.opt.showcmd = true
vim.opt.number = true
vim.opt.cmdheight = 1
vim.opt.ruler = true
vim.opt.wildmode = 'longest,list,full'
vim.opt.wildmenu = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.textwidth = 96
vim.opt.backspace = 'indent,eol,start'
vim.opt.foldmethod = 'indent'
vim.opt.foldlevel = 99
vim.opt.undodir = vim.fn.expand('~/.config/nvim/undodir')
vim.opt.undofile = true
vim.opt.scrolloff = 5
vim.opt.hidden = true
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.expandtab = true
vim.opt.mouse = 'a'
vim.opt.clipboard = 'unnamedplus'

vim.cmd('syntax on')
vim.cmd('filetype plugin indent on')

vim.opt.background = 'dark'
vim.cmd.colorscheme('habamax')

-- AUTOCOMMANDS
local augroup = vim.api.nvim_create_augroup('vimrc', { clear = true })

vim.api.nvim_create_autocmd('FileType', {
  group = augroup,
  pattern = 'crontab',
  command = 'setlocal nobackup nowritebackup',
})

vim.api.nvim_create_autocmd('CursorMovedI', {
  group = augroup,
  pattern = '*',
  command = "if pumvisible() == 0|silent! pclose|endif",
})

vim.api.nvim_create_autocmd('InsertLeave', {
  group = augroup,
  pattern = '*',
  command = "if pumvisible() == 0|silent! pclose|endif",
})

vim.api.nvim_create_autocmd('FileType', {
  group = augroup,
  pattern = '*',
  command = 'setlocal formatoptions-=c formatoptions-=r formatoptions-=o',
})

vim.api.nvim_create_autocmd('BufWritePre', {
  group = augroup,
  pattern = { '*.c', '*.cpp', '*.java', '*.php', '*.py', '*.js', '*.ts', '*.rkt' },
  command = [[%s/\s\+$//e]],
})

-- MAPPINGS
vim.g.mapleader = ','

local map = vim.keymap.set

map('n', '<S-U>', '<C-R>')

map('n', '<leader>el', ':edit ~/.config/nvim/lua/tools.lua<cr>')
map('n', '<leader>sv', ':source $MYVIMRC<cr>')
map('n', '<leader>evs', ':edit ~/.config/nvim/init.lua<cr>')

map('n', 'H', '^')
map('n', 'L', '$')
map('v', 'H', '^')
map('v', 'L', '$h')

map('n', 'k', function() return vim.v.count == 0 and 'gk' or 'k' end, { expr = true })
map('n', 'j', function() return vim.v.count == 0 and 'gj' or 'j' end, { expr = true })

map('n', '<leader>nn', ':bnext<cr>')
map('n', '<leader>pp', ':bprevious<cr>')
map('n', '<leader>bd', function()
  local buf = vim.api.nvim_get_current_buf()
  vim.cmd('bprevious')
  vim.cmd('bdelete ' .. buf)
end)

map('n', '<leader>ht', 'ihttp://')

map('n', '<c-h>', ':TmuxNavigateLeft<cr>', { silent = true })
map('n', '<c-j>', ':TmuxNavigateDown<cr>', { silent = true })
map('n', '<c-k>', ':TmuxNavigateUp<cr>', { silent = true })
map('n', '<c-l>', ':TmuxNavigateRight<cr>', { silent = true })

map('n', '<leader>cdd', ':cd %:p:h<cr>')

map('v', '//', 'y/<C-R>"<CR>')

map('n', 'cp', '"_dwhp')

map('n', '<leader>hh', ':noh<cr>')

map('n', '<leader>sp', ':set spell spelllang=en<cr>')
map('n', '<leader>spn', ':set nospell<cr>')

map('n', '<c-p>', ':Files<cr>', { silent = true })
map('n', 'M', ':Buffers<cr>')

map('n', '<F5>', [[:let _s=@/ <Bar> :%s/\s\+$//e <Bar> :let @/=_s <Bar> :nohl <Bar> :unlet _s <CR>]], { silent = true })

map('n', 'q:', '<Nop>')
map('n', '<F1>', '<Nop>')

map('n', '<leader>gi', ':!goimports -w %:p<CR>')

map('n', '<leader>cc', ':cclose<CR>')

map('n', '<leader>cf', ':let @*=expand("%:p")<CR>')

map('x', '<c-c>', '<esc>')

vim.cmd([[imap <silent><script><expr> <C-I> copilot#Accept("\<CR>")]])

-- PLUGIN CONFIG
vim.g.rust_clip_command = 'pbcopy'
vim.g.rustfmt_autosave = 0
vim.g.fzf_layout = { down = '~40%' }

vim.cmd([[command! -bang -nargs=* Ag call fzf#vim#ag(<q-args>, {'options': '--delimiter : --nth 4..'}, <bang>0)]])
map('n', '<c-a>', ':Ag<cr>')

vim.cmd([[command! CopyFull call v:lua.copy_path(expand('%:p'))]])
vim.cmd([[command! CopyPath call v:lua.copy_path(expand('%:.'))]])
vim.cmd([[command! CP call v:lua.copy_path(expand('%:.'))]])
vim.cmd([[command! CF call v:lua.copy_path(expand('%:p'))]])
vim.cmd([[command! CL call v:lua.copy_path(expand('%:.') . ':' . line('.'))]])

vim.cmd([[command! Scratch lua require'tools'.makeScratch()]])

vim.cmd([[
function! GitBrowse(args) abort
    if a:args.filename ==# ''
        return
    endif
    let l:remote = trim(system('git config branch.'.a:args.branch.'.remote 2>/dev/null || echo origin'))
    let l:remote_url = trim(system('git config --get remote.' . l:remote . '.url'))
    let l:remote_url = substitute(l:remote_url, '^git@github\.com:', 'https://github.com/', '')
    let l:remote_url = substitute(l:remote_url, '^ssh://git@github\.com/', 'https://github.com/', '')
    let l:remote_url = substitute(l:remote_url, '\.git$', '', '')
    let l:branch = a:args.branch
    let l:remote_ref = trim(system('git ls-remote --heads ' . shellescape(l:remote) . ' ' . shellescape(l:branch)))
    if l:remote_ref ==# ''
        let l:branch = 'main'
    endif
    let l:url = l:remote_url . '/blob/' . l:branch . '/' . a:args.filename
    if a:args.range != 0
        let l:url = l:url . '#L' . a:args.line1
        if a:args.line2 != a:args.line1
            let l:url = l:url . '-L' . a:args.line2
        endif
    endif
    call system('open ' . shellescape(l:url))
endfunction

command! -range GB call GitBrowse({
            \ 'branch': trim(system('git rev-parse --abbrev-ref HEAD 2>/dev/null')),
            \ 'filename': trim(system('git ls-files --full-name ' . expand('%'))),
            \ 'range': <range>,
            \ 'line1': <line1>,
            \ 'line2': <line2>,
            \ })
]])

-- ddc
vim.fn['ddc#custom#patch_global']('ui', 'native')
vim.fn['ddc#custom#patch_global']('sources', { 'around' })
vim.fn['ddc#custom#patch_global']('sourceOptions', {
  _ = {
    matchers = { 'matcher_head' },
    sorters = { 'sorter_rank' },
  },
})

vim.cmd([[
inoremap <silent><expr> <TAB>
\ pumvisible() ? '<C-n>' :
\ (col('.') <= 1 <Bar><Bar> getline('.')[col('.') - 2] =~# '\s') ?
\ '<TAB>' : ddc#map#manual_complete()
inoremap <expr><S-TAB> pumvisible() ? '<C-p>' : '<C-h>'
]])

vim.fn['ddc#enable']()

-- lean.nvim
vim.g.lean_config = { mappings = true }

-- Lua modules
require('startup')
require('tools')

local overrides = vim.fn.expand('~/.config/dotfiles/local/nvim.lua')
if vim.fn.filereadable(overrides) == 1 then
  dofile(overrides)
end
