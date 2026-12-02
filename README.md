# dotfiles

🌐 dotfiles &amp; global configs

<img width="3008" alt="Screenshot 2025-06-18 at 21 43 56" src="https://github.com/user-attachments/assets/45ad2842-1c12-4270-ae93-514c41315e9b" />

## Software

1. Terminal - [Ghostty](https://ghostty.org/)
1. Shell - [oh-my-zsh](https://ohmyz.sh/)
1. Code editor - [neovim](https://github.com/neovim/neovim/) with [rose-pine theme](https://github.com/rose-pine/neovim)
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

6. Install missing dependencies until terminal stops yelling at you.

## Moving to a new laptop

Repos on GitHub are simply cloned again. For work that exists only on the old machine (repos without a remote, unpushed branches):

1. On the old machine, run `./migrate-out`. Pick the repos to keep; it refuses until they have no uncommitted changes or stashes. It writes `~/Desktop/migration-<date>.tgz`.
2. Test it there: `./migrate-in ~/Desktop/migration-<date>.tgz "$(mktemp -d)"`.
3. Upload the archive to company Google Drive (My Drive, not shared). It is not encrypted, so never put secrets in git.
4. On the new machine, clone this repo (step 4 above), download the archive, run `./migrate-in <archive>`, and recreate the files on the checklist it prints.
5. Delete the archive from Drive.
