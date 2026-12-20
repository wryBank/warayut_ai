---
name: spine-express
description: SPINE command, typed by the user as /spine-express. Runs the express lane whole for one small task (one file, no shared interface, no risk area) with no gate. A task that turns out larger becomes a full task and stops at the gate.
argument-hint: "<task>"
disable-model-invocation: true
---

# /spine-express — the express lane

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Task.** The words are the request, or name an open task that ASSEMBLE already prepared (then ASSEMBLE is not repeated). No words and no such task → change nothing, and reply that the form is `/spine-express <task>`.
2. **Run the express lane** as §1 says: ASSEMBLE → EXECUTE → light VERIFY → REPORT. There is no gate. If anything is unclear, ask all of it in one round before EXECUTE.
3. **The command does not decide the lane. The task does.** Check the limits of §1 at ASSEMBLE and again while working: one file (test files don't count), no shared interface, no risk area. When the task does not fit, it is a full or a risky task: say so, and continue as that lane, which means stopping at the gate (§5) before any more code is written.
4. **End action:** the express end action of §1. A push or a pull request happens only when the user's own words for this task name it and the profile's End actions allowed includes it.
5. **Report** as §8 says, the repeated-request note included.
