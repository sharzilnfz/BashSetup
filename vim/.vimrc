" ============================================
" VIM CONFIG WITH DRACULA THEME
" ============================================

" --- Basic Settings ---
set nocompatible
set number
set cursorline
set laststatus=2
set wildmenu
set showmatch
set hlsearch
set incsearch
set ignorecase
set smartcase
set backspace=indent,eol,start
set clipboard=unnamed

" --- Indentation ---
set expandtab
set shiftwidth=4
set softtabstop=4
set smartindent

" --- Visual ---
set termguicolors
set background=dark
set scrolloff=5

" --- Performance ---
set lazyredraw
set noswapfile

" ============================================
" PLUGINS (vim-plug)
" ============================================

call plug#begin('~/.vim/plugged')

" --- Dracula Theme ---
Plug 'dracula/vim', { 'as': 'dracula' }

" --- UI ---
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'preservim/nerdtree'

" --- Tools ---
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'junegunn/fzf.vim'
Plug 'airblade/vim-gitgutter'

call plug#end()

" ============================================
" THEME CONFIGURATION
" ============================================

" Enable Dracula (must be after plug#end)
syntax enable
colorscheme dracula

" Airline with Dracula theme
let g:airline_theme='dracula'
let g:airline_powerline_fonts = 1

" ============================================
" KEY SHORTCUTS
" ============================================

let mapleader = ' '

nnoremap <leader>n :NERDTreeToggle<CR>
nnoremap <leader>f :Files<CR>
nnoremap <leader>h :nohlsearch<CR>

nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
