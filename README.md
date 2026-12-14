# My dotfiles

Six packages for Linux with Bash and GNU coreutils. Keep this checkout in place after installing. The installer links your home files to it, so edits are visible in Git.

## Quick Start

With Git installed, run these commands as your regular user to open the interactive installer. If you already cloned the repository, skip the first line.

```bash
git clone https://github.com/haruhadj/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install
```

To skip the menu, run one of these commands from `~/dotfiles` instead of `./install`.

```bash
./install all
./install nvim
./install zsh starship tmux
```

The menu starts with nothing selected. Use **↑/↓** or **k/j** to move, **Space** to toggle, **A** to select or clear all, and **Enter** to review. Press **Q** to quit or **Ctrl+C** to cancel before installing. Confirm with Enter or Y. Installed and partially linked packages are marked automatically. Set `NO_COLOR=1` to disable colors.

With arguments, the installer runs without a prompt. For scripts or redirected input, specify packages or `all`. Use `./install --help` to list packages. The installer only links configs. It does not download dependencies, change your login shell, or start applications. Restart the affected apps after installing.

| Package | Managed paths under home | Setup |
| --- | --- | --- |
| nvim | .config/nvim/ | Use a recent Neovim with Git, a C compiler, tree-sitter CLI, ripgrep and fd. Launch nvim online for the first LazyVim sync. Keep lazy-lock.json tracked. |
| zsh | .zshrc, .zprofile, .zshenv, .local/share/zsh-fishlike/init.zsh | See below. Deno, fnm and Cargo are optional. |
| tmux | .tmux.conf | Install tmux, fzf and TPM as described below. |
| starship | .config/starship.toml | Install the Starship binary. The Zsh package starts it when available. |
| alacritty | .config/alacritty/ | Install Alacritty and FiraCode Nerd Font. Catppuccin Mocha is included. |
| bash | .bashrc, .profile | Optional fnm, Deno and Cargo integrations load when available. |

Neovim and Alacritty directories are linked as a whole. Any other files in those directories will be in the backup. Review Git changes before staging anything, especially new files or shell exports. Avoid putting credentials in tracked files.

## Fish-like Zsh

Fish itself is optional. For the full experience install fzf with `fzf --zsh` support, fd, bat, zoxide, eza and Starship. On Ubuntu make sure fd and bat are available under those names (some packages provide fdfind and batcat). Run the following once for any missing plugins.

```bash
plugins="$HOME/.local/share/zsh-fishlike/plugins"
mkdir -p "$plugins"
for plugin in Aloxaf/fzf-tab zsh-users/zsh-autosuggestions zsh-users/zsh-completions zsh-users/zsh-syntax-highlighting; do
  git clone --depth 1 "https://github.com/$plugin.git" "$plugins/${plugin##*/}"
done
exec zsh
```

Try Ctrl+R for history, Ctrl+T for files, Alt+C for directories and Alt+S to toggle sudo. The plugin clones and history stay outside Git. The prompt can still load without init.zsh.

## tmux

If TPM is missing, run the following before starting tmux.

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Press Ctrl+B then Shift+I inside tmux to fetch plugins, including Catppuccin, Resurrect and Continuum. Reload with `tmux source-file ~/.tmux.conf`. Session snapshots stay local.

## Backup and restore

Existing files, directories and symlinks move into a unique directory under `~/.local/state/dotfiles/backups/`. Each run prints the backup path if needed. Correct links are skipped. If a run stops midway, previously installed links remain in place.

Close the affected app and inspect the link with `ls -ld`. For example, to restore an old Zsh config, set backup to the directory printed during installation and run the following.

```bash
backup="$HOME/.local/state/dotfiles/backups/REPLACE-WITH-RUN-ID"
if [ "$(readlink "$HOME/.zshrc")" = "$HOME/dotfiles/zsh/.zshrc" ] &&
   { [ -e "$backup/.zshrc" ] || [ -L "$backup/.zshrc" ]; }; then
  unlink "$HOME/.zshrc" && mv -nT "$backup/.zshrc" "$HOME/.zshrc"
fi
```

Use the corresponding paths for other files or directories. Omit trailing slashes for directory links. If there was no previous file, unlink only the verified link.

## Git and maintenance

Set your own Git author name and email before committing. For GitHub CLI authentication run `gh auth login` and `gh auth setup-git` separately. Review `git diff --cached` before committing.

To add a package, mirror its home paths under a new package directory. Add its name to the packages array, its description in the same position in descriptions, and its targets to the case statement in install. Test with `HOME="$(mktemp -d)" ./install PACKAGE` before using your real home.
