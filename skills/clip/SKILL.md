---
name: clip
description: Copy only the body of a named record, or of the last record or text worked on, to the clipboard.
argument-hint: "[<record>] | help"
disable-model-invocation: true
---

The operator typed `/clip $ARGUMENTS`.

1. Where the first word is `help`, say that this command takes no `help`, and that `/record help` prints the help of its command domain. Do nothing more.
2. Otherwise, load the rule that governs the act. From the project root, run `slasher/system/foundation/load-rules.sh the-clip-command-copies-only-the-body-of-the-text-being-worked-on`. Where the project has no `slasher/` directory, run `system/foundation/load-rules.sh` with the same rule name. Follow the rule it prints, with the words typed as the words that name the record. Where no words were typed, the rule says what is copied.
