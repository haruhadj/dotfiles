# Add deno completions to search path
if [[ ":$FPATH:" != *":$HOME/.zsh/completions:"* ]]; then export FPATH="$HOME/.zsh/completions:$FPATH"; fi
typeset -U path
path=("$HOME/.local/bin" $path)
if [[ -r "$HOME/.local/share/zsh-fishlike/init.zsh" ]]; then
  source "$HOME/.local/share/zsh-fishlike/init.zsh"
elif (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# auto-tmux
#if command -v tmux >/dev/null 2>&1 && [[ -z ${TMUX:-} && -o interactive ]]; then
#  exec tmux new-session -A -s default
#fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# fnm (Zsh-specific initialization)
FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  if (( $+commands[fnm] )); then eval "$(fnm env --shell zsh)"; fi
fi

# Optional: Add any custom standard aliases you miss from bash below
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

export ANDROID_HOME="$HOME/android-sdk"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
export PATH="$HOME/bin:$PATH"
export VSCODE_PORTABLE_PASSWORD_STORE=kwallet5
if [ -r "$HOME/.deno/env" ]; then . "$HOME/.deno/env"; fi

unset zle_bracketed_paste
if (( $+commands[eza] )); then alias ls='eza --icons=auto'; fi

# Supabase CLI
export PATH="$HOME/.supabase/bin:$PATH"
