" :! / :terminal / vim-lsp の起動に使うシェル。zsh の場所は Mac (/bin/zsh) と Linux (/usr/bin/zsh) で違うので PATH から探す
" (set shell="..." と書くと " 以降がコメント扱いになり shell が空になってしまう)
if executable('zsh')
  let &shell = exepath('zsh')
endif

" Ward off unexpected things that your distro might have made, as
" well as sanely reset options when re-sourcing .vimrc
set nocompatible

" Set dein base path (required)
" let s:dein_base = '~/.casche/dein/'

" Set dein source path (required)
" let s:dein_src = '~/.cache/dein/repos/github.com/Shougo/dein.vim'

" Set dein runtime path (required)
" execute 'set runtimepath+=' .. s:dein_src
execute 'set runtimepath+=~/.cache/dein/repos/github.com/Shougo/dein.vim'

" dein Scripts ===================================================
set runtimepath+=~/.cache/dein/repos/github.com/Shougo/dein.vim
if dein#load_state('~/.cache/dein')
  " Your plugins go here:
  call dein#begin('~/.cache/dein')
  call dein#add('~/.cache/dein/repos/github.com/Shougo/dein.vim')
  call dein#load_toml('~/.config/nvim/tomls/dein.toml', {'lazy': 0})
  call dein#load_toml('~/.config/nvim/tomls/dein_lazy.toml', {'lazy': 1})

  echo "ToDoをメモろう"
  if dein#check_install()
    call dein#install()
  endif

  " Finish dein initialization (required)
  call dein#end()
  call dein#save_state()
endif

" Attempt to determine the type of a file based on its name and possibly its
" contents. Use this to allow intelligent auto-indenting for each filetype,
" and for plugins that are filetype specific.
" filetype indent plugin on

" Enable syntax highlighting
if has('syntax')
  syntax on
endif

" Uncomment if you want to install not-installed plugins on startup.
if dein#check_install()
    call dein#install()
endif

filetype plugin indent on
syntax enable

"======== view ========
set number "行番号を表示する
set title "編集中のファイル名を表示
set showmatch "括弧入力時の対応する括弧を表示
set shiftwidth=4 "自動インデントをスペース4つ
set smartindent "オートインデント
set laststatus=2 "スーテータスバー(2=常に表示, 1=ウィンドウ数が2以上なら, 0表示しない)
set softtabstop=2 "連続した空白に対してタブキーやバックスペースキーでカーソルが動く幅
" set cursorline "カーソルがある行を強調
set list listchars=tab:\▸\- "タブを表示
set expandtab "tabの代わりに空白を入れる
set mouse=a "マウスでの移動
set mouse=nic
let mapleader = ' ' "Leaderキーをスペースに設定
syntax on "シンタクス
inoremap <silent> jj <ESC> "jj=>ESC
cnoremap jj <C-c> "jj => コマンドラインモード終了
" noremap <C-j> <ESC>


"" プラグインnanotech/jellybeans.vimの設定. 背景色を透過させる
"" colorscheme desertはhookですることでoverriteを成功させている
highlight Normal ctermbg=NONE guibg=NONE
highlight NonText ctermbg=NONE guibg=NONE
highlight LineNr ctermbg=NONE guibg=NONE
highlight Folded ctermbg=NONE guibg=NONE
highlight EndOfBuffer ctermbg=NONE guibg=NONE
let g:jellybeans_overrides = {
  \ 'background': { 'ctermbg': 'none', '256ctermbg': 'none' },
  \ }
if has('termguicolors') && &termguicolors
    let g:jellybeans_overrides['background']['guibg'] = 'none'
endif


"======== git ========
highlight GitGutterAdd ctermfg=blue ctermbg=brown
set signcolumn=yes

"======== 検索 ========
set ignorecase "大文字/小文字の区別なく検索する
set smartcase "検索文字列に大文字が含まれている場合は区別して検索する
set wrapscan
set hlsearch "検索にマッチした部分をハイライト set incsearch "検索文字を入力中もハイライトされる
nnoremap <F3> :noh<CR> "F3を押すとハイライトが消える


"======== files ========
set nobackup
set noswapfile
set autoread
set hidden
set showcmd "コマンドを最下部に表示


"======== 補完 ========
"コマンドをlist表示かつTabで次の候補を選択
set wildmenu
""最後のカーソル位置を復元する
if has("autocmd")
    autocmd BufReadPost *
    \ if line("'\"") > 0 && line ("'\"") <= line("$") |
    \   exe "normal! g'\"" |
    \ endif
endif

" autocmd FileType php setlocal omnifunc=phpactor#Complete

