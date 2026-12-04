# ==============================================================================
# Quiet Shell — Zsh Configuration (~/.zshrc)
# Synchronized with Multi-Theme Engine (`~/.config/zsh/theme.zsh` & `starship`)
# ==============================================================================

[[ $- != *i* ]] && return

export PATH="$HOME/.local/bin:$HOME/.gemini/antigravity-cli/bin:$PATH"
export EDITOR="${EDITOR:-nvim}"
export VISUAL="${VISUAL:-nvim}"

# ------------------------------------------------------------------------------
# 1. History & Shell Options
# ------------------------------------------------------------------------------
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# ------------------------------------------------------------------------------
# 2. Completion System (with daily cache for fast startup)
# ------------------------------------------------------------------------------
if [[ -d /usr/share/zsh/site-functions ]]; then
    fpath=(/usr/share/zsh/site-functions $fpath)
fi
if [[ -d /usr/share/zsh/plugins/zsh-completions ]]; then
    fpath=(/usr/share/zsh/plugins/zsh-completions $fpath)
fi

autoload -Uz compinit
zmodload zsh/complist
() {
    local -a zcd=(${HOME}/.zcompdump(N.mh+24))
    if (( ${#zcd} )) || [[ ! -f ${HOME}/.zcompdump ]]; then
        compinit
    else
        compinit -C
    fi
}

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ------------------------------------------------------------------------------
# 3. Keybindings
# ------------------------------------------------------------------------------
bindkey -e
bindkey '^[[3~' delete-char
bindkey '^[[H'  beginning-of-line
bindkey '^[[F'  end-of-line
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# ------------------------------------------------------------------------------
# 4. Load Quiet Shell Theme Variables (FZF_DEFAULT_OPTS, BAT_THEME, Autosuggest)
# ------------------------------------------------------------------------------
if [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/theme.zsh" ]]; then
    source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/theme.zsh"
fi

# ------------------------------------------------------------------------------
# 4.1. Git & Everyday Aliases (~/.config/zsh/git-alias.zsh)
# ------------------------------------------------------------------------------
if [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/git-alias.zsh" ]]; then
    source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/git-alias.zsh"
fi

# ------------------------------------------------------------------------------
# 5. Modern CLI Replacements (eza, bat, zoxide, fzf, fd, rg, yazi)
# ------------------------------------------------------------------------------

# 5.1. eza (Modern `ls` with icons & git status)
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons=auto --group-directories-first'
    alias l='eza -lh --icons=auto --group-directories-first'
    alias ll='eza -lah --icons=auto --group-directories-first --git'
    alias la='eza -a --icons=auto --group-directories-first'
    alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
    alias tree='eza --tree --icons=auto'
else
    alias ls='ls --color=auto --group-directories-first'
    alias ll='ls -lah --color=auto'
    alias la='ls -A --color=auto'
fi

# 5.2. bat (Modern `cat` with syntax highlighting & manpager)
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never --style=plain'
    alias catp='bat'
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
    export MANROFFOPT="-c"
fi

# 5.3. fd & ripgrep integration with fzf
if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi

if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh 2>/dev/null) || {
        [[ -f /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
        [[ -f /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
    }
    if command -v bat >/dev/null 2>&1; then
        export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
    fi
    if command -v eza >/dev/null 2>&1; then
        export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}'"
    fi
fi

# 5.4. zoxide (Smart `cd` jumper: `z <dir>` and `zi` interactive)
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
    alias cd='z'
    alias cdi='zi'
fi

# 5.5. yazi (Terminal file manager that changes directory on exit with `y`)
if command -v yazi >/dev/null 2>&1; then
    function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" ]] && [[ "$cwd" != "$PWD" ]]; then
            builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
    }
fi

# 5.6. Kitty terminal helpers (image viewer & terminfo-aware SSH)
if command -v kitty >/dev/null 2>&1; then
    alias icat='kitten icat'
    alias kssh='kitten ssh'
fi

# Useful everyday aliases
alias grep='grep --color=auto'
alias df='df -h'
alias free='free -m'
alias ..='cd ..'
alias ...='cd ../..'

# ------------------------------------------------------------------------------
# 6. Zsh Plugins (Arch / CachyOS `/usr/share/zsh/plugins/`)
# ------------------------------------------------------------------------------
if [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

if [[ -f /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
fi

# Syntax highlighting MUST be loaded last
if [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# ------------------------------------------------------------------------------
# 7. Starship Prompt
# ------------------------------------------------------------------------------
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
