#!/usr/bin/env bash
# Claude Code status line, styled like the zsh prompt (zsh/themes/lambda_minimal.zsh-theme):
#   λ code/dotfiles [main●] · Opus · ctx 80% · 5h 10% (resets 12:35)
# Percentages are what's left. Anything unknown is hidden.

# \x1f, not a tab: read merges repeated tabs, so an empty field would shift the ones after it
IFS=$'\x1f' read -r dir model ctx limit resets < <(
  jq -r '
    def pct: if . == null then "" else round end;
    [ (.workspace.current_dir // .cwd // ""),
      (.model.display_name // ""),
      (.context_window.remaining_percentage | pct),
      (.rate_limits.five_hour.used_percentage | if . == null then "" else 100 - . | round end),
      (.rate_limits.five_hour.resets_at // "")
    ] | map(tostring) | join("\u001f")' 2>/dev/null
)

RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; CYAN=$'\033[36m'; RESET=$'\033[0m'

# "<label> <n>%", colored by how much is left
left() {
  local color=$RED
  if   [ "$2" -ge 50 ]; then color=$GREEN
  elif [ "$2" -ge 20 ]; then color=$YELLOW
  fi
  printf '%s%s %s%%%s' "$color" "$1" "$2" "$RESET"
}

# Last two parts of the path, like %2~ in zsh
short=$dir
case $dir in
  "$HOME" | "$HOME"/*) short="~${dir#"$HOME"}" ;;
esac
case $short in
  ?*/*/*) parent=${short%/*}; short="${parent##*/}/${short##*/}" ;;
esac

out="${RED}λ${RESET}"
[ -n "$short" ] && out+=" $short"

if [ -n "$dir" ]; then
  # Without --no-optional-locks, status can lock the index while you run git yourself
  git=(git --no-optional-locks -C "$dir")
  branch=$("${git[@]}" symbolic-ref --short -q HEAD 2>/dev/null ||
    "${git[@]}" rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    dirty=
    [ -n "$("${git[@]}" status --porcelain 2>/dev/null | head -1)" ] && dirty="${RED}●"
    out+=" ${CYAN}[${branch}${dirty}${CYAN}]${RESET}"
  fi
fi

[ -n "$model" ] && out+=" · $model"
[ -n "$ctx" ] && out+=" · $(left ctx "$ctx")"
if [ -n "$limit" ]; then
  out+=" · $(left 5h "$limit")"
  if [ "$limit" -lt 20 ] && [ -n "$resets" ]; then
    at=$(/bin/date -r "$resets" +%H:%M 2>/dev/null)
    [ -n "$at" ] && out+=" (resets $at)"
  fi
fi

# Keep this last: Claude Code blanks the status line if the script exits non-zero
printf '%s\n' "$out"
