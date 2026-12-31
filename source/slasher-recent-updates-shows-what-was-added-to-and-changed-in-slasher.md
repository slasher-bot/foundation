# Slasher recent-updates shows what was added to and changed in Slasher

**Trigger:** When the operator types `/slasher recent-updates`, or asks what is new or was recently changed in Slasher

**As the operator stated it:** A "/slasher recent [<date>]" command that shows recent additions and changes to Slasher

**As the operator later stated it:** The input is not the date, but the number of days back. It should default to the past 14 days.

**`/slasher recent-updates [<days>]` shows what was added to and changed in Slasher over the past days, 14 where no number is given.** The act is foundation's `recent-updates.sh`, run from the project root: `slasher/system/foundation/recent-updates.sh 30`, or `system/foundation/recent-updates.sh 30` where there is no `slasher/` directory. Print what it prints, word for word, and add nothing. The first day is covered whole, from its midnight in local time.

**New commands come first, then the changes, oldest first.** A command is new where it is in the packages now and was not when the period started. Each is printed as it is typed, with its description. Where Slasher was installed within the period, every command would be new, so none is listed. Each change is one row: its day, its package, and the change. A change made to several packages on one day is one row, with the packages counted where there are more than three.

**The changes are the ones this project has.** In a project that installs Slasher, a change is dated by the update that brought it, not by the day it was made, and one that no update has brought is not shown. In the Slasher source, a change is a commit to a package. The script reads the project's own git history, and uses no network.

**Where nothing changed in the period, the script says so, and gives the day of the latest change.** Report its message.

**The days are a whole number, from 1 up.** Where the words typed are anything else, such as a date, the script says what it takes, and shows nothing. Report its message. Do not turn the words into a number.

**It is not `/recent`.** `/recent` reports the project's own work, and what is next. `/slasher recent-updates` reports on Slasher itself.

**As the operator later stated it:** Change "/slasher recent" to "/slasher recent-updates". Change "/slasher upcoming" to "/slasher pending-updates"

**Why:** an update changes the commands and rules an operator works with, and its report is gone once the session that ran it ends. The project's history keeps each change an update brought, so the operator can ask what is new at any time.

**How to apply:** on `/slasher recent-updates [<days>]`, run the script from the project root with the number typed, or with none, and print what it printed.

## History

Until Wed Dec 30 2026 this command was `/slasher recent`, and this rule was slasher-recent-shows-what-was-added-to-and-changed-in-slasher.

Related:

- the the-recent-report-says-what-was-recently-done-and-what-is-next rule — `/recent`, which reports the project's own work
- the package-refresh-and-install-run-foundations-scripts rule — `/packages update`, which brings the changes into a project

---

Authored by Scott Bellware on Wed Dec 30 2026 at 13:39:02 PT
Changed by Scott Bellware on Wed Dec 30 2026 at 22:09:28 PT
