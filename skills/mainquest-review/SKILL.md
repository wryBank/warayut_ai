---
name: mainquest-review
description: MAINQUEST command, typed by the user as /mainquest-review. Runs the pr-review side quest on an existing pull request, as the lane's file says. Works only when the project's charter switches that lane on with a person's name and a date; otherwise it does nothing and says how to switch it on.
argument-hint: "<pull request link, or repository and number> [review only]"
disable-model-invocation: true
---

# /mainquest-review — the PR-review lane

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read MAINQUEST first:** `.claude/MAINQUEST.md` in this project if it exists, otherwise `~/.claude/MAINQUEST.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Pull request.** No link and no repository with a number → change nothing, and reply that the form is `/mainquest-review <pull request>`.
2. **The lane must be switched on.** Read the charter (`.claude/MAINQUEST.charter.md`). Under its Side quests heading there must be a row for `pr-review` with the name of the person who switched it on and the date, and the lane's file must exist (`sidequests/pr-review.md` next to `MAINQUEST.md`).
   - Not so → change nothing, and call nothing on the code host. Reply that the lane is off, and that a person switches it on by adding that row, with their name and the date, to the charter. Typing this command does not switch it on.
3. **Run the lane** exactly as its file says, with the charter's extras for its steps. "Review only" among the words → the review step alone; nothing is changed.
4. **Outward-facing steps:** only the ones the lane's file names (§1): pushing a branch the lane created, and opening a pull request. The reviewed pull request is never pushed to.
