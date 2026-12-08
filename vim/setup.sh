#! /bin/bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null && pwd)"
source "$DIR/../lib.sh"

require_git

# Vundle goes first: .vimrc errors out without it
VUNDLE=~/.vim/bundle/Vundle.vim
mkdir -p ~/.vim/bundle
if [ -f "$VUNDLE/autoload/vundle.vim" ]; then
    info "Vundle is already installed"
else
    git clone https://github.com/VundleVim/Vundle.vim.git "$VUNDLE"
fi

link "$DIR/.vim/colors" ~/.vim/colors
link "$DIR/.vimrc" ~/.vimrc

if ! have vim; then
    warn "vim is not installed; once it is, open it and type :PluginInstall"
elif [ -t 0 ] && [ -t 1 ]; then
    echo "Type :PluginInstall when vim is opened (press Enter to continue)"
    read -r
    vim
else
    info "Open vim and type :PluginInstall to finish"
fi
