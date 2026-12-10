" Minimal Vim for servers and quick edits. Neovim is the IDE (~/.config/nvim).

syntax enable
filetype plugin indent on

set number ruler showcmd laststatus=2 hidden
set backspace=indent,eol,start
set scrolloff=3 sidescrolloff=5 display=lastline
set cursorline cursorcolumn

set autoindent smarttab shiftround
set expandtab tabstop=2 shiftwidth=2 softtabstop=2
augroup vimrc_indent
  autocmd!
  autocmd FileType python setlocal tabstop=4 shiftwidth=4 softtabstop=4
  autocmd FileType go setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0
  autocmd FileType make setlocal noexpandtab tabstop=8 shiftwidth=8 softtabstop=0
augroup END

set ignorecase smartcase incsearch hlsearch
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>

set wildmenu wildmode=list:longest,full
set path+=**
set wildignore+=*/.git/*,*/node_modules/*,*.o,*.pyc
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case
  set grepformat=%f:%l:%c:%m
endif

nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Ctrl-Up/Down scroll the view, as in VS Code. The raw codes cover terminals
" and tmux where Vim does not recognise the keys.
nnoremap <Esc>[1;5B <C-e>
nnoremap <Esc>[1;5A <C-y>
nnoremap <C-Down> <C-e>
nnoremap <C-Up> <C-y>
inoremap <C-Down> <C-x><C-e>
inoremap <C-Up> <C-x><C-y>

" Ctrl-Left/Right jump by word in visual mode: to the end of the word, so
" Ctrl-Right extends the selection over one word. Raw codes cover tmux.
xnoremap <Esc>[1;5C e
xnoremap <Esc>[1;5D b
xnoremap <C-Right> e
xnoremap <C-Left> b

let g:netrw_banner = 0
let g:netrw_liststyle = 3
nnoremap - :Explore<CR>

" Gruvbox-like retrobox ships with Vim 9; older Vims keep the default scheme.
set background=dark
if !has('gui_running') && &t_Co < 256 && $TERM =~# '256color'
  set t_Co=256
endif
silent! colorscheme retrobox

" Copy yanks, not deletes or changes, to the system clipboard.
if has('mac') && has('clipboard') && exists('##TextYankPost')
  augroup vimrc_clipboard
    autocmd!
    autocmd TextYankPost * if v:event.operator ==# 'y' && v:event.regname !=# '*'
          \ | call setreg('*', v:event.regcontents, v:event.regtype) | endif
  augroup END
elseif has('clipboard_provider') && executable('wl-copy') && executable('wl-paste')
  function! s:WlAvailable() abort
    return executable('wl-copy') && executable('wl-paste')
  endfunction
  function! s:WlCopy(reg, type, str) abort
    call system('wl-copy' . (a:reg ==# '*' ? ' -p' : ''), a:str)
  endfunction
  function! s:WlPaste(reg) abort
    return ['', systemlist('wl-paste --type text/plain;charset=utf-8' . (a:reg ==# '*' ? ' -p' : ''))]
  endfunction
  let v:clipproviders['wl_clipboard'] = {
        \ 'available': function('s:WlAvailable'),
        \ 'copy': {'+': function('s:WlCopy'), '*': function('s:WlCopy')},
        \ 'paste': {'+': function('s:WlPaste'), '*': function('s:WlPaste')},
        \ }
  set clipmethod^=wl_clipboard
  augroup vimrc_clipboard
    autocmd!
    autocmd TextYankPost * if v:event.operator ==# 'y' && v:event.regname !=# '+'
          \ | call setreg('+', v:event.regcontents, v:event.regtype) | endif
  augroup END
endif

" Machine-specific settings.
if filereadable(expand('~/.vimrc.local'))
  execute 'source' fnameescape(expand('~/.vimrc.local'))
endif
