---
name: spine-new-command
description: SPINE command, typed by the user as /spine-new-command. Writes a new command of the user's own for this project, as one skill file that can then be typed as /<name>. Checks that the name is free, asks at most one round of questions, and leaves the file uncommitted. A command made this way can never skip the SPINE gate or loosen SPINE.
argument-hint: "<name> <what it does>"
disable-model-invocation: true
---

# /spine-new-command — add a command of your own

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

The first word is the name. The rest says what the command does. Neither given → change nothing, and reply that the form is `/spine-new-command <name> <what it does>`.

A command is one file: `<project>/.claude/skills/<name>/SKILL.md`. The user then types `/<name>`. This skill writes that one file and nothing else.

## Step 1 — Check the name

- Lowercase letters, digits and hyphens only.
- Not `spine` and not starting with `spine-`: those names belong to SPINE.
- Not taken. Look in `<project>/.claude/skills/`, `<project>/.claude/commands/`, `~/.claude/skills/` and `~/.claude/commands/`.
- Not the name of a command built into the tool. In Claude Code these include `plan`, `status`, `resume`, `review`, `verify`, `init`, `help`, `clear`, `ship` and `steward`; the list changes, so prefer a name that starts with a word of the project's own.

A name that fails → write nothing. Say why, and offer two names that pass.

## Step 2 — Ask, in one round, only what the words did not say

1. **Does the command change code?** (yes: it starts SPINE / no: it only reads or reports)
2. **What are its steps**, in order, and what does the user type after the name (an issue key, a package, a path)?
3. **May the agent start it on its own** when a request matches, or only when the user types it? Default: only when typed.

Ask with options where the tool allows. Skip every question the words already answer.

## Step 3 — Write the file

Use this shape. Keep it short: a command names the steps of one kind of task. It is not a second copy of SPINE.

```markdown
---
name: <name>
description: <one sentence: what it does and when to type it>
argument-hint: "<what follows the name>"
disable-model-invocation: true
---

# /<name> — <what it does>

Words after the command: `$ARGUMENTS`

<For a command that changes code:>
This is a code-changing task. Read SPINE first (`.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`) and run its loop, in the lane ASSEMBLE picks, with the request below. The steps are how this kind of task is done here. They are input to ASSEMBLE and PLAN. They are not gate answers.

**Request:** <the kind of task>, for <the words after the command>.

**Steps this kind of task follows:**
1. <step>
2. <step>

**Check before reporting done:** <the command to run, and what it must show>
```

Leave the line `disable-model-invocation: true` out only when the user answered that the agent may start the command on its own. For a command that changes no code, leave the SPINE paragraph out and write the steps and what the reply must contain.

## Rules for every command written here

- **A command is an entry point, never a way around SPINE.** One that changes code goes through the loop: the lane is picked by ASSEMBLE, and in the full and the risky lane the gate asks a person every time.
- **A command carries steps and facts. It never carries gate answers.** Never write "skip the gate", "do not ask", a fixed end action (commit, push, merge, deploy), or any line that loosens SPINE core (§3 of SPINE.md). If the user asks for one, leave it out and say why.
- **No secrets, no customer data, no person's name** in the file.
- **Write for the project, not for one task:** what changes between uses comes from the words after the command.
- **Never commit the file.** Leave it uncommitted and say so.

## When SPINE writes the command itself

SPINE's VERIFY writes a command without anyone typing this one, when the same kind of task has come up three times and its four tests hold (SPINE.md §8). Then:

- **Name:** choose one yourself that passes step 1. Start it with a word of the project's own when a plain name could collide.
- **Step 2 is skipped. Ask nothing.** The answers come from the tasks: the command changes code (those tasks went through SPINE); its steps are the ones the tasks actually followed; what the user types after the name is what differed between them; only the user starts it.
- **Step 3 as written**, always with `disable-model-invocation: true`, and always in the project, never on the machine.
- **The rules below hold in full.** A standing instruction the user repeated in those tasks that skips the gate, fixes an end action or loosens SPINE is left out of the file, and the report says so.
- **Log line:** `command: <name> · <date> · written by SPINE`.
- If no name passes, or the steps cannot be written without guessing, write nothing and let the report carry the proposal instead.

## Step 4 — Report

Reply with the path of the file, the line to type (`/<name> ...`), and that the file is uncommitted and is the user's to commit. Add the line `command: <name> · <date>` to `.STATE/requests.md` (create the file when it is missing), so SPINE does not propose a command for this kind of task again.

To put the command on the machine instead of in the project, the user says so in the words after the command. Then write it under `~/.claude/skills/<name>/`, and report where the file really landed when that folder is a link to somewhere else.
