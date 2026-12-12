typeset -U path fpath

export EDITOR=${EDITOR:-nvim}
export VISUAL=${VISUAL:-$EDITOR}
export BUN_INSTALL=${BUN_INSTALL:-$HOME/.bun}

path=("$HOME/.local/bin" "$BUN_INSTALL/bin" "$path[@]" "${GOBIN:-${GOPATH:-$HOME/go}/bin}")
