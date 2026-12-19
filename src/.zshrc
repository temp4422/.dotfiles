# Prompt
###############################################################################
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# Still need to wait for keybinds
#if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
#fi

# My custom prompt, interfere with "refined" oh-my-zsh theme!!! # Custom color codes curl -s https://gist.githubusercontent.com/HaleTom/89ffe32783f89f403bba96bd7bcd1263/raw/ | bash
#PROMPT=$'\n⚡ %F{blue}%~%f\n%F{magenta}❯%f '
#PROMPT=$'\n%F{cyan}%~%f\n%F{46}❯%f '

# Keyboard shortcuts
###############################################################################
bindkey -e # Use emacs keybindings even if our EDITOR is set to vi
# Set keybinds in widgets.zsh

#bindkey "^[[1;5D" backward-word #ctrl-left
#bindkey "^[[1;5C" forward-word #ctrl-right
#bindkey "^[[1~" beginning-of-line #home
#bindkey "^[[4~" end-of-line #end
#bindkey "^H" backward-kill-word # ctrl-backspace
#bindkey "^Z" undo # ctrl-z
#bindkey -s "^W" "^D" set in terminal!
#bindkey -s "^D" "^W" set in terminal!

# Set shell options
###############################################################################
# Disable ctrl+s and ctrl+q flow control
setopt noflowcontrol
#stty start undef
#stty stop undef

# Enable comments with '#'
setopt interactivecomments

# Disable Zsh partial-line '%' indicator (prevents stray '%' on terminal startup resize)
unsetopt prompt_sp

# Set language locale
export LANG=en_US.UTF-8

# Set environment variables
#export PATH=/home/user:/bin:/usr/bin:/usr/local/bin:${PATH}
#export SHELL=/usr/bin/zsh
export EDITOR=/usr/bin/vim # Could interfere tmux copy-mode
#export PAGER=/usr/bin/less
#export OPENER=/usr/bin/xdg-open

# Set history options
setopt histignorealldups inc_append_history
HISTSIZE=50000
SAVEHIST=50000
HISTFILE=~/.config/.zsh_history

