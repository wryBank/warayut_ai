---
name: run
description: MAINQUEST command, typed by the user as /mainquest:run. Runs the whole MAINQUEST loop for one quest (SCOUT, the ready check at BRIEF, STRAT, RAID, INSPECT, the final report), or resumes the one open quest when no quest is named.
argument-hint: "[quest]"
disable-model-invocation: true
---

# /mainquest:run — the whole loop

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Load MAINQUEST first:** the `mainquest:core` skill, with the Skill tool, unless it is already loaded in this conversation. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **No words.** One open quest in `.mainquest/` → resume it (§11). Several → list each with its stage and stop. None → change nothing, and reply that the form is `/mainquest:run <quest>`.
2. **Words that name an open quest** (its folder in `.mainquest/`, or its issue key) → resume that quest (§11).
3. **Any other words are a new request.** Start at SCOUT (§4).
4. **Run the loop as MAINQUEST describes it**, in the lane SCOUT picks, and tell the user the lane and why. A question is simply answered (the skip lane). The party and the risky lane stop at the ready check (§5), and after it they run to the final report without asking again.

The ready check is never skipped, and no step is taken that nothing authorized (§13).
