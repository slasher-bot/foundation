#!/bin/sh
# Print new commands and changes to Slasher in markdown, in the one form recent-changes.sh and
# upcoming-changes.sh share.
#
# Invocation: those two scripts run it. Nobody types it, which is recorded here because a script
# that is typed carries a usage line.
#
#   format-changes.sh command <name>    print one command's line. Its SKILL.md is on standard input
#   format-changes.sh commands          print the commands' section. The lines are on standard input
#   format-changes.sh table             print the table of changes. Standard input holds one line for
#                                       each change to a package: day, package, and change, separated
#                                       by tabs, in the order the rows take
set -e

case $1 in
  command)
    # A command such as /! has a skill named in words, so its name is read from the skill's text.
    awk -v name="$2" '
      /^description: / && description == "" { description = substr($0, 14) }
      typed == "" && /^The operator typed `\// { typed = $0; sub(/^The operator typed `/, "", typed); sub(/[ `].*/, "", typed) }
      END { print "- `" (typed == "" ? "/" name : typed) "`: " description }'
    ;;

  commands)
    lines=$(LC_ALL=C sort)
    [ -z "$lines" ] || printf '\n**New commands**\n\n%s\n' "$lines"
    ;;

  table)
    # A change made to several packages on one day is one row. More than three are counted, not
    # named, to keep the column short. The day's parts are joined by non-breaking spaces, so it
    # stays whole.
    printf '\n**Changes**\n\n|  | Package | Change |\n|---|---|---|\n'
    awk -F '\t' -v space="$(printf '\302\240')" '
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
    ;;

  *)
    echo "Usage: format-changes.sh command <name>|commands|table" >&2
    exit 1
    ;;
esac
