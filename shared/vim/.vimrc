let mapleader = " "
set number
set relativenumber
set spell
set spelloptions=camel
set mouse=a
set showmode
set clipboard=unnamedplus
set nobreakindent
set tabstop=4
set softtabstop=4
set shiftwidth=4
set expandtab
set noswapfile
set nobackup
set ignorecase
set smartcase
set updatetime=50
set timeoutlen=200
set splitright
set splitbelow
set colorcolumn=120
set scrolloff=10
set nohlsearch
set incsearch
set termguicolors
let g:netrw_liststyle = 3
set isfname+=@-@
set pumheight=8
set cursorline
set cursorlineopt=number

nnoremap <Esc> :nohlsearch<CR>
nnoremap <C-c> :nohlsearch<CR>

nnoremap <leader>; :

nnoremap <C-d> <C-d>zz
vnoremap <C-d> <C-d>zz

nnoremap n nzzzv
nnoremap N Nzzzv

vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv
nnoremap J mzJ`z

let &t_SI = "\e[6 q"
let &t_EI = "\e[2 q"

if !empty(globpath(&runtimepath, "autoload/plug.vim"))
  call plug#begin()
  Plug 'tpope/vim-commentary'
  Plug 'christoomey/vim-tmux-navigator'
  Plug 'scrooloose/nerdtree'
  call plug#end()
  nnoremap <leader>e :NERDTreeToggle<CR>
endif

colorscheme desert
