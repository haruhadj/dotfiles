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

## Optional local auto-commits

The installer links files immediately. To record edits every 15 minutes while your systemd user manager is running, keep the checkout at `~/dotfiles` on `main`. Install the packages you want first. You need Bash 4.4+, Git with an author identity, systemd user units and `flock` (util-linux). Run these commands as your regular user.

```bash
cd ~/dotfiles
./sync enable    # Start the timer and enable it on future logins
./sync status    # Check links, scheduled runs, last result and working tree
./sync now       # Run the same local check immediately
```

Sync only commits changes to already tracked, linked configs. In the Neovim and Alacritty directories it includes Lua, JSON (including lazy-lock.json) and TOML files. New files, deletions, other file types and broken links need review. Use `git status --short` and `./sync status` to find them. If an editor replaces a symlink, compare the standalone file with the repo before reinstalling the package.

A staged change, Git operation, custom executable Git hook, unexpected branch or possible credential can block sync. The credential check covers common patterns and can miss secrets. Keep sensitive values outside the repo. Check `journalctl --user -u dotfiles-sync.service -n 30` for details. Run `./sync disable` to stop future checks before manual maintenance, restoring backups or moving the checkout. Existing links and commits stay in place.

To approve a new file, inspect it first, then run `git add -- path/to/file`, review `git diff --cached` and commit manually. Use the same steps for an intentional deletion. Re-enable the timer after maintenance.

Sync never fetches or pushes. Before publishing, review **every** outgoing commit, including edits that a later commit removed. If a secret appears anywhere, do not push. Rotate the credential and clean the unpublished history first.

```bash
git log --oneline origin/main..HEAD
git log -p origin/main..HEAD
git diff origin/main..HEAD
```

Run `git push` only after checking the commits. To test sync in a disposable checkout, run `bash tests/sync.bash`.

## Git and maintenance

Set your own Git author name and email before committing. For GitHub CLI authentication run `gh auth login` and `gh auth setup-git` separately. Review `git diff --cached` before committing.

To add a package, mirror its home paths under a new package directory. Add its name to the packages array in packages.bash, its description in the same position in install, and its targets to the case statement in packages.bash. Test with `HOME="$(mktemp -d)" ./install PACKAGE` before using your real home.
