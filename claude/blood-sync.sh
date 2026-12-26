#!/bin/sh
# Points Claude Code's "blood" theme at the dark or light file, to match macOS.
# Claude Code reloads a theme when its file changes, so open sessions switch too.
#
# The status line setting runs this every few seconds, before the status line itself. Keep it quiet
# and don't read stdin: that belongs to the status line.

src=$(cd "$(dirname "$0")/themes" && pwd) || exit 0
dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/themes"
link="$dir/blood.json"

if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = Dark ]; then
  want="$src/blood-dark.json"
else
  want="$src/blood-light.json"
fi

[ "$(readlink "$link")" = "$want" ] && exit 0
# Leave a real file alone
[ -e "$link" ] && [ ! -L "$link" ] && exit 0

# Rename over the old link, so the theme never goes missing
mkdir -p "$dir" && ln -sf "$want" "$link.$$" && mv -f "$link.$$" "$link"
