" Ensure vim-plug is installed
if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
    \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

"----
call plug#begin('~/.vim/rucksack-plugged')

"  plugin library: https://vimawesome.com
Plug 'tpope/vim-sensible'                " defaults that everyone can agree on.
source ~/rucksack/fzf/plugs.vimrc        " fuzzy search

Plug 'vim-airline/vim-airline'           " status line
Plug 'vim-airline/vim-airline-themes'    " + themes

Plug 'mg979/vim-visual-multi'            " Multi-cursor (ctrl+n)
Plug 'tpope/vim-surround'                " Change surrounding tokens (cs, ds, ys)

Plug 'dense-analysis/ale'                " ALE : linting
Plug 'tpope/vim-commentary'              " Toggle comments

Plug 'airblade/vim-gitgutter'            " git-diffs in the gutter
Plug 'tpope/vim-fugitive'                " Git client

Plug 'elixir-editors/vim-elixir'         " vim config for Elixir
Plug 'hashivim/vim-terraform'            " without this, terraform editing is milquetoast

Plug 'lifepillar/vim-solarized8'         " latest Solarized scheme (works also with Ghostty)

set runtimepath+=~/rucksack/vim          " rucksack's own runtime files (syntax/, ftdetect/)

call plug#end()

" on macOS, query the System Appearance setting for dark or light mode
if has('mac') && system('defaults read -g AppleInterfaceStyle 2>/dev/null') =~? 'dark'
  let g:background = "dark"
else
  let g:background = "light"
endif

"=========================================================================
" Plugin Configuration (alphabetical)

"==- fzf
source ~/rucksack/fzf/.vimrc

"==- vim-airline
let g:airline_theme="solarized"
let g:airline_solarized_bg=g:background

" default extension

" sections:
"  During init:
"    a - mode indicator (e.g. 'NORMAL', 'INSERT', 'PASTE', 'SPELL', ...)
"    b - git branch, changes (from vim-gitgutter)
"    c - filename
"    error - ALE errors
"    ...
"    warning - ALE warnings
"    x - filetype
"    y - file encodings and endings
"    z - position in file
"  After init:
"    branch - (set by vim-gitgutter) git branch info
"    hunks - git change stats
let g:airline#extensions#default#layout = [['z', 'c', 'x', 'b'], ['error', 'warning']]
let g:airline_section_z = '%l:%v'   " current line:column
let g:airline_section_x = '«%{&filetype}»'

" PatchAirlinePalette() ensures that section z (file position)'s bg color
" matches the line number's gutter bg color for 'normal' and 'commandline'
" modes (retains indicating which mode we're in through this section's color).
let g:airline_theme_patch_func = 'PatchAirlinePalette'
function! PatchAirlinePalette(palette) abort
  let gutter = airline#themes#get_highlight('LineNr')   " [guifg, guibg, ctermfg, ctermbg, ...]
  for [name, colors] in items(a:palette)
    if index(['normal', 'commandline'], name) >= 0 && has_key(colors, 'airline_z')
      let colors.airline_z[1] = gutter[1]   " guibg
      let colors.airline_z[3] = gutter[3]   " ctermbg
    endif
  endfor
endfunction

" ALE extension
let g:airline#extensions#ale#enabled = 1
let g:airline#extensions#ale#error_symbol = '💣:'
let g:airline#extensions#ale#warning_symbol = '⚠️:'

" git Branch extension
let g:airline#extensions#branch#enabled = 1

let g:airline#parts#ffenc#skip_expected_string = 'utf-8[unix]'


"=========================================================================
" vim Config
"    (keep after plugin config so plugins can modify features)

"==- baseline
set nocompatible   " compatible disables a bunch of vim features; ensure it is off.
set modelines=5    " restore default lines searched for '# vim ...'  (cleared by a plugin?)
set noshowmode     " we show mode in other ways/settings; this becomes redundant

"==- Appearance
syntax enable
let &background=g:background  " equiv to `set background=(setting of g:background)`
colorscheme solarized8_high

" invisible chars
set listchars=tab:→\ ,space:·,nbsp:␣,trail:•,eol:¶,precedes:«,extends:»
" note- solarized8 sets highlight group `SpecialKey` automatically.

" highlight trailing whitespace
highlight TrailingWhitespace ctermbg=red guibg=red
augroup trailingspaces
  autocmd!
  autocmd BufWinEnter * match TrailingWhitespace /\s\+$/
  autocmd BufWinLeave * call clearmatches()
augroup END

set incsearch       " show searching incrementally (as you type)
set hlsearch        " highlight all search matches
                    " <esc> clears search highlights
nmap <esc> :nohlsearch<cr>
nmap <Esc>[27u :nohlsearch<cr>

set scrolloff=5     " keep cursor away from edge while scrolling

"==- Indentation
set tabstop=2      " how many spaces a tab character is converted to when inserted.
set shiftwidth=2   " how many spaces each >> indents.
set softtabstop=2  " how many spaces a <Tab> feels like when hitting <Tab> or <BS>
set expandtab      " convert tabs to spaces

set cindent        " use the most 'clever' OOTB autoindenting strategy {autoindent, smartindent, cindent, indentexpr}

set directory=/tmp/ " put swap files in /tmp -- they are ephemeral; don't liter the workspace.

"==- Navigation

" default to absolute line numbering;
" buffer with focus toggles to relative line numbering
augroup numbertoggle
  autocmd!
  set number          " show line numbers
  autocmd BufEnter,FocusGained,InsertLeave,WinEnter * if &nu && mode() != "i" | set rnu   | endif
  autocmd BufLeave,FocusLost,InsertEnter,WinLeave   * if &nu                  | set nornu | endif
augroup END
