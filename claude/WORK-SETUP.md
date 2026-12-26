# Updating the work machine

For the agent or person updating dotfiles on the work machine (user `y.orlov`). Delete this file once
everything here is done.

On 2026-12-26 `work` was rebased onto `main` and force-pushed. The old tip was `c126001`. A checkout
from before that has diverged from `origin/work`, so **don't run `git pull` or merge**. The rebase
also brought in the Blood themes for Claude Code, which need a few settings by hand.

## 1. Update the branch

```bash
cd ~/code/dotfiles
git switch work
git status --short
git fetch
git log --oneline c126001..work
```

- **Both `git status` and `git log` print nothing:** run `git reset --hard origin/work`.
- **`git status` lists changes:** they exist only on this machine. Show them to the user and ask what
  to do before going on.
- **`git log` lists commits:** if `work` already contains the rebase (`git merge-base --is-ancestor
  3eeec34 work` succeeds), this step is done. Otherwise those commits exist only on this machine.
  Show them to the user, then keep them with `git rebase --onto origin/work c126001 work`.

## 2. Turn on the Blood theme

```bash
~/code/dotfiles/claude/blood-sync.sh
readlink ~/.claude/themes/blood.json
```

The link should point at `blood-dark.json` or `blood-light.json`, whichever matches macOS.

Then edit `~/.claude/settings.json`:

- Set `"theme"` to `"custom:blood"`.
- In `statusLine`, put `~/code/dotfiles/claude/blood-sync.sh; ` in front of the existing `command`,
  and add `"refreshInterval": 2`.

Keep this machine's own status line. It differs from the one on the personal machine on purpose. With
the command recorded in `claude/settings.json`, the result is:

```json
"theme": "custom:blood",
"statusLine": {
  "type": "command",
  "command": "~/code/dotfiles/claude/blood-sync.sh; bash /Users/y.orlov/.claude/statusline-command.sh",
  "refreshInterval": 2
}
```

If `~/.claude/settings.json` is a link to `claude/settings.json` in this repo, the edit changes the
repo too, so commit it to `work`.

## 3. Check it

- Restart open Claude Code sessions. A new `theme` value doesn't reach running ones.
- `/theme` should show "Blood" as selected, and the status line should look the same as before.
- Switch macOS between light and dark. An idle session should follow within a few seconds. The
  terminal needs its own Blood and Blood Light themes (`rex/themes/`) to switch along with it.

## 4. Clean up

Delete this file and commit that to `work`. Ask the user before pushing.
