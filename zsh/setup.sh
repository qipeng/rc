#! /bin/bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null && pwd)"
source "$DIR/../lib.sh"

require zsh curl
require_git

# Must match the path in .zshrc
export ZSH=~/.oh-my-zsh
PLUGINS="${ZSH_CUSTOM:-$ZSH/custom}/plugins"
THEME="$ZSH/themes/xxf.zsh-theme"

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
    info "oh-my-zsh is already installed"
else
    # Download separately so that a failed download stops the script.
    # --unattended: don't start a new zsh, which would block the steps below
    # --keep-zshrc: leave any existing .zshrc for link to back up
    installer="$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    sh -c "$installer" "" --unattended --keep-zshrc
fi

if [ -s "$THEME" ]; then
    info "xxf theme is already installed"
else
    # Download to a temporary name so a failure can't leave a broken theme
    curl -fsSL https://raw.githubusercontent.com/xfanwu/oh-my-zsh-custom-xxf/master/themes/xxf.zsh-theme -o "$THEME.tmp"
    mv "$THEME.tmp" "$THEME"
fi

if [ -f "$PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
    info "zsh-syntax-highlighting is already installed"
else
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$PLUGINS/zsh-syntax-highlighting"
fi

link "$DIR/.zshrc" ~/.zshrc

ZSH_BIN="$(command -v zsh)"
MARKER="# rc/zsh/setup.sh: switch to zsh"
case "${SHELL:-}" in
    */zsh)
        info "Login shell is already zsh"
        ;;
    *)
        if have chsh && chsh -s "$ZSH_BIN"; then
            info "Login shell changed to $ZSH_BIN"
        elif grep -qsF "$MARKER" ~/.bashrc; then
            info "$HOME/.bashrc already switches to zsh"
        else
            warn "couldn't change the login shell; switching to zsh from ~/.bashrc instead"
            # Interactive bash only: otherwise this breaks scp/rsync, and loops
            # forever if zsh ends up sourcing .bashrc (.zshrc reads .bash_profile)
            cat >> ~/.bashrc <<RC

$MARKER
if [ -n "\${BASH_VERSION:-}" ] && [ -t 0 ] && [ -x "$ZSH_BIN" ]; then
    case \$- in
        *i*) export SHELL="$ZSH_BIN"; exec "$ZSH_BIN" -l ;;
    esac
fi
RC
        fi
        ;;
esac

info "Done. Open a new terminal to use the new setup"
