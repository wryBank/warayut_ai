---
name: spine-review
description: SPINE command, typed by the user as /spine-review. Runs the pr-review add-on lane on an existing pull request, as the lane's file says. Works only when the project's profile switches that lane on with a person's name and a date; otherwise it does nothing and says how to switch it on.
argument-hint: "<pull request link, or repository and number> [review only]"
disable-model-invocation: true
---

# /spine-review — the PR-review lane

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

1. **Pull request.** No link and no repository with a number → change nothing, and reply that the form is `/spine-review <pull request>`.
2. **The lane must be switched on.** Read the profile (`.claude/SPINE.profile.md`). Under its Add-on lanes heading there must be a row for `pr-review` with the name of the person who switched it on and the date, and the lane's file must exist (`lanes/pr-review.md` next to `SPINE.md`).
   - Not so → change nothing, and call nothing on the code host. Reply that the lane is off, and that a person switches it on by adding that row, with their name and the date, to the profile. Typing this command does not switch it on.
3. **Run the lane** exactly as its file says, with the profile's extras for its steps. "Review only" among the words → the review step alone; nothing is changed.
4. **Outward-facing steps:** only the ones the lane's file names (§1): pushing a branch the lane created, and opening a pull request. The reviewed pull request is never pushed to.
