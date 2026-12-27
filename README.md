# dotfiles

🌐 dotfiles &amp; global configs

<img width="3008" alt="Screenshot 2025-06-18 at 21 43 56" src="https://github.com/user-attachments/assets/45ad2842-1c12-4270-ae93-514c41315e9b" />

## Software

1. Terminal - [Ghostty](https://ghostty.org/)
1. Shell - [oh-my-zsh](https://ohmyz.sh/)
1. Code editor - [neovim](https://github.com/neovim/neovim/) with a [Blood](nvim/colors/blood.lua) theme, dark and light
1. Font - [Berkeley Mono](https://berkeleygraphics.com/typefaces/berkeley-mono/)
1. Keyboard remapper - [Karabiner](https://karabiner-elements.pqrs.org/docs/getting-started/installation/)
1. Tile manager - [Rectangle](https://rectangleapp.com/)
1. Neat terminal plugins:

- [pomodoro](https://github.com/carlmjohnson/pomodoro)

## Installation

1. [install `karabiner`](https://karabiner-elements.pqrs.org/docs/getting-started/installation/)

2. [install `neovim`](https://github.com/neovim/neovim?tab=readme-ov-file#install-from-package):

```sh
brew install neovim
```

3. [install `ghostty`](https://ghostty.org/download)

4. clone repo to `~/code`

```sh
git clone git@github.com:yevhenorlov/dotfiles.git ~/code/dotfiles
```

5. add symlinks to pick up resources from dotfiles repo (for now this will probably break, hopefully in a graceful way)

```sh
cd ~/code/dotfiles
./install.sh
```

6. import the Blood themes into Rex: in Settings > Theme, click Import and choose `~/code/dotfiles/rex/themes/Blood`, then do the same with `Blood Light`. Importing also selects the theme.

Rex keeps its own copies, so import again after editing a file.

7. Install missing dependencies until terminal stops yelling at you.

## Claude Code settings

Settings shared between machines are in [`claude/settings.json`](claude/settings.json). Each machine has its own `~/.claude/settings.json`, which can hold extra local settings.

After changing or pulling shared settings:

```sh
~/code/dotfiles/claude/sync-settings.sh
```

It backs up the machine's settings first. Settings and permissions removed from the shared file have to be removed from each machine by hand.

Commit shared changes to `main`. The work machine uses the `work` branch, so rebase `work` onto `main` and push it with `git push --force-with-lease`. Then run `git pull --rebase` there: a plain pull would bring the old commits back.

### Moving a machine off the old setup

Only needed once, on machines set up before `sync-settings.sh` existed:

1. Before pulling, make sure the machine's settings are a real file, not a link into this repo. This keeps its local settings and permissions:

   ```sh
   cp ~/.claude/settings.json ~/.claude/settings.json.real
   mv -f ~/.claude/settings.json.real ~/.claude/settings.json
   ```

2. Pull the machine's branch (`work` on the work machine). If git refuses because `claude/settings.json` has local changes, run `git restore claude/settings.json` and pull again: step 1 already saved them if the file was linked. If it wasn't, check `git diff claude/settings.json` first.
3. `brew install jq`
4. `~/code/dotfiles/claude/sync-settings.sh`
5. Turn off `swift-lsp` in `/plugin`.
6. `rm ~/.claude/statusline-command.sh`
