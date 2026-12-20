---
name: spine-assemble
description: SPINE command, typed by the user as /spine-assemble. Runs the ASSEMBLE stage alone for one task (pending state, profile, preflight, survey, baseline, lane, request log), then stops and names the next command. Add "go" as the last word to run the rest of the loop.
argument-hint: "<task> [go]"
disable-model-invocation: true
effort: high
---

# /spine-assemble — ASSEMBLE, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Task.** Find it as §2 says (Which task). Words that name no open task are a new request. No words and no open task → change nothing, and reply that the form is `/spine-assemble <task>`.
2. **Run ASSEMBLE** as §4 says, every step. It changes no code.
   - The request is only a question → answer it (the skip lane) and write no state.
   - The task already has state → this is a resume (§11) that runs ASSEMBLE again and rewrites `context.md`. Keep the baseline that was recorded before any code changed, leave `scope.md` alone, and write no second line in the request log.
3. **Stop.** Set `stage: DISCUSS` in `STATE.md`. Reply with the lane and why, what the task touches, and the list of what is still unknown. End with the next command: `/spine-discuss`. When the lane is express, name `/spine-express` as well, as the lighter way.

**`go` as the last word:** do not stop at step 3. Continue with the rest of the loop in the lane picked. In the full and the risky lane the gate (§5) still stops and asks.
