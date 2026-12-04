# ==============================================================================
# Quiet Shell — Zsh Theme Variables (~/.config/zsh/theme.zsh)
# Palette: Catppuccin Mocha (synchronized with dunst, alacritty, and i3)
# ==============================================================================

# FZF dark theme (Catppuccin Mocha) + clean bordered layout
export FZF_DEFAULT_OPTS="\
--height=60% \
--layout=reverse \
--border=rounded \
--info=inline-right \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a,border:#45475a"

# Bat dark theme (uses terminal ANSI Catppuccin Mocha palette from Alacritty)
export BAT_THEME="ansi"

# Zsh Autosuggestions subtle dim color (Catppuccin Overlay0)
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6c7086"

# Zsh History Substring Search highlight colors
export HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND="bg=#313244,fg=#a6e3a1,bold"
export HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND="bg=#313244,fg=#f38ba8,bold"

# Zsh Syntax Highlighting (Catppuccin Mocha)
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#f38ba8,bold'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#cba6f7'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[function]='fg=#89b4fa'
ZSH_HIGHLIGHT_STYLES[command]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#a6e3a1,underline'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[path]='fg=#89dceb,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#6c7086'

# Fallback prompt when starship is not yet installed (overridden by starship init)
if ! command -v starship >/dev/null 2>&1; then
    PROMPT='%F{blue}%~%f %(?.%F{magenta}❯%f.%F{red}❯%f) '
fi
