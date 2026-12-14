# Shared by install and sync.
packages=(nvim zsh tmux starship alacritty bash)
linked() {
  [[ -L $HOME/${1#*/} && $HOME/${1#*/} -ef $repo/$1 ]]
}

collect_targets() {
  local package
  targets=()
  for package in "$@"; do
    case "$package" in
      nvim|alacritty) targets+=("$package/.config/$package") ;;
      zsh) targets+=(zsh/.zshrc zsh/.zprofile zsh/.zshenv zsh/.local/share/zsh-fishlike/init.zsh) ;;
      tmux) targets+=(tmux/.tmux.conf) ;;
      starship) targets+=(starship/.config/starship.toml) ;;
      bash) targets+=(bash/.bashrc bash/.profile) ;;
      *) printf 'Unknown package: %s\n' "$package" >&2; usage >&2; exit 2 ;;
    esac
  done
}
