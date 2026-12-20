---
name: spine-followup
description: SPINE command, typed by the user as /spine-followup. Runs the follow-up lane, a further change to a task that was already delivered and whose scope.md still exists, inside the scope a person approved then. A change outside that scope becomes a full task and stops at the gate.
argument-hint: "[task] <instruction>"
disable-model-invocation: true
---

# /spine-followup — a further change inside an approved scope

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Instruction.** No words → change nothing, and reply that the form is `/spine-followup <instruction>`.
2. **Task.** A leading word that names a task folder in `.STATE/` picks that task. Otherwise take the one task whose `artifacts/scope.md` exists. Several such tasks and none named → list them and stop.
3. **Needs `artifacts/scope.md`.** No task has one → change nothing. Reply that there is no approved scope to follow up on, and name `/spine <task>`.
4. **Run the follow-up lane** as §1 says: ASSEMBLE steps 0–2 → append the instruction to `scope.md` under a dated `follow-up` heading → EXECUTE → VERIFY → REPORT. The stale check of §11 applies.
5. **Stay inside the scope.** When the instruction would need a gate answer changed, it is not a follow-up: say so, and continue as a full task, which stops at the gate (§5) before any code is written.
6. **End action:** the one approved at the gate then, on the same branch. Nothing more.
