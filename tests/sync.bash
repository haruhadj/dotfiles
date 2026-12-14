#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
trap 'find "$temp" -depth -delete' EXIT
export HOME="$temp" GIT_CONFIG_NOSYSTEM=1 XDG_CONFIG_HOME="$temp/.config"
mkdir "$temp/dotfiles"
cp -R install packages.bash sync sync-hooks nvim alacritty starship tmux bash zsh "$temp/dotfiles/"
cd "$temp/dotfiles"
git init -qb main
git config user.name Test
git config user.email test@example.invalid
git add .
git commit -qm baseline

blocked() {
  local before
  before=$(git rev-parse HEAD)
  if ./sync now; then echo 'Expected sync to stop' >&2; exit 1; fi
  [[ $(git rev-parse HEAD) == "$before" ]]
}

blocked
./install all
./sync now
[[ $(git rev-list --count HEAD) == 1 ]]
echo '# edit' >> "$HOME/.zshrc"
echo ' ' >> "$HOME/.config/nvim/lazy-lock.json"
echo '# edit' >> install
touch "$HOME/.config/nvim/new.lua"
mv "$HOME/.config/nvim/init.lua" "$temp/saved.lua"
./sync now
[[ $(git show --format= --name-only HEAD) == $'nvim/.config/nvim/lazy-lock.json\nzsh/.zshrc' ]]
[[ $(git log -1 --format=%s) == 'chore(dotfiles): update nvim, zsh' ]]
./sync now
[[ $(git rev-list --count HEAD) == 2 ]]
echo 'export EXAMPLE_API_KEY="dummy"' >> "$HOME/.zshrc"
blocked
git diff --cached --quiet
git restore zsh/.zshrc
echo '# edit' >> "$HOME/.bashrc"
git add install
blocked
[[ $(git diff --cached --name-only) == install ]]
git restore --staged install
git switch -qc other
blocked
git switch -q main
touch .git/MERGE_HEAD
blocked
unlink .git/MERGE_HEAD
exec 8>.git/dotfiles-sync.lock
flock 8
blocked
flock -u 8
unlink "$HOME/.bashrc"
./sync now
[[ $(git rev-list --count HEAD) == 2 ]]
echo 'Sync checks passed.'
