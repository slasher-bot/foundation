---
name: slasher
description: Offer topics to learn about, print the help of every Slasher command with /slasher help, show what was recently added to and changed in Slasher with /slasher recent-updates, or show the changes not yet applied to this project with /slasher pending-updates.
argument-hint: "[help | recent-updates [<days>] | pending-updates]"
disable-model-invocation: true
---

The operator typed `/slasher $ARGUMENTS`.

1. Where the first word is `help`, print the text of `help.md`, in this plugin's root directory, beside this file, exactly as it stands.
2. Where nothing was typed after `/slasher`, offer topics to learn about. From the project root, run `slasher/system/foundation/load-rules.sh a-bare-slasher-offers-topics-to-learn-about`. Where the project has no `slasher/` directory, run `system/foundation/load-rules.sh` with the same rule name. Follow the rule it prints, and the rules its triggers then name.
3. Where the first word is `recent-updates`, show what was added to and changed in Slasher. The words after it are the number of days. From the project root, run `slasher/system/foundation/load-rules.sh slasher-recent-updates-shows-what-was-added-to-and-changed-in-slasher`. Where the project has no `slasher/` directory, run `system/foundation/load-rules.sh` with the same rule name. Follow the rule it prints.
4. Where the first word is `pending-updates`, show the changes that are published and not yet applied to this project. From the project root, run `slasher/system/foundation/load-rules.sh slasher-pending-updates-shows-the-changes-not-yet-applied-to-the-installation`. Where the project has no `slasher/` directory, run `system/foundation/load-rules.sh` with the same rule name. Follow the rule it prints.
5. Otherwise, do nothing, and say nothing.
