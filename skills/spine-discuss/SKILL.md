---
name: spine-discuss
description: SPINE command, typed by the user as /spine-discuss. Opens the one gate (DISCUSS) for a task that ASSEMBLE has prepared, asks every question, writes scope.md once the gate passes, then stops and names the next command. Add "go" as the last word to run the rest of the loop after the gate.
argument-hint: "[task] [go]"
disable-model-invocation: true
---

# /spine-discuss — the gate, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Task.** Find it as §2 says (Which task), and start as a resume does (§11).
2. **Needs `context.md`.** Missing → change nothing. Reply that ASSEMBLE has not run for this task, and that the command to type first is `/spine-assemble <task>`.
3. **`scope.md` already exists** → the gate has passed, and its questions are never asked again (§11).
   - `STATE.md` says `stage: DISCUSS` (a loop-back, §9), or the words after the command say which answer should change → ask one round about that only, and append the new answers to `scope.md` under a dated heading.
   - Otherwise change nothing, say the gate has passed, and name `/spine-plan`.
4. **Run the gate** as §5 says: every row, the draft approach, the end action, the closing question. Without `go`, the closing question says that the run stops once the gate has passed, and that PLAN, EXECUTE and VERIFY start when their commands are typed.
5. **Stop.** Once the gate passes, write `scope.md`, set `gate_passed` and `stage: PLAN` in `STATE.md`, and end with the next command: `/spine-plan`. A gate that has not passed writes no `scope.md`; the answers so far stay as a draft in `context.md`.

**`go` as the last word:** after the gate passes, run PLAN, EXECUTE and VERIFY to the final report, as `/spine` would.
