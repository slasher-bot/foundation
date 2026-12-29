# The clip command copies only the body of the text being worked on

**Trigger:** When the operator types `/clip`, or asks for only the body of the text being worked on to be copied

**As the operator stated it:** A "/clip" command that copies only the body of the text being worked on into the clipboard. For example: the draft on an email doesn't include any addressing or subject information, or the summary of the text provided by the agent.

**As the operator later stated it:** If no record is specified, it acts on the last thing worked on.

**A bare `/clip` copies the body of the last thing worked on to the clipboard.** The last thing worked on is chosen as a bare `/print` chooses it, under the the-print-command-prints-the-last-record-or-text-worked-on rule: the more recent of the most recent principal record and the last text the agent wrote that the operator is working on.

**`/clip <record>` copies the body of the record the words name.** The words name a record as they do for `/print <record>`: an ordinal from the list of records printed last, a file name prefix, a path or a filename, or words from the record's title or filename. Where the words match more than one record, ask which, through the selection interface. Where they match none, say so, and copy nothing.

**The body is the text the operator would paste, and nothing around it.** Copy it as it now stands, with no word changed.

1. For an email draft, the body is the message alone. Leave out the To, Cc, and Bcc lines, the Subject line, and any other header.
2. For text the agent wrote in the chat, the body is the text alone. Leave out the agent's summary of it, its comments on it, and any heading or line the agent put around it.
3. For a record, the body is what stands between its data lines and its footer. Leave out its `# <title>`, its `**State:**`, `**Tags:**`, and other data lines under the title, and its provenance footer with the `---` line above it.
4. For text already in a file that is not a record, the body is the file's contents, without any header the file's kind carries, as an email draft's.

**Copy with the platform's clipboard command:** `pbcopy` on macOS, and `wl-copy` or `xclip -selection clipboard` on Linux. Copy the body without a trailing newline. Where no clipboard command is found, say so, and print the body so the operator can copy it by hand.

**After the copy, say what was copied, in one line**, naming the thing it came from, as *Copied the body of the email draft to the payments team.* or *Copied the body of `slasher/local/items/2026-07-27T07-09-02Z-the-cart-keeps-its-contents.md`.* Do not print the body again. Act on nothing else.

**Where there is nothing to copy, say so, and copy nothing.** There is nothing to copy where no record and no text has been worked on in the session, or where the thing chosen has no body.

**`/clip` is in the RECORD command domain.** `/record help` prints its help. `/clip help` says that this command takes no `help`, names `/record help`, and does nothing more.

**Why:** the operator often pastes the text worked on somewhere else, such as an email client or a document. Claude Code's `/copy` copies the whole of the last reply, with the agent's comments, and a record's file carries its title, data lines, and footer. The operator then has to cut them out by hand. Copying only the body removes that step.

**How to apply:** on a bare `/clip`, take the last thing worked on, as a bare `/print` does. With words, take the record they name. Copy its body alone, with no trailing newline, and say in one line what was copied.

Related:

- the the-print-command-prints-the-last-record-or-text-worked-on rule — `/print`, which chooses the same thing and prints it whole
- the the-record-command-copies-prints-or-opens-the-most-recent-principal-record rule — `/record copy`, which copies a record's path
- the the-open-command-opens-a-named-record-in-its-default-application rule — how words name a record

---

Authored by Scott Bellware on Tue Dec 29 2026 at 10:33:49 PT
