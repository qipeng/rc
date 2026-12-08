# Helpers shared by the */setup.sh scripts. Source this; don't run it.

info() { echo "==> $*"; }
warn() { echo "warning: $*" >&2; }
die()  { echo "error: $*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

require() {
    local cmd
    for cmd in "$@"; do
        have "$cmd" || die "'$cmd' is required but not installed"
    done
}

# On a fresh Mac, /usr/bin/git exists but is only a stub until the Xcode
# command line tools are installed, so check that it actually runs.
require_git() {
    git --version >/dev/null 2>&1 ||
        die "git isn't working. On macOS run 'xcode-select --install', then re-run this script"
}

# link SRC DEST: symlink DEST to SRC, moving anything already at DEST aside.
# Does nothing if DEST already resolves to SRC.
link() {
    local src=$1 dest=$2 backup
    [ -e "$src" ] || die "$src does not exist"
    if [ "$dest" -ef "$src" ]; then
        info "$dest is already linked"
        return
    fi
    # -L also catches dangling symlinks, which -e reports as missing
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        backup="$dest.backup.$(date +%Y%m%d-%H%M%S)"
        mv "$dest" "$backup"
        info "Moved existing $dest to $backup"
    fi
    ln -s "$src" "$dest"
    info "Linked $dest -> $src"
}
