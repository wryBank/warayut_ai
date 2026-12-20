---
name: bump-dependency
description: Updates one dependency of this project to a given version, through the SPINE loop. Type /bump-dependency <package> <version>.
argument-hint: "<package> <version>"
disable-model-invocation: true
---

# /bump-dependency — update one dependency

Words after the command: `$ARGUMENTS`

This is a code-changing task. Read SPINE first (`.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`) and run its loop, in the lane ASSEMBLE picks, with the request below. The steps are how this kind of task is done here. They are input to ASSEMBLE and PLAN. They are not gate answers.

**Request:** update one dependency to the version named, for the package and version after the command.

**Steps this kind of task follows:**
1. Read the package's changelog between the version in use and the version named. List the breaking changes that touch code in this project.
2. Change the version in the manifest, and refresh the lock file with the project's own tool.
3. Fix the call sites the breaking changes touch. Change nothing else.
4. Run the project's test command.

**Check before reporting done:** the test command passes with the same counts as the baseline, or better, and the lock file holds exactly one version of the package.
