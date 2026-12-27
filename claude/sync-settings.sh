#!/bin/sh
# Merges the shared settings (claude/settings.json) into this machine's ~/.claude/settings.json.
# Shared values win, permissions.allow lists are combined, and everything else local is kept.
# Settings removed from the shared file stay on machines that already have them.
#
# Not a symlink: Claude Code writes to the live file, so local changes would end up in the repo.

fail() { echo "ERROR: $*. Settings not changed." >&2; exit 1; }

shared="$(cd "$(dirname "$0")" && pwd)/settings.json"
dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
live="$dir/settings.json"

command -v jq >/dev/null || fail "jq is not installed (brew install jq)"
mkdir -p "$dir" || fail "can't create $dir"
new=$(mktemp "$dir/settings.json.XXXXXX") || fail "can't write to $dir"
old=$(mktemp "$dir/settings.json.XXXXXX") || { rm -f "$new"; fail "can't write to $dir"; }
trap 'rm -f "$new" "$old"' EXIT

if [ -e "$live" ]; then
  cat "$live" >"$old" || fail "can't read $live"
else
  echo '{}' >"$old"
fi

for file in "$shared" "$old"; do
  name=$file
  [ "$file" = "$old" ] && name=$live
  jq -se 'length == 1 and (.[0] | type == "object")' "$file" >/dev/null 2>&1 ||
    fail "$name is not a valid JSON object"
done

jq -s '
  .[0] as $shared | .[1] as $live
  | ($live.permissions.allow // []) as $allow
  | $live * $shared
  | .permissions.allow = $allow + (($shared.permissions.allow // []) - $allow)
' "$shared" "$old" >"$new" || fail "merge failed"

if [ -f "$live" ] && [ ! -L "$live" ] && [ "$(jq -S . "$old")" = "$(jq -S . "$new")" ]; then
  echo "Claude settings already up to date"
  exit 0
fi

if [ -e "$live" ]; then
  backup="$live.bak.$(date +%Y%m%d%H%M%S)"
  cp "$old" "$backup" || fail "can't write $backup"
  echo "Backed up $live to $backup"
fi
mv -f "$new" "$live" || fail "can't replace $live"
echo "Updated $live"
