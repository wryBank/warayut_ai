---
name: scout
description: MAINQUEST command, typed by the user as /mainquest:scout. Runs the SCOUT stage alone for one quest (pending state, charter, gear check, survey, baseline, lane, quest history), then stops and names the next command. Add "go" as the last word to run the rest of the loop.
argument-hint: "<quest> [go]"
disable-model-invocation: true
effort: high
---

# /mainquest:scout — SCOUT, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Load MAINQUEST first:** the `mainquest:core` skill, with the Skill tool, unless it is already loaded in this conversation. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Quest.** Find it as §2 says (Which quest). Words that name no open quest are a new request. No words and no open quest → change nothing, and reply that the form is `/mainquest:scout <quest>`.
2. **Run SCOUT** as §4 says, every step. It changes no code.
   - The request is only a question → answer it (the skip lane) and write no state.
   - The quest already has state → this is a resume (§11) that runs SCOUT again and rewrites `findings.md`. Keep the baseline that was recorded before any code changed, leave `decisions.md` alone, and write no second line in the quest history.
3. **Stop.** Set `stage: BRIEF` in `status.md`. Reply with the lane and why, what the quest touches, and the list of what is still unknown. End with the next command: `/mainquest:brief`. When the lane is solo, name `/mainquest:solo` as well, as the lighter way.

**`go` as the last word:** do not stop at step 3. Continue with the rest of the loop in the lane picked. In the party and the risky lane the ready check (§5) still stops and asks.
