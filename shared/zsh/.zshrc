local config_dir=${${(%):-%N}:A:h}/.config/zsh

setopt typeset_silent

source "$config_dir/environment.zsh"
case $OSTYPE in
    darwin*) source "$config_dir/macos.zsh" ;;
    linux*)  source "$config_dir/linux.zsh" ;;
esac
source "$config_dir/aliases.zsh"
source "$config_dir/functions.zsh"

source "$config_dir/interactive.zsh"

[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
