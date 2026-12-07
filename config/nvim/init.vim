" jb0 - neovim

set nocompatible              " Use Vim defaults instead of Vi
filetype plugin indent on     " Enable detection, plugins, and indenting

" --- fried rice ---
syntax on
set t_Co=256
set background=dark

try
    colorscheme wildcharm
    " colorscheme retrobox

    " Set Background color
    execute 'highlight Normal guibg=#1c1c1c ctermbg=234'
    execute 'highlight NormalNC guibg=#1c1c1c ctermbg=234'
    execute 'highlight SignColumn guibg=#1c1c1c ctermbg=234'
    execute 'highlight LineNr guibg=#1c1c1c ctermbg=234'
    execute 'highlight FoldColumn guibg=#1c1c1c ctermbg=234'
    execute 'highlight EndOfBuffer guibg=#1c1c1c ctermbg=234'
catch
    " default theme
endtry
" --- rice end ---


set encoding=utf-8
set history=1000

" ui & visual 
set number                    " Show line numbers
set relativenumber            " Use relative numbers 
set cursorline                " Highlight the current line
set showmatch                 " Highlight matching brackets [{()}]
set laststatus=2              " Always show the status line
set ruler                     " Show cursor position (line, col)
set visualbell                " Flash screen instead of beeping on errors
set mouse=a                   " Enable mouse support (useful for scrolling/clicking)

set wildmenu                  " Visual autocomplete for command menu
set wildmode=full
set wildoptions=pum           " Enable the vertical popup menu for command-line completion
set pumheight=15              " Optional: Set the maximum height of the popup menu (e.g., 15 rows)
set wildchar=<Tab>
set wildcharm=<C-Z>

" indentation
set tabstop=4                 " Number of visual spaces per TAB
set softtabstop=4             " Number of spaces per TAB when editing
set shiftwidth=4              " Number of spaces for auto-indenting
set expandtab                 " Convert tabs to spaces
set autoindent                " Copy indent from current line when starting a new one
set smartindent               " Insert indents automatically where appropriate

" search 
set incsearch                 " Search as you type
set hlsearch                  " Highlight search results
set ignorecase                " Ignore case when searching...
set smartcase                 " ...unless you include an uppercase letter

" swap/backup
set nobackup                  " yolo
set nowritebackup
set autoread                  " reload file if changed outside
set swapfile                  " keep swap files

" --- keybinds ---
let mapleader = ";"

nnoremap <expr> <CR> v:hlsearch ? ':nohlsearch<CR>' : '<CR>'

" split navigation (ctrl+hjkl) and resize (alt+hjkl)
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <silent> <M-h> :vertical resize -3<CR>
nnoremap <silent> <M-l> :vertical resize +3<CR>
nnoremap <silent> <M-j> :resize +3<CR>
nnoremap <silent> <M-k> :resize -3<CR>

"nnoremap <silent> <C-Bslash> :vsplit<CR>
nnoremap <silent> <C-_> :vsplit \| bnext<CR>
nnoremap <silent> <C-/> :vsplit \| bnext<CR>

nnoremap <silent> <C-q> :bd<CR>

" Quick edit and reload .vimrc
nnoremap <Leader>ve :vsp $MYVIMRC<CR>
nnoremap <Leader>vr :source $MYVIMRC<CR>

" Press ';;' to exit Insert && Terminal Mode 
" inoremap <leader><leader> <Esc>
tnoremap <leader><leader> <C-\><C-n>


" Use Tab to navigate through buffers (tabs)
nnoremap <silent> <Tab> :bnext<CR>
nnoremap <silent> <S-Tab> :bprevious<CR>
nnoremap <silent> <leader>bd :bd<CR>
nnoremap <silent> <leader>bD :bd!<CR>
nnoremap <silent> <leader>bn :enew<CR>

" <leader><tag> switch to last buffer
nnoremap <silent> <leader><Tab> :b#<CR>



" --- netrw ---
let g:netrw_banner = 0              " no help banner
let g:netrw_liststyle = 3           " tree view (3) 
let g:netrw_winsize = 25            " width 25% of screen

let g:netrw_fastbrowse = 0

