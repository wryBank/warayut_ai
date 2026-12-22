---
name: raid
description: MAINQUEST command, typed by the user as /mainquest:raid. Runs the RAID stage (the code is written) alone for a quest that has a passed ready check and a plan, writes build.md, then stops and names the next command. Does nothing when the ready check has not passed or there is no plan. Add "go" as the last word to run INSPECT and the final report as well.
argument-hint: "[quest] [go]"
disable-model-invocation: true
---

# /mainquest:raid — RAID, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Load MAINQUEST first:** the `mainquest:core` skill, with the Skill tool, unless it is already loaded in this conversation. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Quest.** Find it as §2 says (Which quest), and start as a resume does (§11).
2. **Needs `artifacts/decisions.md` and `artifacts/blueprint.md`.** Either one missing → change nothing, and write no code. Reply with what is missing and the command to type first:
   - no `findings.md` → `/mainquest:scout <quest>`
   - no `decisions.md` → `/mainquest:brief` (the ready check has not passed; this command never runs it, and never works around it)
   - no `blueprint.md` → `/mainquest:strat`
3. **Run RAID** as §7 says. The stop conditions of §7 hold: when one fires, stop and ask as it says.
4. **Stop.** Write `build.md` and set `stage: INSPECT` in `status.md`. Perform no end action: that belongs to INSPECT. Reply with what was built and the assumptions taken. End with the next command: `/mainquest:inspect`.

**`go` as the last word:** do not stop at step 4. Run INSPECT, the end action the ready check chose, and the final report.
