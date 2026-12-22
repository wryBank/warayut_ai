# MAINQUEST

An operating loop for coding agents: **SCOUT → BRIEF → STRAT → RAID → INSPECT**, with one human ready check. Every question is asked once, at BRIEF. After that the agent runs to the end on its own, records what it had to assume, and stops only for a short list of stop conditions.

MAINQUEST is a Claude Code plugin made of Markdown files. It is worded so that another tool can use it too (see [Using another tool](#using-another-tool)).

## Three layers

| Layer | Answers | Who edits it | Where |
|---|---|---|---|
| **Core** | *How* the work is done: stages, the ready check, rules, stop conditions | Nobody, per project | the `mainquest:core` skill (`skills/core/SKILL.md`) |
| **Charter** | *Who* does it here, *with what*, *connected to what* | The project's owner | `<project>/.claude/MAINQUEST.charter.md` |
| **Side quests** | Extra lanes that not every project wants | Switched on in the charter | skills of the plugin, such as `mainquest:pr-review` |

One rule keeps every project on the same floor: **a charter adds and tightens; it never loosens core.**

## What is in here

| Path | What it is |
|---|---|
| `skills/core/` | The core loop, as the skill `mainquest:core`. Loaded before any code change. |
| `skills/charter-template/` | An empty charter with every slot explained, as the skill `mainquest:charter-template`. |
| `.claude-plugin/` | The plugin manifest, and the marketplace file that lets Claude Code install it from this repository. |
| `CLAUDE.snippet.md` | For a tool other than Claude Code: the lines that point its instruction file at MAINQUEST. |
| `skills/pr-review/` | Side quest, as the skill `mainquest:pr-review`: review an existing pull request, fix the findings on a new branch, offer them as a second pull request. |
| `agents/` | Starter agents, one per role: `mainquest:raid-leader`, `mainquest:strategist`, `mainquest:crafter`, `mainquest:sentinel`, `mainquest:inspector`, plus `mainquest:scout`, a read-only helper on a mid-tier model. |
| `skills/` | `mainquest:enlist` (writes a project's charter), `mainquest:interview` (the ready-check interview), `mainquest:challenge` (challenge a plan or a change), `mainquest:debug-steps` (debugging discipline), `mainquest:automate-manual-cases` (manual test cases into automated tests), and the commands you type: `/mainquest:run` and twelve more (see [Commands](#commands)). |
| `examples/` | Two filled-in charters: a layered web application with two crafters, and a single-package command-line tool. Plus `commands/bump-dependency`, a command of your own to copy. |
| `hooks/hooks.json` | Two hooks: one names the core file when a session starts, one reminds the agent before every code edit (see [Hooks](#hooks)). |

## Install

In Claude Code:

```
/plugin marketplace add wryBank/warayut_ai
/plugin install mainquest@wrybank
```

Or in one step, on Claude Code 2.1.275 or later:

```
/plugin install mainquest --marketplace wryBank/warayut_ai
```

Then start a new session, or run `/reload-plugins`. From then on every session opens with a short reminder that names the core file, and the commands below are there to type.

For a team, put the marketplace and the plugin in the project's `.claude/settings.json`, so that everyone who opens the project is offered the same plugin:

```json
{
  "extraKnownMarketplaces": {
    "wrybank": { "source": { "source": "github", "repo": "wryBank/warayut_ai" } }
  },
  "enabledPlugins": { "mainquest@wrybank": true }
}
```

MAINQUEST keeps its working state in `<project>/.mainquest/`. Add that folder to the project's `.gitignore`.

**Updating.** A plugin from a marketplace like this one does not update on its own unless you switch that on. `claude plugin update mainquest@wrybank` brings the new version, and sessions that are already open keep the old one until `/reload-plugins`. An update never touches a project's charter or its `.mainquest/` folder: those are yours.

**Coming from an earlier copy.** If MAINQUEST was put on the machine or into a project by the old `install.sh`, remove what it left before you enable the plugin, or two copies will answer:

- in `~/.claude/` and in `<project>/.claude/`: the core file, the charter template, the side-quest folder, and the skills and agents the script linked or copied;
- the reminder hook you merged into `settings.json`;
- the "read MAINQUEST first" lines in your `CLAUDE.md`.

A charter written before the plugin names its agents without `mainquest:` in front. Add it in the Roles table, and name the side quest's skill (`mainquest:pr-review`) in the Side quests table.

## Give a project a charter

A project with no charter still works: solo work runs on core's defaults, and the first larger quest runs `mainquest:enlist` for you and folds its questions into the ready check.

To do it up front, open the project and run:

```
/mainquest:enlist
```

It reads the whole project, assesses it, drafts the charter with evidence for every line, asks only what the code cannot answer, and writes `.claude/MAINQUEST.charter.md` after you confirm.

You can also write it by hand: the two charters under `examples/` in this repository show what a finished one looks like, and `skills/charter-template/SKILL.md` explains every slot.

## How the pieces fit

```
mainquest:core ── the loop, and where a human decides
   │
   ├── SCOUT      raid leader             pending state · charter · gear check · intake · scout · baseline · lane
   ├── BRIEF      strategist              interview + challenge — THE READY CHECK, every question asked here
   ├── STRAT      strategist              challenge (notice, no wait)
   ├── RAID       raid leader → crafter(s)   (stop conditions only)
   ├── INSPECT    sentinel · inspector    tests · eval · review · challenge · security → final report
   ├── DEBRIEF    optional                proposes changes to the charter
   └── side quests                        only those the charter switched on
```

Lanes decide how much of the loop a quest gets:

| Lane | For | Ready check |
|---|---|---|
| skip | Questions, explanations, finding a file | — |
| solo | One file, no shared interface, not a risk area | none (one round of questions if needed) |
| party | Several files, a new feature, an interface change | at BRIEF |
| risky | Anything in a risk area | at BRIEF, plus security review and a rollback plan |
| follow-up | A further change inside a scope that was just approved | none (the approved scope applies) |
| side quest | Whatever a switched-on side quest covers | as the lane says |

Per-quest state lives in `<project>/.mainquest/<quest>/` and is not committed. `artifacts/decisions.md` appears **only after the ready check passes**, so no `decisions.md` means nothing has been approved yet.

## Commands

You do not need a command to use MAINQUEST: hand the agent a quest and it runs the loop. The commands are for when you want to say exactly which part runs. In Claude Code each one is a skill of the plugin, typed as `/mainquest:<name>`; only you can start one, the agent never does.

| Type | What runs | Needs first |
|---|---|---|
| `/mainquest:run <quest>` | The whole loop, in the lane the quest calls for | — |
| `/mainquest:scout <quest>` | SCOUT: reads the project and the quest, picks the lane, changes no code | — |
| `/mainquest:brief` | The ready check: every question, then your go-ahead | `/mainquest:scout` |
| `/mainquest:strat` | STRAT | the ready check passed |
| `/mainquest:raid` | RAID: the code is written | the ready check passed, and a plan |
| `/mainquest:inspect` | INSPECT, then the end action you chose at the ready check, then the final report | something built |
| `/mainquest:debrief` | DEBRIEF: what this run says the charter should change | a finished quest |
| `/mainquest:status` | Nothing. Shows each quest, its stage and the next command to type | — |
| `/mainquest:solo <quest>` | The solo lane, whole, for a one-file quest | — |
| `/mainquest:followup <instruction>` | A further change inside a scope you already approved | a delivered quest |
| `/mainquest:review <pull request>` | The PR-review lane | the lane switched on in the charter |
| `/mainquest:automate <file or cases>` | Turns manual test cases into automated tests | — |
| `/mainquest:new-command <name> <what it does>` | Writes a command of your own | — |

How they behave:

- **A stage command runs one stage and stops.** It tells you what it produced and which command comes next. Add `go` as the last word (`/mainquest:strat go`) to run the rest of the loop from there.
- **A stage that is not ready does nothing.** `/mainquest:raid` before the ready check has passed writes no code: it tells you what is missing and which command to type first.
- **No command skips the ready check.** `/mainquest:solo` on a quest that turns out larger becomes a party quest and stops at the ready check.
- **With no quest named**, a command takes the one open quest. With several, it lists them.

The rules are in the core, §2 and §12. In a tool without typed commands, ask for the same thing in words ("run only STRAT for the export quest"); the rules are the same.

### Automate manual test cases

Give it the cases a person runs by hand, as a file or pasted:

```
/mainquest:automate docs/manual-cases.md
```

What happens, in order:

1. It reads the cases and the project: the test suite you have, the code each case exercises, the tests that already cover a case.
2. It gives every case a verdict: automate (at the lowest level that proves it: logic, integration or end-to-end), already covered, needs an answer, needs setup, needs a product change, or stays manual.
3. **It asks before it writes**, once, and only what the cases and the code left open: an expected result that is missing or vague, where test data comes from, whether to add a test setup the project lacks, what to do with a test that fails on today's code.
4. It writes one test per case in your suite's own style, with the case id in the test, runs them, and checks that each one can fail.
   - A case about the screen runs on a real target: a browser, a simulator or an emulator. When the project and this machine offer more than one, it asks which, or all of them; you can also say it up front: `/mainquest:automate docs/manual-cases.md simulator`.
   - It starts what the run needs (the server, the simulator), waits until that is ready, and stops only what it started. It installs nothing: a target whose tools are missing is reported as not run.
5. It reports one row per case. A case that fails on today's code is reported as a finding: it does not change your product code to make a test pass.

A case needs an id, steps and an expected result; cases without an id are numbered `M1`, `M2`… A plain list works:

```
M1 — Export with no orders
Steps: run the export on an empty order list
Expected: the output is the header row only
```

Outside the loop the skill works on its own: ask the agent to automate the cases, or type `/mainquest:automate-manual-cases`.

### Add a command of your own

A command is one file: `.claude/skills/<name>/SKILL.md` in your project (or under `~/.claude/skills/` for every project on the machine). After that you type `/<name>`.

The quick way:

```
/mainquest:new-command bump-dependency update one dependency to a given version and run the tests
```

It checks that the name is free, asks at most one round of questions, writes the file and leaves it uncommitted for you to review.

By hand: copy `examples/commands/bump-dependency/` from this repository into your project's `.claude/skills/`, rename the folder, and change `name`, `description` and the steps. Three things to keep:

1. **A command that changes code starts MAINQUEST.** Keep the paragraph that tells the agent to read MAINQUEST and run the loop. The steps in your file are input to the plan. They are not ready-check answers.
2. **A command cannot loosen MAINQUEST.** "Skip the ready check", "do not ask" or a fixed "then push" in a command file has no effect, the same as in a charter.
3. **Pick a name nothing else uses**: not a built-in command of your tool, not an existing skill, and not the name of one of MAINQUEST's own commands. A prefix of your project's own is the safe choice.

`disable-model-invocation: true` in the file's header means only you can start the command. Remove that line if the agent may start it on its own when a request matches.

### MAINQUEST notices what you repeat

Each quest leaves one line in `.mainquest/history.md`: the date, the lane, the kind of quest, and any standing instruction you gave ("run the linter first"). It never holds your full text, and it is not committed.

When the same thing has come up three times, MAINQUEST decides at the end of that quest what the repeated thing should become, and acts on it:

| What repeats | What MAINQUEST does |
|---|---|
| The same kind of quest, done by the same steps, where only a few typed values differ | **Writes the command for you**: one file in `.claude/skills/<name>/`, uncommitted. The report tells you the path and the line to type |
| The same kind of quest, but it cannot tell whether one set of steps fits | Proposes a command in the report, with the `/mainquest:new-command ...` line to type |
| The same instruction about how to work | Proposes a line for the charter, written out. It never edits the charter itself |
| The same fact about the project | Proposes a line for the project's instruction file or the charter |
| Quests that only look alike | Nothing |

A command it writes follows the same three rules as one you write: it starts MAINQUEST, it cannot skip the ready check or push on its own, and only you can start it. It is written after the quest's end action, so it is never in that quest's commit. Do not want it? Delete the folder; MAINQUEST will not write it again. Do not want any? Set "Commands written from repeated requests" to `off` under Tightened limits in the charter, and MAINQUEST goes back to proposing only.

It asks nothing, and does each thing once. `/mainquest:status` lists the commands written and the proposals made so far.

## Hooks

The plugin ships two hooks, and both are on from the moment it is enabled:

- **When a session starts** (and again after the conversation is summarised), the agent is told to load the core (`mainquest:core`) before any work that changes code.
- **Before every file edit**, a one-line reminder of the same.

The first is what makes the loop start without a line in your `CLAUDE.md`. The second covers long sessions. Both only add a line of context; neither blocks anything.

## Using another tool

Core never names a tool in its rules. It says "ask with options", "delegate to another agent", "sweep the code", "invoke a skill". The **capability table** in MAINQUEST §12 maps each of those to Claude Code and says what to do when a tool has nothing for it. To use MAINQUEST elsewhere:

1. Keep a copy of this repository where the tool can read it, and point the tool's instruction file at the core, `skills/core/SKILL.md` (the text of `CLAUDE.snippet.md`, with its path filled in).
2. Add a column for your tool to the capability table, or rely on the last column.
3. If the tool has no subagents, one agent wears every role in turn. The loop does not change.

The agent and skill files use Claude Code's frontmatter. In another tool, treat them as plain instructions.

## What MAINQUEST does not ship

Missing pieces degrade openly: MAINQUEST requires the agent to say which step it skipped and why, and never to invent a result.

| Used by | Comes from |
|---|---|
| Code review and security review (INSPECT) | Your tool's built-in review, if it has one. Otherwise the inspector follows the checklist in MAINQUEST §8. |
| Issue intake, knowledge sources | Whatever your project connects, listed in its charter. With none, the agent works from what you typed. |
| The `gh` CLI | Needed only for the PR-review lane's default commands. Another host can supply its own in the charter. |

## Versions

Two numbers, for two different things:

- The **plugin version** in `.claude-plugin/plugin.json` changes with every release. It is what `claude plugin update` compares.
- `mainquest-version` at the top of the core (`skills/core/SKILL.md`) changes only when a charter written for the old core would no longer fit. A charter's `mainquest:` line must equal it.

## Licence

MIT. See `LICENSE`.
