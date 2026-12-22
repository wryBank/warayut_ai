---
name: mainquest-status
description: MAINQUEST command, typed by the user as /mainquest-status. Read-only. Shows every MAINQUEST quest that has state in this project (stage, lane, whether the ready check has passed, age, the next command to type) and the proposals made in the quest history. Changes no file.
argument-hint: "[quest]"
disable-model-invocation: true
---

# /mainquest-status — where each quest stands

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**This command only reads.** It writes no file, updates no `status.md`, runs no test, and calls no outside system. The rules it reports by are in MAINQUEST.md (`.claude/MAINQUEST.md` in this project if it exists, otherwise `~/.claude/MAINQUEST.md`), §2 (Commands) and §11.

1. **Find the state.** Look for `.mainquest/` in this project. With words after the command, report only the quest they name.
2. **For each quest folder, report one row:**
   - quest (the folder's name and the `quest:` line), lane, `stage`
   - ready check: passed on `<date>` when `artifacts/decisions.md` exists, otherwise not passed
   - age: the `updated` date, marked **stale** when it is older than the limit of §11 or when the branch or HEAD no longer matches the recorded gear check
   - next command: the command of the stage `stage` names. Check it against the files: a stage needs what §12 lists in its Needs column. When a needed file is missing, say so, and name the command of the earliest missing stage instead. For `stage: DONE`, name `/mainquest-debrief`, and `/mainquest-followup` when the quest has a `decisions.md` (a solo quest has none). For a stale quest, say that its next command will first ask: continue, start over or discard.
3. **State in another shape** (no `status.md`, or files directly under `.mainquest/` instead of in a quest folder) → report what is there, and say it is not in the shape of §11. Do not move or rewrite it.
4. **Quest history.** If `.mainquest/history.md` exists, report how many quests it holds and each `command:` and `suggested:` line.
5. **Nothing found** → say there is no MAINQUEST state in this project, and that `/mainquest <quest>` starts a quest.
