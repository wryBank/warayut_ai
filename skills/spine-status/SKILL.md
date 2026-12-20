---
name: spine-status
description: SPINE command, typed by the user as /spine-status. Read-only. Shows every SPINE task that has state in this project (stage, lane, whether the gate has passed, age, the next command to type) and the proposals made in the request log. Changes no file.
argument-hint: "[task]"
disable-model-invocation: true
---

# /spine-status — where each task stands

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**This command only reads.** It writes no file, updates no `STATE.md`, runs no test, and calls no outside system. The rules it reports by are in SPINE.md (`.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`), §2 (Commands) and §11.

1. **Find the state.** Look for `.STATE/` in this project. With words after the command, report only the task they name.
2. **For each task folder, report one row:**
   - task (the folder's name and the `task:` line), lane, `stage`
   - gate: passed on `<date>` when `artifacts/scope.md` exists, otherwise not passed
   - age: the `updated` date, marked **stale** when it is older than the limit of §11 or when the branch or HEAD no longer matches the recorded preflight
   - next command: the command of the stage `stage` names. Check it against the files: a stage needs what §12 lists in its Needs column. When a needed file is missing, say so, and name the command of the earliest missing stage instead. For `stage: DONE`, name `/spine-retro`, and `/spine-followup` when the task has a `scope.md` (an express task has none). For a stale task, say that its next command will first ask: continue, start over or discard.
3. **State in another shape** (no `STATE.md`, or files directly under `.STATE/` instead of in a task folder) → report what is there, and say it is not in the shape of §11. Do not move or rewrite it.
4. **Request log.** If `.STATE/requests.md` exists, report how many tasks it holds and each `command:` and `suggested:` line.
5. **Nothing found** → say there is no SPINE state in this project, and that `/spine <task>` starts a task.
