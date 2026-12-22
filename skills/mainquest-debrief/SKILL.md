---
name: mainquest-debrief
description: MAINQUEST command, typed by the user as /mainquest-debrief. Runs DEBRIEF for one finished quest, whether or not the charter switches DEBRIEF on. Measures the run from its state files and proposes a change to the charter for a person to approve. Edits nothing but lessons.md.
argument-hint: "[quest]"
disable-model-invocation: true
---

# /mainquest-debrief — DEBRIEF for one quest

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read MAINQUEST first:** `.claude/MAINQUEST.md` in this project if it exists, otherwise `~/.claude/MAINQUEST.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Quest.** The words name a quest folder in `.mainquest/`. With no words, take the quest whose final report was sent last.
2. **Needs `artifacts/proof.md` with a final report** (`stage: DONE`). Missing → change nothing. Reply that DEBRIEF measures a finished run, and name the command that finishes this one (`/mainquest-status` shows it).
3. **Run DEBRIEF** as §10 says: the four measures, read from the files in `.mainquest/<quest>/`.
4. **Stop.** Save the proposal as `artifacts/lessons.md` and give it in the reply. Ask nothing, and never edit the charter: the user's reply is the approval, and §10 says what happens then.
