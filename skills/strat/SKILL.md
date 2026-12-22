---
name: strat
description: MAINQUEST command, typed by the user as /mainquest:strat. Runs the STRAT stage (planning) alone for a quest whose ready check has passed, writes the plan, blueprint.md, then stops and names the next command. Does nothing when the ready check has not passed. Add "go" as the last word to run the rest of the loop.
argument-hint: "[quest] [go]"
disable-model-invocation: true
---

# /mainquest:strat — STRAT, alone

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Load MAINQUEST first:** the `mainquest:core` skill, with the Skill tool, unless it is already loaded in this conversation. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Quest.** Find it as §2 says (Which quest), and start as a resume does (§11).
2. **Needs `artifacts/decisions.md`.** Missing → the ready check has not passed: change nothing, and do not run the ready check from here. Reply with what is missing and the command to type first: `/mainquest:scout <quest>` when there is no `findings.md`, otherwise `/mainquest:brief`.
3. **Run STRAT** as §6 says, inside the ready-check answers, and write `blueprint.md`. Ask nothing: what `decisions.md` does not cover is decided and recorded as an assumption. When `blueprint.md` already exists, plan again and replace it; when code for this quest has already been written, that is one wipe (§9), and it is counted in `status.md`.
4. **Stop.** Set `stage: RAID` in `status.md`. Reply with the plan in short and the assumptions taken. End with the next command: `/mainquest:raid`.

**`go` as the last word:** do not stop at step 4. Run RAID and INSPECT to the final report.
