---
name: command-shape
description: How a command of a project's own is written for MAINQUEST. The name check, the questions, the shape of the file and the rules it must keep. Loaded by /mainquest:new-command, and by INSPECT when MAINQUEST writes a command itself for a kind of quest that keeps coming back. Do not act on it otherwise.
---

# How a project command is written

This skill is loaded by `/mainquest:new-command`, which passes on the words the user typed after it, and by INSPECT when MAINQUEST writes a command itself (last section but one). Do not act on it for any other reason.

The first word is the name. The rest says what the command does. Neither given → change nothing, and reply that the form is `/mainquest:new-command <name> <what it does>`.

A command is one file: `<project>/.claude/skills/<name>/SKILL.md`. The user then types `/<name>`. This skill writes that one file and nothing else.

## Step 1 — Check the name

- Lowercase letters, digits and hyphens only.
- Not the name of one of MAINQUEST's own commands: `run`, `scout`, `brief`, `strat`, `raid`, `inspect`, `debrief`, `status`, `solo`, `followup`, `review`, `automate`, `new-command`. The two would be told apart only by the `mainquest:` in front.
- Not taken. Look in `<project>/.claude/skills/` and `<project>/.claude/commands/`, and in the skills and commands this session lists (that covers the ones kept on the machine).
- Not the name of a command built into the tool. In Claude Code these include `plan`, `status`, `resume`, `review`, `verify`, `init`, `help`, `clear`, `ship` and `steward`; the list changes, so prefer a name that starts with a word of the project's own.

A name that fails → write nothing. Say why, and offer two names that pass.

## Step 2 — Ask, in one round, only what the words did not say

1. **Does the command change code?** (yes: it starts MAINQUEST / no: it only reads or reports)
2. **What are its steps**, in order, and what does the user type after the name (an issue key, a package, a path)?
3. **May the agent start it on its own** when a request matches, or only when the user types it? Default: only when typed.

Ask with options where the tool allows. Skip every question the words already answer.

## Step 3 — Write the file

Use this shape. Keep it short: a command names the steps of one kind of quest. It is not a second copy of MAINQUEST.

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
This is a code-changing quest. Read MAINQUEST first (the reminder at the start of the session names its file) and run its loop, in the lane SCOUT picks, with the request below. The steps are how this kind of quest is done here. They are input to SCOUT and STRAT. They are not ready-check answers.

**Request:** <the kind of quest>, for <the words after the command>.

**Steps this kind of quest follows:**
1. <step>
2. <step>

**Check before reporting done:** <the command to run, and what it must show>
```

Leave the line `disable-model-invocation: true` out only when the user answered that the agent may start the command on its own. For a command that changes no code, leave the MAINQUEST paragraph out and write the steps and what the reply must contain.

## Rules for every command written here

- **A command is an entry point, never a way around MAINQUEST.** One that changes code goes through the loop: the lane is picked by SCOUT, and in the party and the risky lane the ready check asks a person every time.
- **A command carries steps and facts. It never carries ready-check answers.** Never write "skip the ready check", "do not ask", a fixed end action (commit, push, merge, deploy), or any line that loosens MAINQUEST core (MAINQUEST §3). If the user asks for one, leave it out and say why.
- **No secrets, no customer data, no person's name** in the file.
- **Write for the project, not for one quest:** what changes between uses comes from the words after the command.
- **Never commit the file.** Leave it uncommitted and say so.

## When MAINQUEST writes the command itself

MAINQUEST's INSPECT writes a command without anyone typing this one, when the same kind of quest has come up three times and its four tests hold (MAINQUEST §8). Then:

- **Name:** choose one yourself that passes step 1. Start it with a word of the project's own when a plain name could collide.
- **Step 2 is skipped. Ask nothing.** The answers come from the quests: the command changes code (those quests went through MAINQUEST); its steps are the ones the quests actually followed; what the user types after the name is what differed between them; only the user starts it.
- **Step 3 as written**, always with `disable-model-invocation: true`, and always in the project, never on the machine.
- **The rules below hold in full.** A standing instruction the user repeated in those quests that skips the ready check, fixes an end action or loosens MAINQUEST is left out of the file, and the report says so.
- **Log line:** `command: <name> · <date> · written by MAINQUEST`.
- If no name passes, or the steps cannot be written without guessing, write nothing and let the report carry the proposal instead.

## Step 4 — Report

Reply with the path of the file, the line to type (`/<name> ...`), and that the file is uncommitted and is the user's to commit. Add the line `command: <name> · <date>` to `.mainquest/history.md` (create the file when it is missing), so MAINQUEST does not propose a command for this kind of quest again.

To put the command on the machine instead of in the project, the user says so in the words after the command. Then write it under `~/.claude/skills/<name>/`.
