# Slasher pending-updates shows the changes not yet applied to the installation

**Trigger:** When the operator types `/slasher pending-updates`, or asks which changes to Slasher are not yet applied to the project

**As the operator stated it:** A "/slasher" subcommand that summarizes that changes that have not yet been applied to the current installation

**`/slasher pending-updates` shows the changes to the installed packages that are published and not yet applied to the project.** The act is foundation's `pending-updates.sh`, run from the project root: `slasher/system/foundation/pending-updates.sh`, or `system/foundation/pending-updates.sh` where there is no `slasher/` directory. Print what it prints, word for word, and add nothing. It takes no words. Where any were typed, say so, and show nothing.

**It takes the form `/slasher recent-updates` has.** New commands come first, each with its description, then one row for each change, oldest first: its day, its package, and the change. A change is dated by the day it was made, since no update has brought it. A command is new where the project holds no command of its name.

**It applies nothing.** The script reads the installed version of each package from the project's git history, and compares it with the version the package's repository publishes. It copies a changed package's history to a temporary directory, and deletes the copy. The project's files and git history are left untouched. Do not run an update after it, and do not offer one.

**It covers the installed packages, and says what it could not check.** A package whose repository cannot be reached, or whose installed version the git history does not record, is named as not checked. A package whose published history no longer holds the installed version is named as different, and its changes are not listed. Where every package was checked and none has a change, the script says that every installed package is up to date. In the Slasher source, no package is installed, and the script says so.

**As the operator later stated it:** Change "/slasher recent" to "/slasher recent-updates". Change "/slasher upcoming" to "/slasher pending-updates"

**Why:** an update changes the rules an operator's sessions follow. Seeing the changes first lets the operator decide when to take them. A package that was not checked and one that is up to date call for different acts, so the script never reports one as the other.

**How to apply:** on `/slasher pending-updates`, run the script from the project root, and print what it printed.

## History

Until Wed Dec 30 2026 this command was `/slasher upcoming`, and this rule was slasher-upcoming-shows-the-changes-not-yet-applied-to-the-installation.

Related:

- the slasher-recent-updates-shows-what-was-added-to-and-changed-in-slasher rule — `/slasher recent-updates`, which shows the changes the project already has
- the package-refresh-and-install-run-foundations-scripts rule — `/packages update`, which applies the changes
- the work-in-a-downstream-project-is-never-offered-and-its-pending-state-is-not-reported rule — why no update is offered

---

Authored by Scott Bellware on Wed Dec 30 2026 at 15:01:57 PT
Changed by Scott Bellware on Wed Dec 30 2026 at 22:09:28 PT
