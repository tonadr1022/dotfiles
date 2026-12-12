# Homebrew can also be installed under /usr/local on Intel Macs.
local brew
if [[ -z $HOMEBREW_PREFIX ]]; then
    for brew in ${commands[brew]:-} /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [[ -x $brew ]]; then
            eval "$("$brew" shellenv)"
            break
        fi
    done
fi

if [[ -n $HOMEBREW_PREFIX && -d $HOMEBREW_PREFIX/opt/llvm/bin ]]; then
    path=("$HOMEBREW_PREFIX/opt/llvm/bin" "$path[@]")
fi

alias ls='ls -G'

startruby() {
    local chruby_dir=${HOMEBREW_PREFIX:-$(brew --prefix)}/opt/chruby/share/chruby
    [[ -r $chruby_dir/chruby.sh ]] || return 1
    source "$chruby_dir/chruby.sh"
    source "$chruby_dir/auto.sh"
}

addfloating() {
    yabai-float-app "$@"
}
