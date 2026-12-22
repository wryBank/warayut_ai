---
name: brief
description: MAINQUEST command, typed by the user as /mainquest:brief. Opens the one ready check (BRIEF) for a quest that SCOUT has prepared, asks every question, writes decisions.md once the ready check passes, then stops and names the next command. Add "go" as the last word to run the rest of the loop after the ready check.
argument-hint: "[quest] [go]"
disable-model-invocation: true
---

# /mainquest:brief — the ready check, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Load MAINQUEST first:** the `mainquest:core` skill, with the Skill tool, unless it is already loaded in this conversation. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Quest.** Find it as §2 says (Which quest), and start as a resume does (§11).
2. **Needs `findings.md`.** Missing → change nothing. Reply that SCOUT has not run for this quest, and that the command to type first is `/mainquest:scout <quest>`.
3. **`decisions.md` already exists** → the ready check has passed, and its questions are never asked again (§11).
   - `status.md` says `stage: BRIEF` (a wipe, §9), or the words after the command say which answer should change → ask one round about that only, and append the new answers to `decisions.md` under a dated heading.
   - Otherwise change nothing, say the ready check has passed, and name `/mainquest:strat`.
4. **Run the ready check** as §5 says: every row, the draft approach, the end action, the closing question. Without `go`, the closing question says that the run stops once the ready check has passed, and that STRAT, RAID and INSPECT start when their commands are typed.
5. **Stop.** Once the ready check passes, write `decisions.md`, set `ready_check_passed` and `stage: STRAT` in `status.md`, and end with the next command: `/mainquest:strat`. A ready check that has not passed writes no `decisions.md`; the answers so far stay as a draft in `findings.md`.

**`go` as the last word:** after the ready check passes, run STRAT, RAID and INSPECT to the final report, as `/mainquest:run` would.
