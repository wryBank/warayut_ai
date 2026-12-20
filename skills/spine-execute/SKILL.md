---
name: spine-execute
description: SPINE command, typed by the user as /spine-execute. Runs the EXECUTE stage alone for a task that has a passed gate and a plan, writes execute.md, then stops and names the next command. Does nothing when the gate has not passed or there is no plan. Add "go" as the last word to run VERIFY and the final report as well.
argument-hint: "[task] [go]"
disable-model-invocation: true
---

# /spine-execute — EXECUTE, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Task.** Find it as §2 says (Which task), and start as a resume does (§11).
2. **Needs `artifacts/scope.md` and `artifacts/plan.md`.** Either one missing → change nothing, and write no code. Reply with what is missing and the command to type first:
   - no `context.md` → `/spine-assemble <task>`
   - no `scope.md` → `/spine-discuss` (the gate has not passed; this command never runs it, and never works around it)
   - no `plan.md` → `/spine-plan`
3. **Run EXECUTE** as §7 says. The stop conditions of §7 hold: when one fires, stop and ask as it says.
4. **Stop.** Write `execute.md` and set `stage: VERIFY` in `STATE.md`. Perform no end action: that belongs to VERIFY. Reply with what was built and the assumptions taken. End with the next command: `/spine-verify`.

**`go` as the last word:** do not stop at step 4. Run VERIFY, the end action the gate chose, and the final report.
