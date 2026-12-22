---
name: followup
description: MAINQUEST command, typed by the user as /mainquest:followup. Runs the follow-up lane, a further change to a quest that was already delivered and whose decisions.md still exists, inside the scope a person approved then. A change outside that scope becomes a party quest and stops at the ready check.
argument-hint: "[quest] <instruction>"
disable-model-invocation: true
---

# /mainquest:followup — a further change inside an approved scope

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Load MAINQUEST first:** the `mainquest:core` skill, with the Skill tool, unless it is already loaded in this conversation. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Instruction.** No words → change nothing, and reply that the form is `/mainquest:followup <instruction>`.
2. **Quest.** A leading word that names a quest folder in `.mainquest/` picks that quest. Otherwise take the one quest whose `artifacts/decisions.md` exists. Several such quests and none named → list them and stop.
3. **Needs `artifacts/decisions.md`.** No quest has one → change nothing. Reply that there is no approved scope to follow up on, and name `/mainquest:run <quest>`.
4. **Run the follow-up lane** as §1 says: SCOUT steps 0–2 → append the instruction to `decisions.md` under a dated `follow-up` heading → RAID → INSPECT → TURN-IN. The stale check of §11 applies.
5. **Stay inside the scope.** When the instruction would need a ready-check answer changed, it is not a follow-up: say so, and continue as a party quest, which stops at the ready check (§5) before any code is written.
6. **End action:** the one approved at the ready check then, on the same branch. Nothing more.
