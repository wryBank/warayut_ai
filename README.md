# SPINE

An operating loop for coding agents: **ASSEMBLE → DISCUSS → PLAN → EXECUTE → VERIFY**, with one human gate. Every question is asked once, at DISCUSS. After that the agent runs to the end on its own, records what it had to assume, and stops only for a short list of stop conditions.

SPINE is a set of Markdown files. It is written for Claude Code and worded so that another tool can use it too (see [Using another tool](#using-another-tool)).

## Three layers

| Layer | Answers | Who edits it | Where |
|---|---|---|---|
| **Core** | *How* the work is done: stages, the gate, rules, stop conditions | Nobody, per project | `SPINE.md` |
| **Profile** | *Who* does it here, *with what*, *connected to what* | The project's owner | `<project>/.claude/SPINE.profile.md` |
| **Add-on lanes** | Extra lanes that not every project wants | Switched on in the profile | `lanes/*.md` |

One rule keeps every project on the same floor: **a profile adds and tightens; it never loosens core.**

## What is in here

| Path | What it is |
|---|---|
| `SPINE.md` | The core loop. Read before any code change. |
| `SPINE.profile.template.md` | An empty profile with every slot explained. |
| `CLAUDE.snippet.md` | The lines that tell the agent to read SPINE. They go in your `CLAUDE.md`. |
| `lanes/pr-review.md` | Add-on lane: review an existing pull request, fix the findings on a new branch, offer them as a second pull request. |
| `agents/` | Starter agents, one per role: `orchestrator`, `analyst`, `builder`, `tester`, `reviewer`, plus `code-reader`, a read-only helper on a mid-tier model. |
| `skills/` | `onboard-me` (writes a project's profile), `ba-jobs` (the gate interview), `scrutinize` (challenge a plan or a change), `debug-mantra` (debugging discipline), `automate-manual-cases` (manual test cases into automated tests), and the commands you type: `spine` and twelve `spine-*` (see [Commands](#commands)). |
| `examples/` | Two filled-in profiles: a layered web application with two builders, and a single-package command-line tool. Plus `commands/bump-dependency`, a command of your own to copy. |
| `hooks/spine-reminder.json` | An optional hook that reminds the agent to read SPINE before every code edit. |
| `install.sh` | Installs for one machine or into one project. |

## Install

```bash
git clone <repository-url> spine
cd spine
```

Then pick one mode, or use both.

**For this machine** — one copy, used by every project:

```bash
./install.sh --global
```

Links `SPINE.md`, the profile template, the lanes, each agent and each skill into `~/.claude/`. Updating this checkout updates every project at once.

**For one project** — the project carries its own copy, and the team gets it through git:

```bash
./install.sh --project /path/to/project
```

Copies the same files into `<project>/.claude/` and adds `.STATE/` to the project's `.gitignore`.

Both modes:

- Never replace something that already exists. Such items are listed as `skip`. Re-run with `--force` to replace them; each replaced item is moved to `.claude/.spine-backup-<timestamp>/` first.
- Never edit your `CLAUDE.md` (`~/.claude/CLAUDE.md` for the machine; the project's `CLAUDE.md` or `.claude/CLAUDE.md` for a project). If you have none, one is created from `CLAUDE.snippet.md`. If you have one that does not mention SPINE, the script tells you what to add.
- If `agents/` or `skills/` in the destination is itself a link to somewhere else, the script leaves it alone and says so.

When both a machine copy and a project copy exist, `CLAUDE.snippet.md` tells the agent to read the project's `SPINE.md`. For agents and skills with the same name in both places, your tool decides which one wins. In Claude Code, at the time of writing, a project agent wins over a personal one, and a personal skill wins over a project one. Check your version's documentation.

## Give a project a profile

A project with no profile still works: express work runs on core's defaults, and the first larger task runs `onboard-me` for you and folds its questions into the gate.

To do it up front, open the project and run:

```
/onboard-me
```

It reads the whole project, assesses it, drafts the profile with evidence for every line, asks only what the code cannot answer, and writes `.claude/SPINE.profile.md` after you confirm.

You can also copy `SPINE.profile.template.md` and fill it in by hand. The two files in `examples/` show what a finished one looks like.

## How the pieces fit

```
SPINE.md ── the loop, and where a human decides
   │
   ├── ASSEMBLE   orchestrator   pending state · profile · preflight · intake · code-reader · baseline · lane
   ├── DISCUSS    analyst        ba-jobs + scrutinize — THE GATE, every question asked here
   ├── PLAN       analyst        scrutinize (notice, no wait)
   ├── EXECUTE    orchestrator → builder(s)   (stop conditions only)
   ├── VERIFY     tester · reviewer           tests · eval · review · challenge · security → final report
   ├── RETRO      optional       proposes changes to the profile
   └── add-on lanes              only those the profile switched on
```

Lanes decide how much of the loop a task gets:

| Lane | For | Gate |
|---|---|---|
| skip | Questions, explanations, finding a file | — |
| express | One file, no shared interface, not a risk area | none (one round of questions if needed) |
| full | Several files, a new feature, an interface change | at DISCUSS |
| risky | Anything in a risk area | at DISCUSS, plus security review and a rollback plan |
| follow-up | A further change inside a scope that was just approved | none (the approved scope applies) |
| add-on | Whatever a switched-on lane covers | as the lane says |

Per-task state lives in `<project>/.STATE/<task>/` and is not committed. `artifacts/scope.md` appears **only after the gate passes**, so no `scope.md` means nothing has been approved yet.

## Commands

You do not need a command to use SPINE: hand the agent a task and it runs the loop. The commands are for when you want to say exactly which part runs. In Claude Code each one is a skill you type as `/<name>`; only you can start one, the agent never does.

| Type | What runs | Needs first |
|---|---|---|
| `/spine <task>` | The whole loop, in the lane the task calls for | — |
| `/spine-assemble <task>` | ASSEMBLE: reads the project and the task, picks the lane, changes no code | — |
| `/spine-discuss` | The gate: every question, then your go-ahead | `/spine-assemble` |
| `/spine-plan` | PLAN | the gate passed |
| `/spine-execute` | EXECUTE: the code is written | the gate passed, and a plan |
| `/spine-verify` | VERIFY, then the end action you chose at the gate, then the final report | something built |
| `/spine-retro` | RETRO: what this run says the profile should change | a finished task |
| `/spine-status` | Nothing. Shows each task, its stage and the next command to type | — |
| `/spine-express <task>` | The express lane, whole, for a one-file task | — |
| `/spine-followup <instruction>` | A further change inside a scope you already approved | a delivered task |
| `/spine-review <pull request>` | The PR-review lane | the lane switched on in the profile |
| `/spine-automate <file or cases>` | Turns manual test cases into automated tests | — |
| `/spine-new-command <name> <what it does>` | Writes a command of your own | — |

How they behave:

- **A stage command runs one stage and stops.** It tells you what it produced and which command comes next. Add `go` as the last word (`/spine-plan go`) to run the rest of the loop from there.
- **A stage that is not ready does nothing.** `/spine-execute` before the gate has passed writes no code: it tells you what is missing and which command to type first.
- **No command skips the gate.** `/spine-express` on a task that turns out larger becomes a full task and stops at the gate.
- **With no task named**, a command takes the one open task. With several, it lists them.

The rules are in `SPINE.md` §2 and §12. In a tool without typed commands, ask for the same thing in words ("run only PLAN for the export task"); the rules are the same.

### Automate manual test cases

Give it the cases a person runs by hand, as a file or pasted:

```
/spine-automate docs/manual-cases.md
```

What happens, in order:

1. It reads the cases and the project: the test suite you have, the code each case exercises, the tests that already cover a case.
2. It gives every case a verdict: automate (at the lowest level that proves it: logic, integration or end-to-end), already covered, needs an answer, needs setup, needs a product change, or stays manual.
3. **It asks before it writes**, once, and only what the cases and the code left open: an expected result that is missing or vague, where test data comes from, whether to add a test setup the project lacks, what to do with a test that fails on today's code.
4. It writes one test per case in your suite's own style, with the case id in the test, runs them, and checks that each one can fail.
   - A case about the screen runs on a real target: a browser, a simulator or an emulator. When the project and this machine offer more than one, it asks which, or all of them; you can also say it up front: `/spine-automate docs/manual-cases.md simulator`.
   - It starts what the run needs (the server, the simulator), waits until that is ready, and stops only what it started. It installs nothing: a target whose tools are missing is reported as not run.
5. It reports one row per case. A case that fails on today's code is reported as a finding: it does not change your product code to make a test pass.

A case needs an id, steps and an expected result; cases without an id are numbered `M1`, `M2`… A plain list works:

```
M1 — Export with no orders
Steps: run the export on an empty order list
Expected: the output is the header row only
```

Without SPINE the skill works on its own: ask the agent to automate the cases, or type `/automate-manual-cases`.

### Add a command of your own

A command is one file: `.claude/skills/<name>/SKILL.md` in your project (or under `~/.claude/skills/` for every project on the machine). After that you type `/<name>`.

The quick way:

```
/spine-new-command bump-dependency update one dependency to a given version and run the tests
```

It checks that the name is free, asks at most one round of questions, writes the file and leaves it uncommitted for you to review.

By hand: copy `examples/commands/bump-dependency/` into your project's `.claude/skills/`, rename the folder, and change `name`, `description` and the steps. Three things to keep:

1. **A command that changes code starts SPINE.** Keep the paragraph that tells the agent to read `SPINE.md` and run the loop. The steps in your file are input to the plan. They are not gate answers.
2. **A command cannot loosen SPINE.** "Skip the gate", "do not ask" or a fixed "then push" in a command file has no effect, the same as in a profile.
3. **Pick a name nothing else uses**: not `spine` or `spine-*`, not a built-in command of your tool, not an existing skill. A prefix of your project's own is the safe choice.

`disable-model-invocation: true` in the file's header means only you can start the command. Remove that line if the agent may start it on its own when a request matches.

### SPINE notices what you repeat

Each task leaves one line in `.STATE/requests.md`: the date, the lane, the kind of task, and any standing instruction you gave ("run the linter first"). It never holds your full text, and it is not committed.

When the same thing has come up three times, SPINE decides at the end of that task what the repeated thing should become, and acts on it:

| What repeats | What SPINE does |
|---|---|
| The same kind of task, done by the same steps, where only a few typed values differ | **Writes the command for you**: one file in `.claude/skills/<name>/`, uncommitted. The report tells you the path and the line to type |
| The same kind of task, but it cannot tell whether one set of steps fits | Proposes a command in the report, with the `/spine-new-command ...` line to type |
| The same instruction about how to work | Proposes a line for the profile, written out. It never edits the profile itself |
| The same fact about the project | Proposes a line for the project's instruction file or the profile |
| Tasks that only look alike | Nothing |

A command it writes follows the same three rules as one you write: it starts SPINE, it cannot skip the gate or push on its own, and only you can start it. It is written after the task's end action, so it is never in that task's commit. Do not want it? Delete the folder; SPINE will not write it again. Do not want any? Set "Commands written from repeated requests" to `off` under Tightened limits in the profile, and SPINE goes back to proposing only.

It asks nothing, and does each thing once. `/spine-status` lists the commands written and the proposals made so far.

## Optional: a reminder hook

The line in `CLAUDE.md` is a soft instruction and can be missed, especially after a long session is summarised. To make it certain in Claude Code, merge the `hooks` block from `hooks/spine-reminder.json` into your `~/.claude/settings.json` (or the project's `.claude/settings.json`). It adds a one-line reminder before every `Edit` or `Write`. Merge it into an existing `hooks` key rather than replacing the key.

## Using another tool

Core never names a tool in its rules. It says "ask with options", "delegate to another agent", "sweep the code", "invoke a skill". The **capability table** in `SPINE.md` §12 maps each of those to Claude Code and says what to do when a tool has nothing for it. To use SPINE elsewhere:

1. Point that tool's instruction file at `SPINE.md` (the text of `CLAUDE.snippet.md`).
2. Add a column for your tool to the capability table, or rely on the last column.
3. If the tool has no subagents, one agent wears every role in turn. The loop does not change.

The agent and skill files use Claude Code's frontmatter. In another tool, treat them as plain instructions.

## What SPINE does not ship

Missing pieces degrade openly: SPINE requires the agent to say which step it skipped and why, and never to invent a result.

| Used by | Comes from |
|---|---|
| Code review and security review (VERIFY) | Your tool's built-in review, if it has one. Otherwise the reviewer follows the checklist in `SPINE.md` §8. |
| Issue intake, knowledge sources | Whatever your project connects, listed in its profile. With none, the agent works from what you typed. |
| The `gh` CLI | Needed only for the PR-review lane's default commands. Another host can supply its own in the profile. |

## Licence

MIT. See `LICENSE`.