# Use modern completion system, otherwise by default will be used old one
autoload -Uz compinit
# Cache compinit once per day (compile dump for fast loads)
() {
  setopt localoptions extendedglob
  local zcd=${ZDOTDIR:-$HOME}/.zcompdump
  local -a stale=(${zcd}(#qN.mh+24))
  if [[ ! -f $zcd ]] || (( $#stale )); then
    compinit -d "$zcd"
    touch "$zcd"
    zcompile "$zcd"
  else
    compinit -C -d "$zcd"
    [[ ! -f ${zcd}.zwc || $zcd -nt ${zcd}.zwc ]] && zcompile "$zcd"
  fi
}

# Chose completion options
zstyle ':completion:*' menu select
# Use colors: set variable and use in completion system https://linuxhint.com/ls_colors_bash/
LS_COLORS='di=94:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'
export LS_COLORS
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
# case insensitivity
zstyle ":completion:*" matcher-list 'm:{A-Zöäüa-zÖÄÜ}={a-zÖÄÜA-Zöäü}'
# Select menu with single Enter https://superuser.com/questions/1498187/zsh-select-menu-auto-completion-with-single-enter-return-press
zmodload -i zsh/complist
bindkey -M menuselect '^M' .accept-line

# Load Oh My Zsh "refined" theme, shift-select & ZLE keybinds and fzf widgets from widgets.zsh
##############################################################################
source $HOME/.dotfiles/src/widgets.zsh

# Aliases
###############################################################################
source $HOME/.dotfiles/src/.zsh_aliases

# Homebrew
# Set PATH, MANPATH, etc., for Homebrew.
# eval "$(/opt/homebrew/bin/brew shellenv)"
# Inline Homebrew environment variables
export HOMEBREW_PREFIX="/opt/homebrew"
export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
export HOMEBREW_REPOSITORY="/opt/homebrew"
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:"
export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"

# vim
export VIMINIT="source ~/.config/.vimrc"

# fzf
##############################################################################
# Init fzf
#/usr/share/doc/fzf/README.Debian enable fzf keybindings for Bash, https://raw.githubusercontent.com/mskar/setup/main/.zshrc
#source /usr/share/doc/fzf/examples/key-bindings.zsh
#source /usr/share/doc/fzf/examples/completion.zsh

# Set fzf env vars
# $FZF_TMUX_OPTS $FZF_CTRL_T_COMMAND $FZF_CTRL_T_OPTS $FZF_CTRL_R_OPTS $FZF_ALT_C_COMMAND $FZF_ALT_C_OPTS
export FZF_DEFAULT_OPTS='--ansi --height 80% --history-size=1000 --layout=reverse --border --bind "ctrl-c:execute-silent(echo {} | pbcopy)+abort"'

# fasd
###############################################################################
#Path to the fasd data file, default "$HOME/.fasd". #$_FASD_DATA
export _FASD_DATA=$HOME/.config/.fasd
#eval "$(fasd --init zsh-hook)" # minimal zsh setup
# Inlined output of `fasd --init zsh-hook` to avoid subprocess on startup
_fasd_preexec() {
  { fasd --proc $(fasd --sanitize "$2") } </dev/null >/dev/null 2>&1 &|
}
autoload -Uz add-zsh-hook
add-zsh-hook preexec _fasd_preexec
# eval "$(fasd --init auto)"
#bindkey '^k^i' fasd-complete # test autocomplete
# Cache fasd list on shell startup in background after 5 seconds
{ sleep 5; fasd -Rl > ~/.config/.fasd_cache; } </dev/null >/dev/null 2>&1 &| # Redirect stdio and disown so piped shells do not block for 5s and no job control messages appear

# zsh-autosuggestions
##############################################################################
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
source ~/.config/zsh-autosuggestions/zsh-autosuggestions.zsh

# tmux
##############################################################################
# Attach to an existing session if it exists, or create a new one if it does not.
#tmux new-session -As0

# Powerlevel10k
##############################################################################
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
#source ~/.config/powerlevel10k/powerlevel10k.zsh-theme
#[[ ! -f ~/.dotfiles/src/.p10k.zsh ]] || source ~/.dotfiles/src/.p10k.zsh

# tere
##############################################################################
tere() {
    # local result=$(command tere "$@")
    local result=$(command tere --map alt-s:Exit,ctrl-q:Exit --gap-search-anywhere "$@")
    [ -n "$result" ] && cd -- "$result" && clear && printf '\e[3J' && gls -Ah --color --group-directories-first
}
# bindkey -s '^[s' tere^M # Set keybind in iTerm cmd+shift+s -> alt+s

# broot
source /Users/user/.config/broot/launcher/bash/br
bindkey -s '^s' 'br --hidden --git-ignored --sort-by-type^M'

# midnight commander
alias mc="mc --nosubshell"

# nvm
##############################################################################
# Lazy load nvm for fast startup
export PATH=~/.nvm/versions/node/v26.13.0/bin:$PATH # Add default node to path
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" --no-use # Skip checking node version
# Manually load nvm for fast startup
# alias nvm="unalias nvm; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"; nvm $@" # Alais to load nvm manually. To use node, run "nvm".
# Load nvm. Comment this 2 lines and uncomment lazy load for faster startup
# export NVM_DIR="$([ -z "${XDG_CONFIG_HOME-}" ] && printf %s "${HOME}/.nvm" || printf %s "${kXDG_CONFIG_HOME}/nvm")"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # This loads nvm
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
# Run nvm on call
nvm() {
    source ~/.nvm/nvm.sh && nvm
}

# Show startup time. Profiling: 'zmodload zsh/zprof' 'zprof'
#time zsh -c exit #{ time zsh -c exit ; } 2> time.txt

# pnpm
# export PNPM_HOME="/home/user/.local/share/pnpm"
# export PATH="$PNPM_HOME:$PATH"

# LunarVim configs
# export PATH=/home/user/.local/bin:$PATH

# Sublime Text
# export EDITOR=subl

# lama
# lama() {
#     ~/dev/llama_linux_amd64
# }

# walk
# lk() {
#   cd "$(walk "$@")"
# }

# cdir installed with pip install cdir
# alias cdir='source cdir.sh'


# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
# bun completions (lazy-loaded on first `bun <Tab>`)
#[ -s "/Users/user/.bun/_bun" ] && source "/Users/user/.bun/_bun"
if [[ -s "$BUN_INSTALL/_bun" ]]; then
  _bun_lazy() {
    unfunction _bun_lazy
    source "$BUN_INSTALL/_bun"
    _bun "$@"
  }
  compdef _bun_lazy bun
fi

# Selenium testing
#export PATH=$PATH:/Users/user/dev/selenium-testing

# python
export PATH="/Library/Frameworks/Python.framework/Versions/3.12/bin:$PATH"

# deno
export PATH="/Users/user/.deno/bin:$PATH"
# . "/Users/user/.deno/env"
# Add deno completions to search path
# if [[ ":$FPATH:" != *":/Users/user/.zsh/completions:"* ]]; then export FPATH="/Users/user/.zsh/completions:$FPATH"; fi

# Docker
# # The following lines have been added by Docker Desktop to enable Docker CLI completions.
# fpath=(/Users/user/.docker/completions $fpath)
# autoload -Uz compinit
# compinit
# # End of Docker CLI completions

# WezTerm
export PATH="/Applications/WezTerm.app/Contents/MacOS:$PATH"

# Codex, Antigravity CLI
export PATH="/Users/user/.local/bin:$PATH"

# OpenCode
export PATH="/Users/user/.opencode/bin:$PATH"
