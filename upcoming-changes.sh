#!/bin/sh
# Usage:
#
#   slasher/system/foundation/upcoming-changes.sh
#
# Run from the root of a project that installs Slasher. Prints, in markdown, the changes to the
# installed packages that are published and not yet applied to the project: the new commands, then a
# table of the changes, oldest first, each dated by the day it was made.
#
# It applies nothing. It reads the installed version of each package from the project's git
# history, and copies a package's published history to a temporary directory, so the project's
# files and git history are left untouched.
set -e

# Where the packages' repositories are. Overridable, as in update-packages.sh.
origin=${SLASHER_ORIGIN:-https://github.com/slasher-bot}

if [ $# -gt 0 ]; then
  echo "This takes no arguments. It covers every installed package." >&2
  exit 1
fi

if [ ! -d slasher/system ]; then
  if [ -d system/foundation ]; then
    echo "This is the Slasher source. No package is installed here, so nothing is upcoming."
    exit 0
  fi
  echo "Run this from the root of a project that installs Slasher." >&2
  exit 1
fi

if ! git rev-parse --verify --quiet HEAD > /dev/null 2>&1; then
  echo "This project has no git history to read." >&2
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/packages"

# A repository that would ask for a password is one that cannot be reached, and one that stops
# sending is given up on.
export GIT_TERMINAL_PROMPT=0
remote_git() {
  git -c http.lowSpeedLimit=1 -c http.lowSpeedTime=15 "$@" 2> /dev/null
}

# Compare one package with its published version. What was found is left in its directory: the word
# for its result in result, its changes in rows, and its new commands in commands. A row opens with
# the change's time, in seconds, to order the packages' changes together.
compare() {
  package=$1
  found=$2

  # git subtree records the version it brought in the commit it made.
  installed=$(git log -1 --no-show-signature --grep="^git-subtree-dir: slasher/system/$package\$" --format=%B |
    sed -n 's/^git-subtree-split: //p' | tail -1)
  if [ -z "$installed" ]; then
    echo unrecorded > "$found/result"
    return
  fi

  # The repository's name is the package's path with its slashes as dashes, unless the package's
  # README names another, as update-packages.sh reads it.
  repository=$(sed -n 's|^[[:space:]]*\*\*Repository:\*\*[[:space:]]*\([A-Za-z0-9._-]*\).*|\1|p' "slasher/system/$package/README.md" | head -1)
  [ -n "$repository" ] || repository=$(printf '%s' "$package" | tr '/' '-')
  url="$origin/$repository.git"

  latest=$(remote_git ls-remote "$url" refs/heads/master | cut -f1)
  if [ -z "$latest" ]; then
    echo unreached > "$found/result"
    return
  fi
  if [ "$latest" = "$installed" ]; then
    echo current > "$found/result"
    return
  fi

  copy="$found/history.git"
  if ! remote_git clone --quiet --bare --single-branch --branch master --no-tags "$url" "$copy"; then
    echo unreached > "$found/result"
    return
  fi
  if ! git -C "$copy" merge-base --is-ancestor "$installed" master 2> /dev/null; then
    echo replaced > "$found/result"
    return
  fi

  git -C "$copy" log --reverse --no-merges --no-show-signature --date=format-local:'%a %b %-d' \
    --format="%ct%x09%cd%x09$package%x09%s" "$installed..master" > "$found/rows"

  # A command is new where the project holds no command of its name, in any package.
  git -C "$copy" ls-tree -r --name-only master | sed -n 's|^skills/\([^/]*\)/SKILL\.md$|\1|p' |
    while IFS= read -r name; do
      grep -qxF -e "$name" "$work/present" && continue
      git -C "$copy" show "master:skills/$name/SKILL.md" | slasher/system/foundation/format-changes.sh command "$name"
    done > "$found/commands"
  echo upcoming > "$found/result"
}

find slasher/system -path '*/skills/*/SKILL.md' | sed 's|.*/skills/\([^/]*\)/SKILL\.md$|\1|' > "$work/present"

# A package is a directory carrying a README.md, at the top level or grouped, as ext/some-tool.
(cd slasher/system && find . -mindepth 2 -maxdepth 3 -name README.md) |
  sed 's|^\./||; s|/README\.md$||' | sort > "$work/installed"

number=100
while IFS= read -r package; do
  number=$((number + 1))
  mkdir "$work/packages/$number"
  echo "$package" > "$work/packages/$number/name"
  compare "$package" "$work/packages/$number" < /dev/null &
done < "$work/installed"
wait

# The names of the packages with a result, separated by commas. A package whose comparison ended
# without one was not checked.
with_result() {
  for found in "$work"/packages/*; do
    result=$(cat "$found/result" 2> /dev/null || echo unreached)
    [ "$result" != "$1" ] || cat "$found/name"
  done | awk '{ line = line (NR > 1 ? ", " : "") $0 } END { print line }'
}

upcoming=$(with_result upcoming)
unreached=$(with_result unreached)
unrecorded=$(with_result unrecorded)
replaced=$(with_result replaced)

separator=
if [ -n "$upcoming" ]; then
  echo "What is upcoming in Slasher: changes published, and not yet applied to this project."
  cat "$work"/packages/*/commands 2> /dev/null | slasher/system/foundation/format-changes.sh commands
  cat "$work"/packages/*/rows 2> /dev/null | sort -s -n -k1,1 | cut -f2- | slasher/system/foundation/format-changes.sh table
  separator=yes
elif [ -z "$unreached$unrecorded$replaced" ]; then
  echo "Nothing is upcoming. Every installed package is up to date."
fi

note() {
  [ -n "$2" ] || return 0
  [ -z "$separator" ] || echo
  separator=yes
  echo "$1: $2."
}
note "Not checked, because the repository could not be reached" "$unreached"
note "Not checked, because the git history does not record the version installed" "$unrecorded"
note "Different from the published version, whose history no longer holds the installed one" "$replaced"