"自動閉じカッコ
imap { {}<LEFT>
imap [ []<LEFT>
imap ( ()<LEFT>

"==================================
" LSP Settings
"===================================
nnoremap <Leader>li :LspManageServers<CR> " 「Space l i」を順番に押すと、インストール可能なLSP一覧が出ます。インストールもここでできます
nnoremap <Leader>LI :LspInstallServer<CR>
nnoremap <Leader>ls :LspStatus<CR>
nnoremap <Leader>lh :LspHover<CR>" 「Space l h」を順番に押すと、カーソル下の関数などの宣言を参照できます
nnoremap ck :LspHover<CR>" 「Space l h」を順番に押すと、カーソル下の関数などの宣言を参照できます
nnoremap ]d :LspNextDiagnostic<CR>
nnoremap [d :LspPreviousDiagnostic<CR> " 「[ e」を順番に押すと、LSPが検出した前のエラーにジャンプします
nnoremap ]e :LspNextError<CR>
nnoremap [e :LspPreviousError<CR> " 「] e」を順番に押すと、LSPが検出した次のエラーにジャンプします
nnoremap <C-]> :LspDefinition<CR>" 「Ctrl+]」を同時に押すと、カーソル下の関数の宣言箇所へジャンプできます
nnoremap fm :LspDocumentFormat<CR> "ファイル全体をフォーマット
nnoremap gd :LspDefinition<CR>
nnoremap <C-k> :LspPeekDefinition<CR>:sleep 30m<CR>:wincmd w<CR> "Definitionを表示

function! CloseFloatingIfAny()
  let winid = win_getid()
  if nvim_win_get_config(winid)['relative'] != ''
    call nvim_win_close(winid, v:true)
  endif
endfunction
nnoremap <C-q> :call CloseFloatingIfAny()<CR> "Definitionを表示中のfloating windowを閉じる

set winblend=10
let g:lsp_diagnostics_float_delay = 0
let g:lsp_preview_max_width = 80
let g:lsp_preview_max_heignth = 80
let g:lsp_diagnostics_float_delay = 100
let g:lsp_signs_enabled = 1
let g:lsp_diagnostics_echo_cursor = 1

let g:lsp_signs_error = {'text': '✗'}
let g:lsp_signs_warning = {'text': '‼'}
let g:lsp_signs_hint = {'text': 'h'}

"======== その他 ========
set ttimeoutlen=50 "escapeを早く動作させる
set showmatch "閉じカッコ入力時、対応する過去に一瞬移動
" nmap <C-h> <Plug>AirlineSelectPrevTab "タブ移動のショートカット
" nmap <C-l> <Plug>AirlineSelectNextTab "タブ移動のショートカット
nnoremap <C-h> :bprev<CR>   " タブ移動用
nnoremap <C-l> :bnext<CR>
nnoremap <Leader>1 :tabprevious<CR>
nnoremap <Leader>2 :tabnext<CR>

" map <C-n> :NERDTreeToggle<CR>
" let NERDTreeShowHidden = 1

set clipboard+=unnamed "クリップボード使う
set ttimeoutlen=50 "モード切り替えを早く?
set showcmd "ステータスラインにコマンドを表示
set encoding=utf8
set backspace=indent,eol,start

let g:coc_node_path = '~/.nodebrew/current/bin/nnnode'
"" let g:coc_node_path = '~/.nvm/versions/node/v14.17.0/bin/node'

" vimgrep /{検索パターン}/g {検索対象ファイル} | cwindow 
nnoremap fg :Ag<CR>
nnoremap fp :FZF<CR>

set wildmenu
set wildmode=full
" autocmd BufWritePre <buffer> LspDocumentFormatSync "保存時にフォーマット

"======== markdown ========
" Space m p: 右に分割して glow で整形表示する (未保存の内容も反映。押し直すと更新、q で閉じる)
" 'shell' に頼らないよう jobstart にリストで渡している
function! s:GlowPreview() abort
  if !executable('glow')
    echoerr 'glow が見つかりません (brew install glow)'
    return
  endif
  if exists('t:glow_win') && win_id2win(t:glow_win) > 0
    call nvim_win_close(t:glow_win, v:true)
  endif
  let l:src = win_getid()
  let l:tmp = tempname() . '.md'
  call writefile(getline(1, '$'), l:tmp)
  rightbelow vnew
  setlocal nonumber norelativenumber signcolumn=no bufhidden=wipe
  let t:glow_win = win_getid()
  call jobstart(['glow', '-s', 'dark', '-w', string(winwidth(0) - 2), l:tmp],
        \ {'term': v:true, 'on_exit': {-> delete(l:tmp)}})
  nnoremap <buffer> <silent> q :close<CR>
  call win_gotoid(l:src)
endfunction
augroup markdown_preview
  autocmd!
  autocmd FileType markdown nnoremap <buffer> <silent> <Leader>mp :call <SID>GlowPreview()<CR>
augroup END
