---
name: enlist
description: Onboards a project to MAINQUEST by writing its charter. Reads the whole project (read-only, through scout agents), assesses its structure, tests and risk areas, drafts .claude/MAINQUEST.charter.md with evidence for every line, asks the user only what the code cannot answer, and writes the file after they confirm. Trigger on /mainquest:enlist, when a project has no MAINQUEST charter and the user wants one, when the user asks to review or refresh an existing charter, and from MAINQUEST's SCOUT stage when party or risky work starts in a project that has no charter.
effort: high
---

# Enlist

Give a project a MAINQUEST charter. The user should answer only what cannot be read from the code.

The charter is `<project>/.claude/MAINQUEST.charter.md`. Its nine headings and every slot are described in the `mainquest:charter-template` skill: load it with the Skill tool. If you cannot find that file, use the headings listed under step 3.

## Rules of this skill

- **Change no code.** The only file this skill writes is the charter, and only at step 5.
- **Never guess how the project behaves.** A claim about the code comes from a file that was opened.
- **Report coverage as a fact.** Say what was read in full, what was sampled and what was skipped.
- **Never write a line that loosens MAINQUEST core.** A charter adds and tightens.
- **Never commit the charter** unless the user allowed it.

## Effort

- Step 1, the reading, is done by `mainquest:scout` agents: a mid-tier model at medium effort.
- Steps 2–6 — assessing, drafting, asking, writing, checking — run at high reasoning effort. If this session is below high and you cannot raise it, continue, and tell the user before step 2 (when MAINQUEST called this skill: at SCOUT step 5).

## Step 1 — Read the whole project

Read-only. Split the repository by top-level directory (or by package, in a repository of packages) and give each part to a `mainquest:scout` agent, in parallel. Ask each one for: what the part is for, its entry points, how it depends on the other parts, where its tests are, the conventions it follows, anything that looks like a risk area, and its coverage. Each returns conclusions with `file:line`.

Read these yourself, because every later step depends on them:

- manifests and lock files, build and task files
- the program's entry points
- test configuration, and the CI configuration
- lint and format configuration
- the project's instruction file, contribution guide, architecture and rule documents
- any agent or assistant configuration already in the repository
- the remotes and the recent history: `git remote -v`, `git branch -a`, `git log --oneline -30`

If the tool cannot delegate, read the parts yourself in the same order, and say so.

On a very large repository, read every part's manifest, entry points and tests, sample the rest, and report the coverage of each part.

## Step 2 — Assess

Write a short assessment. Every statement carries its evidence.

1. **Shape** — the parts of the system, and where a clean line between crafters could be drawn (paths that rarely change together). "There is no clean line — one crafter" is a valid answer.
2. **Test health** — run the test command you found and record the real counts: passed, failed, skipped, and the time taken. If it cannot run, say exactly why. Do not install anything or change the environment to make it run.
3. **Risk areas found** — paths that handle access control, money, migrations, or personal or customer data, or that send data to an outside system.
4. **Process gaps** — no tests, no CI, no lint, no documented conventions, no way to run it locally.
5. **Readiness per lane** — what works today for solo, party and risky, and what is missing for each.

## Step 3 — Draft the charter

Fill every slot you can, and tag each line:

- `[found]` — read from a file. Add the `file:line`.
- `[guess]` — inferred. Say from what.

The nine headings, in order:

1. **Project facts** — stack; commands for the whole test suite, one part of it, lint, build and local run; the eval command, case set and pass threshold
2. **Roles** — role → agent, and the paths each crafter owns
3. **Sources** — intake (issue tracker), knowledge in, knowledge out, project rule files
4. **Code host and end actions** — host, main branch, branches never touched, end actions allowed, the solo end action, commit message format, work branch name, the push and draft PR commands
5. **Risk areas** — paths or keywords that force the risky lane
6. **Stage extras** — extra steps, ready-check questions, stop conditions and scaffolding commands, per stage
7. **Side quests** — lanes switched on, by whom, on which date
8. **Tightened limits** — wipe limit, solo limit, state age, effort per stage, DEBRIEF on or off, commands written from repeated requests on or off, the scout's model and effort
9. **Lessons** — approved lessons; `none` for a new charter

A slot with no evidence is left empty for step 4. Never fill it with a default that looks like a finding.

## Step 4 — Ask

Every `[guess]` and every empty slot becomes a question. Ask with options, up to 4 questions per round, the recommended option first, related questions together. Show the evidence behind each recommendation.

These usually cannot be read from the code:

- how to split the crafters, or whether to split at all
- which end actions are allowed, and which branches are never touched
- where work comes from and where knowledge is kept
- risk areas the code does not reveal (a contractual rule, a fragile customer)
- whether there is an eval set, and its pass threshold
- which side quests to switch on — a lane without a ready check is the user's decision, recorded with their name and the date

Do not ask what you already found. Show `[found]` lines for confirmation in one block, not one question each.

## Step 5 — Write

Only after the user confirms. Write `<project>/.claude/MAINQUEST.charter.md` with `mainquest: <n>` matching the `mainquest-version` line at the top of the `mainquest:core` skill. Remove the `[found]` and `[guess]` tags and write `none` in slots that do not apply. If a charter already exists, show the difference and confirm before replacing it.

Do not commit it unless the user said so. Tell them the file is new and uncommitted.

## Step 6 — Check

Before reporting, confirm each of these:

- No line loosens MAINQUEST core: no higher wipe limit, no exception to the ready check, no risk area or stop condition removed, no INSPECT step skipped, no effort below core's (the scout's model and effort excepted), a solo end action no further than `commit locally`, and no switched-on side quest whose skill names a step MAINQUEST §1 forbids or allows more wipes than MAINQUEST §9.
- The crafters' paths do not overlap, and together they cover the code.
- Every slot has a value or `none`.
- Every command in Project facts is one you ran or read. None is invented.
- Every side quest listed has a name and a date.

Then report: the assessment from step 2, the coverage from step 1, what was written and where, and what the user may want to fix first (from the process gaps).

## When MAINQUEST calls this skill during a quest

MAINQUEST's SCOUT stage calls this skill when party or risky work starts in a project with no charter. There is still one ready check.

- Steps 1–3 run inside SCOUT.
- The questions of step 4 are **not asked now**. They join the quest's ready check and are asked first, before the quest's own questions.
- The ready check's closing question presents the charter draft, and passing the ready check is the confirmation step 5 needs.
- Steps 5–6 run as soon as the ready check passes. The quest then continues under the new charter; ready-check questions the charter adds apply from the next quest.

Solo and follow-up work in a project with no charter does not call this skill. It runs on core's defaults, and the final report recommends running `/mainquest:enlist`.
