#!/bin/bash
# Linux (Raspberry Pi OS / Debian) 用のセットアップ。setup.sh の Linux 版。
# macOS 専用のもの (aerospace / yabai / skhd) は除き、代わりに sway の設定をリンクする。
#
#   ./setup-linux.sh          ~ にリンクを作る
#   ./setup-linux.sh --apt    先に必要なパッケージを apt で入れてからリンクを作る
#
# 何度実行しても同じ結果になる (既に正しいリンクがあれば何もしない)。

set -e
cd "$(dirname "$(readlink -f "$0")")"

if [ "$1" = "--apt" ]; then
    sudo apt-get update
    sudo apt-get install -y sway swaybg wofi jq zsh neovim wl-clipboard fzf ripgrep
fi

# "リポジトリ内のパス:~ からのパス"。同じなら片方だけ書く。
dotfiles=(
    ".tmux.conf"
    "ide" "ide2" "ide3"
    ".ctags"
    ".config/sheldon/plugins.toml"
    ".config/git/config" ".config/git/ignore"
    ".vimrc"
    ".config/nvim/init.vim"
    ".config/nvim/tomls/dein.toml"
    ".config/nvim/tomls/dein_lazy.toml"
    ".config/nvim/plugins/LanguageClient-neovim.rc.vim"
    ".config/nvim/plugins/syntastic.rc.vim"
    ".config/nvim/plugins/vim-prettier.rc.vim"
    ".config/nvim/plugins/vim-pug-complete.rc.vim"
    ".config/nvim/plugins/vim-vue.rc.vim"
    ".config/nvim/plugins/syntastic-local-eslint.rc.vim"
    ".config/sway/config"
    ".config/sway/flatten.sh"
    ".config/sway/layout-2x2.sh"
    ".config/sway/zen.sh"
    ".config/sway/join-with.sh"
    "zsh/.zshrc:.zshrc"
)

for entry in "${dotfiles[@]}"; do
    src="$PWD/${entry%%:*}"
    f="${entry##*:}"
    dest="$HOME/$f"

    if [ ! -e "$src" ]; then
        echo "skip   $f (リポジトリに無い)"
        continue
    fi
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        echo "ok     $f"
        continue
    fi

    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        echo "backup $f -> ./old/$f"
        mkdir -p "./old/$(dirname "$f")"
        mv "$dest" "./old/$f"
    fi
    ln -s "$src" "$dest"
    echo "link   $f"
done
