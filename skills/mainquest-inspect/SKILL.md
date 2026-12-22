---
name: mainquest-inspect
description: MAINQUEST command, typed by the user as /mainquest-inspect. Runs the INSPECT stage alone for a quest that has been built (tests, eval, reviews), then performs the end action the ready check chose and sends the final report, or names the stage to go back to when it finds problems. Does nothing when the ready check has not passed or nothing was built. Add "go" as the last word to fix findings in the same run.
argument-hint: "[quest] [go]"
disable-model-invocation: true
---

# /mainquest-inspect — INSPECT, the end action and the final report

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read MAINQUEST first:** `.claude/MAINQUEST.md` in this project if it exists, otherwise `~/.claude/MAINQUEST.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Quest.** Find it as §2 says (Which quest), and start as a resume does (§11).
2. **Needs `artifacts/decisions.md` and `artifacts/build.md`.** Either one missing → change nothing. Reply with what is missing and the command to type first: `/mainquest-brief` when the ready check has not passed, `/mainquest-raid` when nothing was built (or the earlier command, when an earlier file is missing too).
3. **Run INSPECT** as §8 says: every check in its order, with real results as counts.
4. **Findings that send the work back** (§9) → perform no end action. Add one wipe to `wipe_count`, set `stage` to the stage §9 names, write the findings to `proof.md`, and end with that stage's command (`/mainquest-raid`, `/mainquest-strat`, `/mainquest-scout` or `/mainquest-brief`). When this would be a third wipe, start none: say why the work is not converging, and name no command.
5. **Clean** → perform the end action the ready check chose and nothing more, then send the final report of §8, the repeated-request note included. Set `stage: DONE`. Name `/mainquest-followup` for a further change inside the same scope.

**`go` as the last word:** at step 4, do not stop. Go back and fix in the same run, as §9 says, within its limit of two wipes.
