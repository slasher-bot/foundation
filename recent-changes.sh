#!/bin/sh
# Usage:
#
#   slasher/system/foundation/recent-changes.sh [<days>]
#
# Run from the project root. Prints, in markdown, what was added to and changed in Slasher over the
# past days, 14 where no number is given: the new commands, then a table of the changes, oldest
# first.
#
# It reads the project's own git history, and uses no network. In a project that installs Slasher,
# git subtree records each update as a squashed commit that lists the package's commits, so a change
# is dated by the update that brought it. In the Slasher source a change is a commit.
set -e

days=${*:-14}

case $days in
  *[!0-9]* | 0*)
    echo "Give a whole number of days, from 1 up, as in 30. \"$days\" is not one." >&2
    exit 1
    ;;
esac

if [ -d slasher/system ]; then
  system=slasher/system
elif [ -d system/foundation ]; then
  system=system
else
  echo "Run this from the root of a project that installs Slasher." >&2
  exit 1
fi

if ! git rev-parse --verify --quiet HEAD > /dev/null 2>&1; then
  echo "This project has no git history to read." >&2
  exit 1
fi

# The start of the period, in seconds since the epoch: the start of the local day that many days
# ago, so the first day is covered whole. Git reads a small number as something other
# than seconds, so the start is never earlier than 1973, before any repository.
earliest=100000000
start=$earliest
if [ ${#days} -le 5 ]; then
  now=$(date +%s)
  start=$((now - days * 86400))
  since_midnight=$({ date -r "$start" '+%H %M %S' 2> /dev/null || date -d "@$start" '+%H %M %S'; } |
    awk '{ print $1 * 3600 + $2 * 60 + $3 }')
  start=$((start - since_midnight))
  [ "$start" -ge "$earliest" ] || start=$earliest
fi

if [ "$days" = 1 ]; then
  period="the past day"
else
  period="the past $days days"
fi

# One line for each package a change was made to: the day, the package, and the change, separated
# by tabs, oldest first. The arguments are git log's, and set the period and the day's format.
changes() {
  if [ "$system" = system ]; then
    git -c core.quotePath=false log --reverse --no-merges --no-show-signature --name-only \
      --format='%x01%cd%x09%s' "$@" -- system |
      awk '
        /^\001/ { split(substr($0, 2), field, "\t"); day = field[1]; change = substr($0, length(day) + 3); split("", seen); next }
        {
          parts = split($0, part, "/")
          if (parts < 3) next
          package = part[2]
          if (package == "ext") { if (parts < 4) next; package = package "/" part[3] }
          if (!(package in seen)) { seen[package] = 1; print day "\t" package "\t" change }
        }'
  else
    # The commits an update brought are listed newest first, and are printed oldest first. A line
    # that opens with REVERT: names no change made, only history the package replaced.
    git log --reverse --no-show-signature --grep="^Squashed 'slasher/system/" \
      --format='%x01%cd%n%B' "$@" |
      awk '
        function flush(i) { for (i = count; i > 0; i--) print day "\t" package "\t" change[i]; count = 0 }
        /^\001/ { flush(); day = substr($0, 2); package = ""; first = 1; next }
        first {
          first = 0
          if ($0 !~ /^Squashed .slasher\/system\//) next
          package = $2
          sub(/^.slasher\/system\//, "", package); sub(/\/?.$/, "", package)
          if ($3 == "content") change[++count] = "The package is installed"
          next
        }
        /^git-subtree-dir:/ { flush(); package = ""; next }
        package != "" && /^[0-9a-f]+ / { sub(/^[0-9a-f]+ /, ""); change[++count] = $0 }
        END { flush() }'
  fi
}

rows=$(changes --since="$start" --date=format-local:'%a %b %-d')

if [ -z "$rows" ]; then
  latest=$(changes --date=format-local:'%a %b %-d %Y' | tail -1 | cut -f1)
  if [ -n "$latest" ]; then
    echo "Nothing in Slasher changed in $period. The latest change was on $latest."
  else
    echo "This project's git history holds no change to Slasher."
  fi
  exit 0
fi

echo "What was added to and changed in Slasher in $period."

# The commands at a commit: the directory name of each skill, one to a line.
commands_at() {
  git ls-tree -r --name-only "$1" -- "$system" | sed -n 's|.*/skills/\([^/]*\)/SKILL\.md$|\1|p' | sort
}

# A command is new where it is here now and was not when the period started. Where Slasher itself
# was not here then, every command would be new, so none is listed.
before=$(git rev-list -1 --first-parent --before="$start" HEAD)
earlier=
[ -z "$before" ] || earlier=$(commands_at "$before")
if [ -n "$earlier" ]; then
  new=$(
    commands_at HEAD | while IFS= read -r name; do
      printf '%s\n' "$earlier" | grep -qxF -e "$name" && continue
      path=$(git ls-tree -r --name-only HEAD -- "$system" | grep -F "/skills/$name/SKILL.md" | head -1)
      # A command such as /! has a skill named in words, so its name is read from the skill's text.
      git show "HEAD:$path" | awk -v name="$name" '
        /^description: / && description == "" { description = substr($0, 14) }
        typed == "" && /^The operator typed `\// { typed = $0; sub(/^The operator typed `/, "", typed); sub(/[ `].*/, "", typed) }
        END { print "- `" (typed == "" ? "/" name : typed) "`: " description }'
    done | LC_ALL=C sort
  )
  if [ -n "$new" ]; then
    printf '\n**New commands**\n\n%s\n' "$new"
  fi
fi

# A change made to several packages on one day is one row. More than three are counted, not named,
# to keep the column short. The day's parts are joined by non-breaking spaces, so it stays whole.
printf '\n**Changes**\n\n|  | Package | Change |\n|---|---|---|\n'
printf '%s\n' "$rows" | awk -F '\t' -v space="$(printf '\302\240')" '
  {
    key = $1 "\t" $3
    if (!(key in count)) { order[++rows] = key; day[key] = $1; change[key] = $3 }
    packages[key] = packages[key] (count[key]++ ? ", " : "") $2
  }
  END {
    for (i = 1; i <= rows; i++) {
      key = order[i]
      gsub(/ /, space, day[key])
      parts = split(change[key], part, /[|]/)
      text = part[1]
      for (j = 2; j <= parts; j++) text = text "\\|" part[j]
      print "| " day[key] " | " (count[key] > 3 ? count[key] " packages" : packages[key]) " | " text " |"
    }
  }'