augroup NetrwCleanBuffers
  autocmd!
  autocmd FileType netrw setlocal bufhidden=wipe nobuflisted
augroup END

augroup NetrwCustom
  autocmd!
  " close netrw when select file
  autocmd FileType netrw autocmd BufLeave <buffer> if &filetype == 'netrw' | silent! bd | filetype detect | endif
  " shift-c change dir (uses active netrw dir when available)
  autocmd FileType netrw nnoremap <buffer> <silent> C :execute 'Explore ' . fnameescape(input('Directory: ', get(b:, 'netrw_curdir', expand('%:p:h')), 'dir'))<CR>
augroup END

function! ToggleNetrw()
  if &filetype ==# 'netrw'
    if winnr('$') > 1
      close
    else
      bdelete
    endif
  else
    " Open netrw in the current file's directory (or cwd if unnamed)
    let l:dir = empty(expand('%:p')) ? getcwd() : expand('%:p:h')
    execute 'Lexplore ' . fnameescape(l:dir)
  endif
endfunction

" netrw toggle open/close keymaps
nnoremap <silent> E :call ToggleNetrw()<CR>
nnoremap <silent> <leader>e :call ToggleNetrw()<CR>
" --- netrw end ---



" --- status line ---
set showtabline=0
set laststatus=2

function! MyStatusLine()
    let l:s = ''
    let l:buflist = filter(range(1, bufnr('$')), 'buflisted(v:val)')
    let l:cur_buf = bufnr('%')

    for l:i in l:buflist
        let l:name = fnamemodify(bufname(l:i), ':t')
        if empty(l:name)
            let l:name = '[new]'
        endif
        let l:modified = getbufvar(l:i, '&modified') ? '*' : ''
        let l:hl = (l:i == l:cur_buf) ? '%#StatusLine#' : '%#StatusLineNC#'
        let l:s .= l:hl . ' ' . l:i . ':' . l:name . l:modified . ' '
    endfor
    
    let l:ro = &readonly ? '[read-only]' : ''
    let l:ft = empty(&filetype) ? '' : ' [' . &filetype . ']'

"    let l:s .= '%=%#StatusLine# %l/%L:%c' . l:ft . l:ro . ' '
    let l:s .= '%#StatusLineNC#%=' . ' %l/%L:%c' . l:ro . l:ft . ' '
    return l:s
endfunction

set statusline=%!MyStatusLine()

" --- shell term split ---

" on microsoft, use pwsh
if has('win32')
  function! s:UsePowerShell(exe)
    let &shell = a:exe
    let &shellcmdflag = '-NoLogo -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;'
    let &shellredir = '2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode'
    let &shellpipe = '2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode'
    set shellquote=
    set shellxquote=
  endfunction

  if executable('pwsh')
    call s:UsePowerShell('pwsh')
  elseif executable('powershell')
    call s:UsePowerShell('powershell')
  endif
endif


let s:term_buf = -1

function! ToggleBottomTerm()
  " If the terminal window is currently visible, close/hide it
  if s:term_buf != -1 && bufexists(s:term_buf)
    let l:win = bufwinid(s:term_buf)
    if l:win != -1
      call win_execute(l:win, 'hide')
      return
    endif

    " Terminal buffer exists in background: open it in a bottom split
    botright 12split
    execute 'buffer ' . s:term_buf
    startinsert
    return
  endif

  " Otherwise create a new bottom terminal split
  botright 12split | terminal
  let s:term_buf = bufnr('%')
  startinsert
endfunction

" shift-t to toggle term, ctrl-q to quit term
nnoremap <silent> T :call ToggleBottomTerm()<CR>
tnoremap <silent> T <C-\><C-n>:call ToggleBottomTerm()<CR>
tnoremap <silent> <C-q> <C-\><C-n>:bd!<CR>

" --- plugins & extra ---
if has('nvim')
    lua if vim.fn.filereadable(vim.fn.stdpath("config") .. "/lua/plugins.lua") == 1 then require("plugins") end
    lua if vim.fn.filereadable(vim.fn.stdpath("config") .. "/lua/jb-sessions.lua") == 1 then require("jb-sessions").setup({ min_buffers = 2, max_age_days = 30 }) end
endif
