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

### Moving a machine off the old setup

Only needed once, on machines set up before `sync-settings.sh` existed:

1. Pull. If git refuses because `claude/settings.json` has local changes, those are that machine's own settings: copy the file somewhere, run `git restore claude/settings.json` and pull again.
2. `brew install jq`
3. `~/code/dotfiles/claude/sync-settings.sh`
4. If you copied the file in step 1, add any missing local settings back to `~/.claude/settings.json`.
5. Turn off `swift-lsp` in `/plugin`.
6. `rm ~/.claude/statusline-command.sh`
