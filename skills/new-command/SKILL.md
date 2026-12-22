---
name: new-command
description: MAINQUEST command, typed by the user as /mainquest:new-command. Writes a new command of the user's own for this project, as one skill file that can then be typed as /<name>. Checks that the name is free, asks at most one round of questions, and leaves the file uncommitted. A command made this way can never skip the MAINQUEST ready check or loosen MAINQUEST.
argument-hint: "<name> <what it does>"
disable-model-invocation: true
---

# /mainquest:new-command — add a command of your own

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

Load the `mainquest:command-shape` skill with the Skill tool and follow its steps 1 to 4 with these words. That skill holds the name check, the questions, the shape of the file and the rules; this command has no steps of its own. If the skill cannot be loaded, write nothing and say so.
