#!/bin/bash
# Linux (Raspberry Pi OS / Debian) 用のセットアップ。setup.sh の Linux 版。
# macOS 専用のもの (aerospace / yabai / skhd) は除き、代わりに sway の設定をリンクする。
#
#   ./setup-linux.sh            ~ にリンクを作る
#   ./setup-linux.sh --apt      先に必要なパッケージを apt で入れる
#   ./setup-linux.sh --tools    apt に無い / 古いもの (sheldon, neovim, dein.vim) を ~/.local に入れる
#   ./setup-linux.sh --vnc      sway の中で動かす wayvnc の設定と鍵を ~/.config/wayvnc に作る
#
# オプションは複数同時に指定できる。何度実行しても同じ結果になる。

set -e
cd "$(dirname "$(readlink -f "$0")")"

SHELDON_VERSION=0.8.5
NVIM_VERSION=v0.12.6
# wayvnc が使うキー配列。VNC でつなぐ側 (Mac) のキーボードに合わせる。
VNC_KBD=${VNC_KBD:-us}

install_apt() {
    sudo apt-get update
    sudo apt-get install -y sway swaybg wofi jq zsh wl-clipboard fzf ripgrep wayvnc grim
}

# GitHub の公式リリースからビルド済みバイナリを取ってきて ~/.local に入れる
install_tools() {
    local sheldon_arch nvim_arch tmp
    case "$(uname -m)" in
        aarch64) sheldon_arch=aarch64-unknown-linux-musl; nvim_arch=arm64 ;;
        x86_64)  sheldon_arch=x86_64-unknown-linux-musl;  nvim_arch=x86_64 ;;
        *) echo "未対応のアーキテクチャ: $(uname -m)" >&2; return 1 ;;
    esac
    mkdir -p "$HOME/.local/bin"

    if [ "$("$HOME/.local/bin/sheldon" --version 2>/dev/null | awk 'NR==1 {print $2}')" != "$SHELDON_VERSION" ]; then
        tmp=$(mktemp -d)
        curl -fL -o "$tmp/sheldon.tar.gz" \
            "https://github.com/rossmacarthur/sheldon/releases/download/$SHELDON_VERSION/sheldon-$SHELDON_VERSION-$sheldon_arch.tar.gz"
        tar xzf "$tmp/sheldon.tar.gz" -C "$tmp"
        install -m 755 "$tmp/sheldon" "$HOME/.local/bin/sheldon"
        rm -rf "$tmp"
    fi
    echo "sheldon: $("$HOME/.local/bin/sheldon" --version | head -1)"

    if [ "$("$HOME/.local/bin/nvim" --version 2>/dev/null | awk 'NR==1 {print $2}')" != "$NVIM_VERSION" ]; then
        tmp=$(mktemp -d)
        curl -fL -o "$tmp/nvim.tar.gz" \
            "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-$nvim_arch.tar.gz"
        tar xzf "$tmp/nvim.tar.gz" -C "$tmp"
        rm -rf "$HOME/.local/nvim-linux-$nvim_arch"
        mv "$tmp/nvim-linux-$nvim_arch" "$HOME/.local/"
        rm -rf "$tmp"
        ln -sfn "$HOME/.local/nvim-linux-$nvim_arch/bin/nvim" "$HOME/.local/bin/nvim"
        # git の core.editor = vim などからも同じ nvim が起動するように
        ln -sfn "$HOME/.local/bin/nvim" "$HOME/.local/bin/vim"
    fi
    echo "nvim: $("$HOME/.local/bin/nvim" --version | head -1)"

    # init.vim が runtimepath に入れている場所に dein.vim を置く (プラグイン本体は nvim の初回起動時に入る)
    local dein="$HOME/.cache/dein/repos/github.com/Shougo/dein.vim"
    if [ ! -d "$dein" ]; then
        git clone --depth 1 https://github.com/Shougo/dein.vim "$dein"
    fi
    echo "dein: $dein"
}

# sway の中で動かす wayvnc の設定。127.0.0.1 だけで待ち受けるので、外からは
#   ssh -L 5901:localhost:5900 <host>
# で SSH トンネルを張り、手元の VNC ビューアで localhost:5901 につなぐ。
# 認証はこのマシンのユーザー名とパスワード (PAM)。
setup_vnc() {
    local dir="$HOME/.config/wayvnc"
    mkdir -p "$dir"
    chmod 700 "$dir"
    if [ ! -f "$dir/tls_key.pem" ]; then
        openssl req -x509 -newkey rsa:4096 -sha256 -days 3650 -nodes \
            -keyout "$dir/tls_key.pem" -out "$dir/tls_cert.pem" -subj "/CN=$(hostname)" 2>/dev/null
    fi
    if [ ! -f "$dir/rsa_key.pem" ]; then
        ssh-keygen -q -m pem -t rsa -N "" -f "$dir/rsa_key.pem"
    fi
    chmod 600 "$dir"/*_key.pem
    cat > "$dir/config" <<EOF
address=127.0.0.1
port=5900
enable_auth=true
enable_pam=true
relax_encryption=true
private_key_file=$dir/tls_key.pem
certificate_file=$dir/tls_cert.pem
rsa_private_key_file=$dir/rsa_key.pem
xkb_layout=$VNC_KBD
EOF
    echo "wayvnc: $dir/config"
}

for opt in "$@"; do
    case "$opt" in
        --apt)   install_apt ;;
        --tools) install_tools ;;
        --vnc)   setup_vnc ;;
        *) echo "unknown option: $opt" >&2; exit 1 ;;
    esac
done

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
