set viminfofile=~/.config/.viminfo
syntax on
set number
set showcmd
set showmatch
set tabstop=2
set incsearch
set hlsearch
set laststatus=2 "always display status line
set statusline=%#PmenuSel#%F\ %=\ %p%%\ %l:%c
set mouse=a
set timeoutlen=10
set ttimeoutlen=10 "wait up to 10ms after Esc for special key

"keep last edit place
au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif


"Remap keys: n(normal-mode) i(insert-mode) v(visual-mode) nore(non-recursive) map(mapping)
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"search in 3 modes
"nnoremap <c-f> /
"inoremap <c-f> <Esc>/
"vnoremap <c-f> <Esc>/

"save
"normal mode: save
"nnoremap <c-s> :w<CR>
"insert mode: escape to normal and save
"inoremap <c-s> <Esc>:w<CR>
"visual mode: escape to normal and save
"vnoremap <c-s> <Esc>:w<CR>

"undo
"nnoremap <c-z> u
"inoremap <c-z> <Esc>ui
"vnoremap <c-z> u

"redo
"nnoremap <c-y> <c-r>
"inoremap <c-y> <Esc><c-r>i
"vnoremap <c-y> <c-r>

"cut
"nnoremap <c-x> dd
"inoremap <c-x> <Esc>ui
"vnoremap <c-x> d

"copy
"nnoremap <c-c> yy
"inoremap <c-c> <Esc>
"vnoremap <c-c> y

"paste
"nnoremap <c-v> p
"inoremap <c-v> <Esc>pi
"vnoremap <c-v> p