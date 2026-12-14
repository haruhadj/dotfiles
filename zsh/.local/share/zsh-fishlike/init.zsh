# Interactive Zsh settings. Keep plugins beside the installed link.
[[ -o interactive ]] || return 0

ZSH_FISHLIKE_DIR=$HOME/.local/share/zsh-fishlike
ZSH_FISHLIKE_PLUGINS=$ZSH_FISHLIKE_DIR/plugins

typeset -U path
path=("$HOME/.local/bin" $path)

# Must come first: with EDITOR=vim zsh starts in vi mode and would drop
# every binding made before this line.
bindkey -e

# --- Options ----------------------------------------------------------------
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt EXTENDED_GLOB INTERACTIVE_COMMENTS COMPLETE_IN_WORD ALWAYS_TO_END
unsetopt BEEP FLOW_CONTROL
WORDCHARS=${WORDCHARS//\//}   # Ctrl+W and Alt+Backspace stop at "/" like fish

# --- History: big, shared between terminals, no duplicates ------------------
HISTFILE=${HISTFILE:-$HOME/.zsh_history}
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY EXTENDED_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS HIST_FIND_NO_DUPS

# --- Completion -------------------------------------------------------------
fpath=("$ZSH_FISHLIKE_PLUGINS/zsh-completions/src" $fpath)

autoload -Uz compinit
ZSH_COMPDUMP=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump
mkdir -p "${ZSH_COMPDUMP:h}"
if [[ -n $ZSH_COMPDUMP(#qN.mh+24) ]]; then
  compinit -d "$ZSH_COMPDUMP"      # full rebuild and security check once a day
else
  compinit -C -d "$ZSH_COMPDUMP"   # fast path: trust the cached dump
fi
unset ZSH_COMPDUMP

if (( $+commands[dircolors] )) && [[ -z $LS_COLORS ]]; then
  eval "$(dircolors -b)"
fi

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
zstyle ':completion:*:git-checkout:*' sort false

# --- fzf: Ctrl+R history, Ctrl+T files, Alt+C directories, fuzzy Tab menu ---
if (( $+commands[fzf] )); then
  export FZF_DEFAULT_OPTS=${FZF_DEFAULT_OPTS:-"--height=40% --layout=reverse --border --info=inline"}
  if (( $+commands[fd] )); then
    export FZF_DEFAULT_COMMAND=${FZF_DEFAULT_COMMAND:-"fd --type f --hidden --follow --exclude .git"}
    export FZF_CTRL_T_COMMAND=${FZF_CTRL_T_COMMAND:-$FZF_DEFAULT_COMMAND}
    export FZF_ALT_C_COMMAND=${FZF_ALT_C_COMMAND:-"fd --type d --hidden --follow --exclude .git"}
  fi
  if (( $+commands[bat] )); then
    export FZF_CTRL_T_OPTS=${FZF_CTRL_T_OPTS:-"--preview 'bat --color=always --style=numbers --line-range=:200 {}'"}
  fi
  source <(fzf --zsh 2>/dev/null)

  # fzf-tab needs the native menu off, and must load before the plugins that
  # wrap widgets (autosuggestions, syntax highlighting).
  if [[ -r $ZSH_FISHLIKE_PLUGINS/fzf-tab/fzf-tab.plugin.zsh ]]; then
    zstyle ':completion:*' menu no
  else
    zstyle ':completion:*' menu select
  fi
  zstyle ':fzf-tab:*' switch-group '<' '>'
  if (( $+commands[eza] )); then
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
  else
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
  fi
  [[ -r $ZSH_FISHLIKE_PLUGINS/fzf-tab/fzf-tab.plugin.zsh ]] \
    && source "$ZSH_FISHLIKE_PLUGINS/fzf-tab/fzf-tab.plugin.zsh"
else
  zstyle ':completion:*' menu select
fi

# --- Smarter cd -------------------------------------------------------------
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# --- Prompt: starship if present, otherwise fish's "user@host ~/dir> " ------
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%F{green}%n%f@%m %F{cyan}%~%f%(!.#.>) '
fi

# --- Key bindings -----------------------------------------------------------
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line

fishlike-toggle-sudo() {
  [[ -z $BUFFER ]] && BUFFER=$history[$((HISTCMD - 1))]
  if [[ $BUFFER == sudo\ * ]]; then
    BUFFER=${BUFFER#sudo }
  else
    BUFFER="sudo $BUFFER"
  fi
  CURSOR=${#BUFFER}
}
zle -N fishlike-toggle-sudo

fishlike-bind() {
  local widget=$1 sequence
  shift
  for sequence in "$@"; do
    bindkey -- "$sequence" "$widget"
  done
}
fishlike-bind up-line-or-beginning-search   '^[[A' '^[OA'
fishlike-bind down-line-or-beginning-search '^[[B' '^[OB'
fishlike-bind beginning-of-line             '^[[H' '^[OH' '^[[1~'
fishlike-bind end-of-line                   '^[[F' '^[OF' '^[[4~'
fishlike-bind delete-char                   '^[[3~'
fishlike-bind forward-word                  '^[[1;5C' '^[[1;3C'
fishlike-bind backward-word                 '^[[1;5D' '^[[1;3D'
fishlike-bind edit-command-line            '^[e'
fishlike-bind fishlike-toggle-sudo          '^[s'
unfunction fishlike-bind

# --- Aliases and colours ----------------------------------------------------
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first'
  alias ll='eza -l --group-directories-first'
  alias la='eza -la --group-directories-first'
  alias lt='eza --tree --level=2'
else
  alias ls='ls --color=auto'
  alias ll='ls -lh'
  alias la='ls -lAh'
fi

export GROFF_NO_SGR=1
export LESS_TERMCAP_mb=$'\e[1;31m'
export LESS_TERMCAP_md=$'\e[1;36m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_so=$'\e[1;33;44m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;32m'
export LESS_TERMCAP_ue=$'\e[0m'

# --- Fish-style suggestions and highlighting --------------------------------
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
[[ -r $ZSH_FISHLIKE_PLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh ]] \
  && source "$ZSH_FISHLIKE_PLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Must stay last: it wraps every widget defined above.
[[ -r $ZSH_FISHLIKE_PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] \
  && source "$ZSH_FISHLIKE_PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
