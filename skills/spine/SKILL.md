---
name: spine
description: SPINE command, typed by the user as /spine. Runs the whole SPINE loop for one task (ASSEMBLE, the gate at DISCUSS, PLAN, EXECUTE, VERIFY, the final report), or resumes the one open task when no task is named.
argument-hint: "[task]"
disable-model-invocation: true
---

# /spine — the whole loop

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **No words.** One open task in `.STATE/` → resume it (§11). Several → list each with its stage and stop. None → change nothing, and reply that the form is `/spine <task>`.
2. **Words that name an open task** (its folder in `.STATE/`, or its issue key) → resume that task (§11).
3. **Any other words are a new request.** Start at ASSEMBLE (§4).
4. **Run the loop as SPINE.md describes it**, in the lane ASSEMBLE picks, and tell the user the lane and why. A question is simply answered (the skip lane). The full and the risky lane stop at the gate (§5), and after it they run to the final report without asking again.

The gate is never skipped, and no step is taken that nothing authorized (§13).
