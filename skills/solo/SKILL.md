---
name: solo
description: MAINQUEST command, typed by the user as /mainquest:solo. Runs the solo lane whole for one small quest (one file, no shared interface, no risk area) with no ready check. A quest that turns out larger becomes a party quest and stops at the ready check.
argument-hint: "<quest>"
disable-model-invocation: true
---

# /mainquest:solo — the solo lane

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Load MAINQUEST first:** the `mainquest:core` skill, with the Skill tool, unless it is already loaded in this conversation. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Quest.** The words are the request, or name an open quest that SCOUT already prepared (then SCOUT is not repeated). No words and no such quest → change nothing, and reply that the form is `/mainquest:solo <quest>`.
2. **Run the solo lane** as §1 says: SCOUT → RAID → light INSPECT → TURN-IN. There is no ready check. If anything is unclear, ask all of it in one round before RAID.
3. **The command does not decide the lane. The quest does.** Check the limits of §1 at SCOUT and again while working: one file (test files don't count), no shared interface, no risk area. When the quest does not fit, it is a party or a risky quest: say so, and continue as that lane, which means stopping at the ready check (§5) before any more code is written.
4. **End action:** the solo end action of §1. A push or a pull request happens only when the user's own words for this quest name it and the charter's End actions allowed includes it.
5. **Report** as §8 says, the repeated-request note included.
