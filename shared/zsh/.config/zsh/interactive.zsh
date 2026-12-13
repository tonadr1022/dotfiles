HISTFILE=${HISTFILE:-$HOME/.zsh_history}
HISTSIZE=10000
SAVEHIST=10000
setopt share_history hist_ignore_all_dups hist_reduce_blanks
setopt auto_menu complete_in_word always_to_end

local cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
mkdir -p -- "$cache_dir"
autoload -Uz compinit
compinit -d "$cache_dir/zcompdump-$ZSH_VERSION"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
[[ -n $LS_COLORS ]] && zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

[[ -r $BUN_INSTALL/_bun ]] && source "$BUN_INSTALL/_bun"

if [[ -o zle && -t 0 && -t 1 ]] && (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS=${FZF_DEFAULT_OPTS:---ansi --height=40%}
    local fzf_init fzf_script
    if fzf_init=$(fzf --zsh 2>/dev/null) && [[ -n $fzf_init ]]; then
        source <(print -r -- "$fzf_init")
    elif [[ -r ~/.fzf.zsh ]]; then
        source ~/.fzf.zsh
    else
        for fzf_script in /usr/share/doc/fzf/examples/{completion,key-bindings}.zsh; do
            [[ -r $fzf_script ]] && source "$fzf_script"
        done
    fi
fi

autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats '%b '
setopt prompt_subst
PROMPT='%F{cyan}%2/ %F{red}${vcs_info_msg_0_}%F{green}>%f '

bindkey '^N' forward-word
if (( $+commands[tmux-sessionizer.sh] || $+commands[tmux-sessionizer] )); then
    _tmux_sessionizer() {
        # Let the shell give tmux the terminal after ZLE returns.
        zle push-line
        if (( $+commands[tmux-sessionizer.sh] )); then
            BUFFER=tmux-sessionizer.sh
        else
            BUFFER=tmux-sessionizer
        fi
        zle accept-line
    }
    zle -N _tmux_sessionizer
    bindkey '^F' _tmux_sessionizer
fi

# Load syntax highlighting after other plugins and widget definitions.
local plugin plugin_dir
for plugin in zsh-autosuggestions zsh-history-substring-search zsh-syntax-highlighting; do
    for plugin_dir in "${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins" \
        "${HOMEBREW_PREFIX:-/usr}/share" /usr/share/zsh/plugins; do
        if [[ -r $plugin_dir/$plugin/$plugin.zsh ]]; then
            source "$plugin_dir/$plugin/$plugin.zsh"
            break
        fi
    done
done

if (( ${+widgets[autosuggest-accept]} )); then
    bindkey '^ ' autosuggest-accept
fi
if (( ${+widgets[history-substring-search-up]} )); then
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
fi
