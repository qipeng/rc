#! /bin/bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null && pwd)"
source "$DIR/../lib.sh"

have tmux || warn "tmux is not installed; linking its config anyway"
link "$DIR/.tmux.conf" ~/.tmux.conf
