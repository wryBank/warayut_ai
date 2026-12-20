---
name: spine-plan
description: SPINE command, typed by the user as /spine-plan. Runs the PLAN stage alone for a task whose gate has passed, writes plan.md, then stops and names the next command. Does nothing when the gate has not passed. Add "go" as the last word to run the rest of the loop.
argument-hint: "[task] [go]"
disable-model-invocation: true
---

# /spine-plan — PLAN, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Task.** Find it as §2 says (Which task), and start as a resume does (§11).
2. **Needs `artifacts/scope.md`.** Missing → the gate has not passed: change nothing, and do not run the gate from here. Reply with what is missing and the command to type first: `/spine-assemble <task>` when there is no `context.md`, otherwise `/spine-discuss`.
3. **Run PLAN** as §6 says, inside the gate answers, and write `plan.md`. Ask nothing: what `scope.md` does not cover is decided and recorded as an assumption. When `plan.md` already exists, plan again and replace it; when code for this task has already been written, that is one loop (§9), and it is counted in `STATE.md`.
4. **Stop.** Set `stage: EXECUTE` in `STATE.md`. Reply with the plan in short and the assumptions taken. End with the next command: `/spine-execute`.

**`go` as the last word:** do not stop at step 4. Run EXECUTE and VERIFY to the final report.
