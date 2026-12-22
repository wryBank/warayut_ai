---
name: bump-dependency
description: Updates one dependency of this project to a given version, through the MAINQUEST loop. Type /bump-dependency <package> <version>.
argument-hint: "<package> <version>"
disable-model-invocation: true
---

# /bump-dependency — update one dependency

Words after the command: `$ARGUMENTS`

This is a code-changing quest. Read MAINQUEST first (`.claude/MAINQUEST.md` in this project if it exists, otherwise `~/.claude/MAINQUEST.md`) and run its loop, in the lane SCOUT picks, with the request below. The steps are how this kind of quest is done here. They are input to SCOUT and STRAT. They are not ready-check answers.

**Request:** update one dependency to the version named, for the package and version after the command.

**Steps this kind of quest follows:**
1. Read the package's changelog between the version in use and the version named. List the breaking changes that touch code in this project.
2. Change the version in the manifest, and refresh the lock file with the project's own tool.
3. Fix the call sites the breaking changes touch. Change nothing else.
4. Run the project's test command.

**Check before reporting done:** the test command passes with the same counts as the baseline, or better, and the lock file holds exactly one version of the package.
