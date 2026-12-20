---
name: onboard-me
description: Onboards a project to SPINE by writing its profile. Reads the whole project (read-only, through code-reader agents), assesses its structure, tests and risk areas, drafts .claude/SPINE.profile.md with evidence for every line, asks the user only what the code cannot answer, and writes the file after they confirm. Trigger on /onboard-me, when a project has no SPINE profile and the user wants one, when the user asks to review or refresh an existing profile, and from SPINE's ASSEMBLE stage when full or risky work starts in a project that has no profile.
effort: high
---

# Onboard me

Give a project a SPINE profile. The user should answer only what cannot be read from the code.

The profile is `<project>/.claude/SPINE.profile.md`. Its nine headings and every slot are described in `SPINE.profile.template.md`, which sits next to `SPINE.md`. If you cannot find that file, use the headings listed under step 3.

## Rules of this skill

- **Change no code.** The only file this skill writes is the profile, and only at step 5.
- **Never guess how the project behaves.** A claim about the code comes from a file that was opened.
- **Report coverage as a fact.** Say what was read in full, what was sampled and what was skipped.
- **Never write a line that loosens SPINE core.** A profile adds and tightens.
- **Never commit the profile** unless the user allowed it.

## Effort

- Step 1, the reading, is done by `code-reader` agents: a mid-tier model at medium effort.
- Steps 2–6 — assessing, drafting, asking, writing, checking — run at high reasoning effort. If this session is below high and you cannot raise it, continue, and tell the user before step 2 (when SPINE called this skill: at ASSEMBLE step 5).

## Step 1 — Read the whole project

Read-only. Split the repository by top-level directory (or by package, in a repository of packages) and give each part to a `code-reader` agent, in parallel. Ask each one for: what the part is for, its entry points, how it depends on the other parts, where its tests are, the conventions it follows, anything that looks like a risk area, and its coverage. Each returns conclusions with `file:line`.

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

1. **Shape** — the parts of the system, and where a clean line between builders could be drawn (paths that rarely change together). "There is no clean line — one builder" is a valid answer.
2. **Test health** — run the test command you found and record the real counts: passed, failed, skipped, and the time taken. If it cannot run, say exactly why. Do not install anything or change the environment to make it run.
3. **Risk areas found** — paths that handle access control, money, migrations, or personal or customer data, or that send data to an outside system.
4. **Process gaps** — no tests, no CI, no lint, no documented conventions, no way to run it locally.
5. **Readiness per lane** — what works today for express, full and risky, and what is missing for each.

## Step 3 — Draft the profile

Fill every slot you can, and tag each line:

- `[found]` — read from a file. Add the `file:line`.
- `[guess]` — inferred. Say from what.

The nine headings, in order:

1. **Project facts** — stack; commands for the whole test suite, one part of it, lint, build and local run; the eval command, case set and pass threshold
2. **Roles** — role → agent, and the paths each builder owns
3. **Sources** — intake (issue tracker), knowledge in, knowledge out, project rule files
4. **Code host and end actions** — host, main branch, branches never touched, end actions allowed, the express end action, commit message format, work branch name, the push and draft PR commands
5. **Risk areas** — paths or keywords that force the risky lane
6. **Stage extras** — extra steps, gate questions, stop conditions and scaffolding commands, per stage
7. **Add-on lanes** — lanes switched on, by whom, on which date
8. **Tightened limits** — loop limit, express limit, state age, effort per stage, RETRO on or off, commands written from repeated requests on or off, the code reader's model and effort
9. **Lessons** — approved lessons; `none` for a new profile

A slot with no evidence is left empty for step 4. Never fill it with a default that looks like a finding.

## Step 4 — Ask

Every `[guess]` and every empty slot becomes a question. Ask with options, up to 4 questions per round, the recommended option first, related questions together. Show the evidence behind each recommendation.

These usually cannot be read from the code:

- how to split the builders, or whether to split at all
- which end actions are allowed, and which branches are never touched
- where work comes from and where knowledge is kept
- risk areas the code does not reveal (a contractual rule, a fragile customer)
- whether there is an eval set, and its pass threshold
- which add-on lanes to switch on — a lane without a gate is the user's decision, recorded with their name and the date

Do not ask what you already found. Show `[found]` lines for confirmation in one block, not one question each.

## Step 5 — Write

Only after the user confirms. Write `<project>/.claude/SPINE.profile.md` with `spine: <n>` matching the `spine-version` line in `SPINE.md`. Remove the `[found]` and `[guess]` tags and write `none` in slots that do not apply. If a profile already exists, show the difference and confirm before replacing it.

Do not commit it unless the user said so. Tell them the file is new and uncommitted.

## Step 6 — Check

Before reporting, confirm each of these:

- No line loosens SPINE core: no higher loop limit, no exception to the gate, no risk area or stop condition removed, no VERIFY step skipped, no effort below core's (the code reader's model and effort excepted), an express end action no further than `commit locally`, and no switched-on lane file that names a step SPINE §1 forbids or allows more loops than SPINE §9.
- The builders' paths do not overlap, and together they cover the code.
- Every slot has a value or `none`.
- Every command in Project facts is one you ran or read. None is invented.
- Every add-on lane listed has a name and a date.

Then report: the assessment from step 2, the coverage from step 1, what was written and where, and what the user may want to fix first (from the process gaps).

## When SPINE calls this skill during a task

SPINE's ASSEMBLE stage calls this skill when full or risky work starts in a project with no profile. There is still one gate.

- Steps 1–3 run inside ASSEMBLE.
- The questions of step 4 are **not asked now**. They join the task's gate and are asked first, before the task's own questions.
- The gate's closing question presents the profile draft, and passing the gate is the confirmation step 5 needs.
- Steps 5–6 run as soon as the gate passes. The task then continues under the new profile; gate questions the profile adds apply from the next task.

Express and follow-up work in a project with no profile does not call this skill. It runs on core's defaults, and the final report recommends running `/onboard-me`.
