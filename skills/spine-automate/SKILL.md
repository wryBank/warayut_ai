---
name: spine-automate
description: SPINE command, typed by the user as /spine-automate. Turns manual test cases into automated tests through the SPINE loop — reads the cases and the project, asks only what they leave open in one round, writes the tests, runs them and reports case by case.
argument-hint: "<file with the manual cases, or the cases pasted> [web | simulator | both]"
disable-model-invocation: true
---

# /spine-automate — manual cases into automated tests

Words after the command: `$ARGUMENTS` (a tool that does not fill this in leaves a placeholder; then take the words from what the user typed).

**Read SPINE first:** `.claude/SPINE.md` in this project if it exists, otherwise `~/.claude/SPINE.md`. This command is an entry point described in its §2 (Commands). It adds no rule and removes none.

Then read the `automate-manual-cases` skill (`.claude/skills/automate-manual-cases/SKILL.md` in this project, otherwise under `~/.claude/skills/`) and follow its seven steps inside the loop. If the skill is not installed, say so and stop: this command has no steps of its own.

1. **The cases.** The words are a path to a file of manual cases, the cases themselves, or the name of an open task this command started. No words, or a path that does not exist → change nothing, and reply that the form is `/spine-automate <file or cases>`. Words that name where the tests should run (`web`, `simulator`, `both`, a browser or a device) are the answer to the skill's target question; it is then not asked again.
2. **ASSEMBLE (§4)** as usual, with the skill's steps 1–3 as part of it: read the cases, read the project and its tests, record the baseline, give every case a verdict. Write the case table to `context.md`. No test is written yet.
3. **The lane is decided by the task (§1).** Tell the user which lane and why.
   - Tests that change no product file, with nothing unclear, fit the express lane.
   - A case that needs a product change, a test setup the project does not have, or test data in a risk area makes it full or risky.
4. **Ask before writing.** The questions of the skill's step 4 are asked in one round: at the gate (§5) together with the gate's own questions in the full and the risky lane, or as the express lane's one round before EXECUTE. When nothing is open in the express lane, say so and go on. The gate itself is never skipped.
5. **EXECUTE and VERIFY** as §7 and §8 say, with the skill's steps 5–7. The tester role writes and runs the tests. Product code is not changed unless the answers allow it.
6. **Report** as §8 says, with the skill's case table in it: every case, its verdict, its test and its result, the findings, and what is still to be tested by hand. The end action is the gate's answer, or the express end action of §1.
