---
name: spine-retro
description: SPINE command, typed by the user as /spine-retro. Runs RETRO for one finished task, whether or not the profile switches RETRO on. Measures the run from its state files and proposes a change to the profile for a person to approve. Edits nothing but retro.md.
argument-hint: "[task]"
disable-model-invocation: true
---

# /spine-retro — RETRO for one task

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Task.** The words name a task folder in `.STATE/`. With no words, take the task whose final report was sent last.
2. **Needs `artifacts/verify.md` with a final report** (`stage: DONE`). Missing → change nothing. Reply that RETRO measures a finished run, and name the command that finishes this one (`/spine-status` shows it).
3. **Run RETRO** as §10 says: the four measures, read from the files in `.STATE/<task>/`.
4. **Stop.** Save the proposal as `artifacts/retro.md` and give it in the reply. Ask nothing, and never edit the profile: the user's reply is the approval, and §10 says what happens then.
