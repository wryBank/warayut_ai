---
name: core
description: The MAINQUEST core, the operating loop SCOUT, BRIEF, STRAT, RAID, INSPECT with its one ready check and its rules. Load it before starting any work that changes code, when a mainquest command runs, and whenever a rule of the loop is needed. Not needed for a question, an explanation or finding a file.
---

# MAINQUEST — Operating Loop

mainquest-version: 1

> Read this before starting any quest that changes code.
>
> The project's instruction file (`CLAUDE.md`, `AGENTS.md`) tells you **the facts** about a project. MAINQUEST tells you **the process**: how to work, which role acts at each stage, and where to stop and ask a human.
>
> MAINQUEST has three layers:
>
> - **Core** — this document, the `mainquest:core` skill. It is the same in every project and nobody edits it per project.
> - **Charter** — `.claude/MAINQUEST.charter.md` in the project. It says who does the work here, with which commands, connected to which systems (§3).
> - **Side quests** — extra skills that ship with MAINQUEST, such as `mainquest:pr-review`. A project switches one on in its charter (§1).
>
> **One ready check:** every question is asked at BRIEF, then the loop runs to the end without asking again (§5–8).

---

## 1. Lanes — when to use the loop and how much of it

| Lane | Use it when | Path | When a human is asked |
|---|---|---|---|
| **skip** | A question, explaining code, finding a file | Just answer | — |
| **solo** | One file changes, no shared interface is touched, and the file is not in a risk area | SCOUT → RAID → light INSPECT → TURN-IN | No ready check. If anything is unclear, ask all of it in one round before RAID |
| **party** | Several files, a new feature, or a shared interface changes | Every stage | The ready check at BRIEF |
| **risky** | The work touches a risk area | Every stage + mandatory security review + a second challenge pass + a rollback plan in the plan | The ready check at BRIEF |
| **follow-up** | A further change to a quest that was just delivered: its `decisions.md` still exists and the change stays inside that scope | SCOUT steps 0–2 → append the new instruction to `decisions.md` under a dated `follow-up` heading → RAID → INSPECT → TURN-IN | Not asked: a human already approved this scope. The end action approved then applies, on the same branch |
| **side quest** | A lane the charter switched on covers this kind of work | As that side quest's skill says | As that side quest's skill says |

Decide the lane **at the end of SCOUT**, then tell the user which lane you picked and why before going further. When two lanes fit, the heavier one wins.

**Definitions**

- **Shared interface** — a type, function signature, API, schema, config key or file format that code outside the changed file depends on.
- **Risk areas** — core's list: authentication and authorization, payments and money, data migrations, personal or customer data (an export or a report that carries it included), and work that sends data to an outside system (a new integration, a webhook, outgoing mail). Reading the quest from the intake source, performing an authorized end action, and the knowledge-out write of §3 are not risk areas. The charter may add paths or keywords (§3). It cannot remove any of core's. When SCOUT cannot tell whether a risk area is touched, treat the quest as risky until the ready check settles it (§5 row 8).
- **Light INSPECT** — run the tests that cover the changed file, re-read the whole diff, and report the results as counts.
- **Solo end action** — leave the change uncommitted. A charter may set it to `commit locally` and nothing further. A push or a pull request in the solo lane happens only when the user's own instruction for this quest names it and, where there is a charter, its End actions allowed includes it. Otherwise leave that step undone and say so in the report.

**Changing lane mid-quest**

- solo → party when a second file must change (test files don't count), a shared interface is touched, or a risk area is touched.
- follow-up → party when a ready-check answer would have to change.
- Any lane → risky the moment a risk area is touched.
- Never move to a lighter lane on your own once the quest has started.

**Side quests** cover only work the lanes above don't (for example, reviewing a pull request that already exists). A side quest never replaces party or risky. A side quest may run without a ready check only because a person switched it on in the charter, with their name and the date. Switching it on authorizes exactly the outward-facing steps its file names, and nothing else. A side-quest file can authorize only two kinds of outward-facing step: pushing a branch the lane created itself, and opening a pull request on the code host the charter names. Any other outward-facing or irreversible step in a side-quest file (a push to a branch that already exists, a force-push, a merge, a tag, a release, a deploy, deleting something the lane did not create, sending to any other outside service, changing shared data) is handled like a charter line that loosens core (§3): the step is not taken, and the user is told at SCOUT. Such a step needs the ready check, in the party or risky lane.

---

## 2. The loop

```
SCOUT ──► BRIEF ──────► STRAT ──► RAID ──► INSPECT ──► TURN-IN
 (auto)   READY CHECK   (auto)    (auto)    (auto)     (done; DEBRIEF, when on, is its last part)
          ask it all    └──────── run long, no questions ────────┘
              ▲                      │
              └──── only for a stop condition (§7) ──────────────
```

READY CHECK = stop and ask a human. There is **one ready check, at BRIEF**. It asks every question the quest needs, so that STRAT → RAID → INSPECT run to the end on their own. Never walk past it, and never add a ready check after it. A question after the ready check is allowed only for a **stop condition** (§7).

### Commands — starting the loop, or one stage of it, by name

MAINQUEST ships commands the user types (`/mainquest:run`, `/mainquest:strat` and the others in the table of §12). A command is an entry point. It adds no rule and removes none: the ready check, the stop conditions and §13 hold inside every command exactly as they do without one. Only the user starts a command. An agent never starts one on its own.

- **`/mainquest:run <quest>`** runs the loop as this file describes it, in the lane SCOUT picks.
- **A stage command** (`/mainquest:scout`, `/mainquest:brief`, `/mainquest:strat`, `/mainquest:raid`, `/mainquest:inspect`, `/mainquest:debrief`) runs that one stage for one quest, updates `status.md` (`stage` then names the stage that comes next), and stops. Its reply ends with what the stage produced and the command that comes next. Stopping there is what the user asked for by typing a stage command. It is not a ready check: nothing is asked, and nothing waits for an approval. When `/mainquest:brief` runs without `go`, the closing question of the ready check says that the run stops once the ready check has passed, and that the later stages start when their commands are typed.
- **`go` as the last word** (`/mainquest:strat go`) runs that stage and then the rest of the loop to the end, as `/mainquest:run` would from that point.
- **A stage needs what the stage before it wrote** (the Needs column in §12). When that is missing, the command changes nothing: it says what is missing and which command to type first, and it never runs the missing stage itself. So `/mainquest:strat`, `/mainquest:raid` and `/mainquest:inspect` do nothing for a quest that has no `decisions.md`, because its ready check was not passed.
- **Which quest.** The words after the command name the quest: the name of its folder in `.mainquest/`, its issue key, or, for `/mainquest:run`, `/mainquest:scout` and `/mainquest:solo`, the request itself. With no words, the command takes the one open quest in `.mainquest/`. With several open quests and no name, it lists them and stops. A quest is open until its final report is sent, which sets `stage: DONE` in its `status.md`.
- **A stage command for a quest that already has state starts as a resume does** (§11): read `status.md`, run the stale check, record the new gear check.
- **`/mainquest:automate <cases>`** runs the loop for one kind of quest, turning manual test cases into automated tests, with the `mainquest:automate-manual-cases` skill (§3). Its questions are asked in the quest's one round: at the ready check in the party and the risky lane, before RAID in the solo lane.
- **Stage commands run the party or the risky lane.** A quest small enough for solo may still go stage by stage as a party quest, since the heavier lane always fits (§1); the reply of `/mainquest:scout` then names `/mainquest:solo` as the lighter way. The solo and follow-up lanes and the side quests run whole, through `/mainquest:solo`, `/mainquest:followup` and `/mainquest:review`.
- **Wipe.** When `/mainquest:inspect` without `go` ends in one of the exits of §9, it records the wipe in `status.md` and names the command of the stage to go back to. The limit of §9 counts the same way: after two wipes the reply says why the work is not converging and names no further command.
- **A project may add commands of its own**; `/mainquest:new-command` writes one, and MAINQUEST writes one itself when the same kind of quest keeps coming back (§8). Such a command carries the steps and the facts of one kind of quest, so the user does not type them again. It never carries ready-check answers. A line in it that skips the ready check, fixes an end action or loosens core in any other way has no effect, exactly like such a line in a charter (§3), and the user is told at SCOUT.

### Delegating — parallel work and research

This applies in every stage of the loop and in every lane, where the tool can delegate (§12). There are two reasons to hand work to other agents:

- **Parallel work** — the stage holds two or more pieces of work that pass the check below. Start them together, so that they really run at the same time.
- **Research** — something must be looked up before the work can go on (how unfamiliar code behaves, the documentation of a library or an API, a knowledge source, how an earlier system did it) and it is more than a handful of steps (row 5). Hand it to an agent: the `mainquest:scout` agent (§3) for code, another agent for the rest. Keep only its conclusions, each with `file:line` or a link. Research questions that do not depend on each other go out together, one agent per question.

**Check before delegating in parallel.** "These look separate" is not the check. Every row must hold. One agent on its own needs only row 5:

| # | Check | Parallel only when |
|---|---|---|
| 1 | Files | No two agents write the same file (§3, Crafters). Agents that only read always pass this row |
| 2 | Order | No piece needs the output of another: a shared interface, a signature, a generated file, the answer to a research question. A piece that feeds others runs first |
| 3 | Shared resource | They do not compete for one thing that cannot be shared: a port, a device or simulator, a database, a branch, the version-control index, or one working copy in which more than one of them builds, generates code or runs tests (see below) |
| 4 | Hand-over | Each piece can be handed over whole (the goal, the paths it owns, what is already known, what to return), and its agent never needs another agent's answer on the way |
| 5 | Worth it | Each piece is more than a handful of steps. A lookup whose target you already know is done by yourself |

**One working copy.** Agents that write in the same working copy only write. The build and the tests run once after they finish, by the raid leader or the sentinel, and a failure goes back to the crafter that owns the path. A crafter that could not run its own check says so in its report. Agents that each must build or test while they work run in order. A working copy each is allowed only when the end action commits, because their results come back as commits on the work branch (§7).

When one of rows 1 to 4 fails, those pieces run in order, or the work is split differently until every row holds. When row 5 fails, do that piece yourself and delegate only the rest. Work that is only partly independent goes in **batches**: what passes runs together, and what depends on it runs in the next batch.

**Rules**

- **Check first, delegate second.** Before delegating in parallel, write the split (which pieces run together, which wait, and which row made them wait) in the file of the stage you are in (§11): `findings.md`, `blueprint.md`, `build.md` or `proof.md`. A side quest writes it where it keeps its state. In the solo lane, one line to the user is enough.
- No more agents than there are independent pieces. Never cut one piece of work into several just to have more agents.
- What an agent reports is a lead, not a fact (§3, Knowledge sources). Open the file behind any claim you build on, and mark research results confirmed or unconfirmed in `findings.md`.
- An agent that is handed a parallel piece or a research question never asks the user and never takes an outward-facing step. It reports back. The ready check and the stop conditions (§7) stay with the roles that hold them, and the end action with the raid leader.
- Research that turns up after the ready check is not a question for the user: delegate it, record what it found, continue. If it shows that a ready-check answer was wrong, that is stop condition 1 (§7). Research that fills a gap where the work stands is not a wipe. When what it finds sends the work back to an earlier stage, that return is counted as §9 says.
- A tool that cannot delegate does the pieces in order itself. The check is then not needed.

---

## 3. Roles, the charter, and what happens when something is missing

### Roles

Core names roles, never people or tools. The charter maps each role to an agent.

| Role | Does | Starter agent |
|---|---|---|
| **raid leader** | Runs the loop, splits and sequences the work, edits files that several crafters share, keeps the state files | `mainquest:raid-leader` |
| **strategist** | Interviews, drafts the approach, writes the plan | `mainquest:strategist` |
| **crafter** | Writes code inside the paths it owns | `mainquest:crafter` (reusable for several crafters) |
| **sentinel** | Case matrix, writes and runs tests, baseline, before/after comparison, runs evals | `mainquest:sentinel` |
| **inspector** | Independent review, ranks findings by severity, gives a verdict | `mainquest:inspector` |

**A role is a hat, not a process.** One agent may wear every hat in order. Where the tool can delegate and the charter maps a role to an agent, hand that stage to it. The loop is the same either way. When one agent wears both the crafter's hat and the inspector's, the report says the review was a self-review.

`mainquest:scout` is a helper, not a role: a read-only agent on a mid-tier model that sweeps code for the SCOUT stage and for the `mainquest:enlist` skill and returns conclusions with `file:line`.

**Crafters**

- By default there is one crafter and it owns every file.
- The charter may split the work between any number of crafters. Each one owns a set of paths (for example `web/**` and `api/**`), and the sets must not overlap.
- With more than one crafter: every shared interface has exactly one owner and is finished first; two crafters never edit the same file; a file neither can avoid is edited by the raid leader, or the crafters are sequenced.
- With one crafter, the shared-interface, ownership and signature items of the plan (§6) are skipped.
- Test files belong to the sentinel where the charter says so. A crafter may still add or change the tests that drive its own change. The sentinel works after the crafters, owns the case matrix and adds the remaining cases.

### The charter

`<project>/.claude/MAINQUEST.charter.md` — one Markdown file with nine fixed headings: Project facts, Roles, Sources, Code host and end actions, Risk areas, Stage extras, Side quests, Tightened limits, Lessons. The `mainquest:charter-template` skill describes every slot.

**A charter adds and tightens. It never loosens.** A charter may add steps, ready-check questions, stop conditions and risk areas, and may make a number stricter. Where core and the charter disagree, the stricter one wins. A charter line that loosens core has no effect: do not follow it, and tell the user at SCOUT which line it is and why it was ignored. Examples of loosening: a higher wipe limit, an exception to the ready check, removing a risk area or a stop condition, skipping an INSPECT step, a lower effort level than core sets. Two things are not loosening, because core itself provides them: switching on a side quest under Side quests with a name and a date (§1), and changing the scout's model or effort (§4).

The charter line `mainquest: <n>` must equal `mainquest-version` at the top of this file. If it does not, tell the user at SCOUT before going on.

**No charter yet**

- solo or follow-up work → run on core's defaults (one crafter, core's risk areas, no intake source) and recommend `/mainquest:enlist` in the report.
- party or risky work → run the `mainquest:enlist` skill inside this quest (§4 step 1). Its questions join the ready check. There is still one ready check.

### When something is missing

A system the charter does not connect (an issue tracker, a knowledge base), or a test suite that does not exist: skip that step, and say once which step was skipped and why. A capability that has a fallback (the skills table below, the capability table in §12) uses the fallback instead of being skipped, and says so. Never invent an issue's content, a rule, a note or a test result to fill the hole.

### Knowledge sources

What a document or a knowledge source says is a lead until the code confirms it. Mark each such fact confirmed or unconfirmed in `findings.md`. Knowledge comes in before the ready check. Knowledge goes out only once INSPECT has passed, and drafts are never sent: where the knowledge-out source is a file in the repository, write it before the end action so that it ships with the change; where it is an outside system, write it after the end action. Nothing read from production data is sent to a knowledge source or to any outside service.

### Skills core calls

Core calls a capability. The charter may swap the skill that provides it.

| Capability | Shipped skill | If it is not available |
|---|---|---|
| Interview at the ready check | `mainquest:interview` | The strategist asks from the ready-check table (§5) directly |
| Challenge a draft, a plan or a result | `mainquest:challenge` | The strategist or inspector challenges it themselves and says no challenge skill was available |
| Debugging discipline | `mainquest:debug-steps` | Follow the four steps in §8 |
| Coding discipline | Written in §7 | — |
| Code review, security review | The tool's own | The inspector works through the checklist in §8 and says no built-in tool was available |
| Onboard a project | `mainquest:enlist` | — |
| Turn manual test cases into automated tests | `mainquest:automate-manual-cases` | The sentinel sorts the cases, asks what is open in the quest's one round, and writes one test per case from its case matrix |

---

## 4. SCOUT — gather context

**Trigger:** the user hands over a quest, an issue, a file or a design.
**Role:** raid leader.

Do these in order:

0. **Pending state.** Look in `.mainquest/` for a folder that belongs to this same quest. If there is one, follow the resume rules in §11.
1. **Charter.** Make a rough guess at the lane from the request alone.
   - Charter exists → read all of it, Lessons included, check its `mainquest:` line, and look for lines that loosen core (§3), including a switched-on side-quest file that names a step §1 forbids or allows more wipes than §9.
   - No charter, and the work looks party or risky → run `mainquest:enlist` steps 1–3 now (read, assess, draft). Its questions go to the ready check.
   - No charter, and the work looks solo → continue on core's defaults.
   - The lane turns out to be party or risky later (at step 5, or through a lane change mid-quest) and there is still no charter → run `mainquest:enlist` steps 1–3 before BRIEF.
2. **Gear check.** Record the branch, the HEAD commit and every uncommitted file in `findings.md`. Uncommitted work that is not yours and overlaps the files this quest will touch becomes a ready-check question (in the solo lane, part of the one round before RAID). Do not touch it.
3. **Intake and survey.** Read the quest from the intake source the charter names (its Sources heading); with none, work from what the user typed. Read the project's instruction file, its rules and its architecture documents, and the knowledge source if the charter names one. Sweep the code for what the quest touches. Hand broad sweeps to the scout rather than spending your own context. An unknown that the code, a document or the knowledge source can answer is researched now and does not become a ready-check question: one agent per independent question, started together (§2, Delegating).
4. **Baseline.** Run the charter's test command before touching any code and record how many tests pass and fail. With no charter, use the command `mainquest:enlist` found or the one the project documents. If it cannot run, or the project has no tests, record exactly that. Record a starting value too for anything a charter INSPECT extra compares against (a lint warning count, for example).
5. **Lane.** Confirm the lane and tell the user which one and why.
6. **Quest history.** Add one line for this quest to `.mainquest/history.md` (§11): the date, the lane, the kind of quest in a few plain words, and each standing instruction the request carried. A standing instruction is a rule about how to work that is not specific to this quest ("run the linter before the tests"). When an earlier line describes the same kind of quest or the same instruction, use its words, so that equal things read equal. Never copy the user's full text, and never write a secret, a person's name or customer data. The solo lane writes this line too. A resumed quest and a follow-up do not write a second one.

**Output →** one line in `.mainquest/history.md`, `.mainquest/<quest>/status.md` (created here, §11) and `.mainquest/<quest>/findings.md`:

- What already exists (real files and paths)
- What is relevant to this quest
- Gear check (branch, HEAD, uncommitted files) and baseline (counts)
- **What is still unknown** — the most important part; it is the raw material for BRIEF

**Done when:** you can say what this quest touches, and you can pick a lane.

> Never guess how code behaves. Open it and read it.

**Effort.** SCOUT works at two levels. The thinking of the stage (summarising what was found, the unknown list, the lane) always runs at high reasoning effort. The code sweep is handed to the scout: a mid-tier model at medium effort that returns only conclusions with `file:line`. Every other stage uses the session's level, unless an agent definition or the charter sets a higher one (the shipped `mainquest:raid-leader` runs all of its own work at high). If the session is below high and the thinking cannot be delegated at high, continue at the session's level, say so in step 5 and repeat it in the final report. The charter may raise the effort of the thinking; it may not lower it. The scout's model and effort are a cost default, so the charter may change them in either direction.

---

## 5. BRIEF — THE READY CHECK (ask everything here)

**Role:** strategist, with the interview skill, and the challenge skill on the draft approach.

This is the only place the user is asked. Whatever is not settled here, you will have to decide alone later, so finish the questions now instead of asking them one at a time during the work.

**Before asking, prepare:**

1. The "still unknown" list from `findings.md`, plus every conflict between documented knowledge and the code, and every fact you could not confirm.
2. A **draft approach** from the strategist, already challenged ("is there a simpler way?"). Every point where more than one reasonable approach exists becomes a question with options. The approach is chosen here, not at a later ready check.
3. A walk through the whole quest, RAID and INSPECT included. Each spot where you would otherwise stop and ask later goes on the list now.

**Cover every row** (skip a row only when it truly does not apply, and say so):

| # | Ask about | Example |
|---|---|---|
| 1 | Problem and scope — in / **out** | "Only the list page, or the detail page too?" |
| 2 | Expected behavior with concrete examples, edge cases, errors | "What shows when there are no orders to export?" |
| 3 | Approach — each real choice from the draft, who **owns** each shared interface, which repos and files to touch | "Build the file on the server, or in the browser?" |
| 4 | Unknowns from SCOUT, conflicts between documented knowledge and the code, other people's uncommitted work in the way | "The doc says A, the code does B — which is right?" |
| 5 | Done — which tests and evidence count as done. For work a fixed test cannot judge (a prompt, a model, a ranking, the quality of text), agree the **eval**: the case set, the number of cases and the pass threshold. For a project with no tests, agree what counts as evidence | "Unit tests only, or also run the app?" · "20 saved cases, 18 must pass" |
| 6 | End action — what to do with the result, chosen from the end actions the charter allows, and the branch to work on when the current one must not be committed to | leave uncommitted / commit locally / push a branch / open a draft PR |
| 7 | Autonomy — how to handle something no answer covers | default: decide, record it as an assumption, keep going |
| 8 | Risk — risk areas, outward-facing steps (a write to an outside knowledge-out source included), and whether the change moves personal or customer data out of the system | "May the run call the staging API?" · "Does the export include customer names?" |
| 9 | Charter — the ready-check questions the charter adds, each lesson under the charter's Lessons that applies to this quest, and the `mainquest:enlist` questions if it ran in this quest (ask those first) | "Which branches must never be touched?" |

**How to ask:** ask with options, up to 4 questions per round, as many rounds as needed **inside this ready check** until the list is empty. Put related questions together and the recommended option first. No vague answers ("should be fine", "most users"): get the specific behavior or a concrete example. Scale it to the quest: a one-field change needs one short round, a new flow needs several.

While the ready check is open, keep the answers as a draft in `findings.md`. `decisions.md` is written from them only once the ready check passes.

**Close the ready check with one final question:**

> **"Everything is decided — start and run to the end?"**
> Present: problem + in scope + **out of scope** + approach chosen + done criteria + end action + the autonomy rule
> Options: start / narrow it / widen it / change an answer / wrong problem

**Output →** `.mainquest/<quest>/artifacts/decisions.md`, written only after the ready check passes: every question with its answer, so later stages decide from it instead of asking again.

If `mainquest:enlist` ran in this quest, the closing question also presents the charter draft, and passing the ready check is the confirmation that skill needs. It writes the charter now (its steps 5–6), and the quest continues under the new charter. The charter's extras apply from the next stage on; ready-check questions it adds apply from the next quest.

---

## 6. STRAT — no ready check

**Role:** the strategist writes the plan from the decisions in `decisions.md`, then the challenge skill reviews it.

The challenge asks on the user's behalf: "is there a simpler way to get the same result?" If there is and it stays inside the ready-check answers, revise the plan and continue. If the better way would change a ready-check answer, that is a stop condition (§7). Never override the user's choice on your own. The challenge also checks the plan against the project rules read at SCOUT. The risky lane gets a second challenge pass on the revised plan.

Show the plan to the user as a short notice (what, where, who owns each shared interface), then **continue without waiting**.

**The plan must contain:**

1. Scope (in / out)
2. Shared interfaces (§1) that this quest creates or changes
3. **Ownership** — which role authors each shared interface: a crafter, or the raid leader for a file no crafter owns (this prevents duplicate definitions)
4. Tasks for each crafter
5. The agreed signatures
6. Test dimensions for the sentinel, and the eval plan when the ready check set one
7. Open risks
8. A rollback plan — risky lane only

With a single crafter, items 2, 3 and 5 are skipped.

**Output →** `.mainquest/<quest>/artifacts/blueprint.md`

---

## 7. RAID — run long, no ready check

**Role:** the raid leader dispatches the crafters.

**Coding discipline**

- Read the code you are about to change, and its neighbours, before writing.
- Write the smallest change that meets the scope. Build nothing for a future nobody asked for.
- Touch only what the quest needs, and match the style already there. Do not tidy code you were not asked to change.
- Turn the quest into a check you can run, and work until it passes.

**Rules**

- A shared interface is finished first, and its signatures are passed to the other crafters. Only then may they run in parallel.
- Any work started in parallel, by crafters or by other agents, first passes the check of §2 (Delegating): every row, not only the one about files.
- **Two crafters never touch the same file.** If it cannot be avoided (a registration file, an index of exports), the raid leader makes that edit, or sequences them.
- Use the scaffolding commands the charter lists (Stage extras) where the project has them.
- **Work branch.** When the end action commits and the current branch is the main branch or on the charter's never-touched list, create a work branch from the gear-check HEAD before the first edit (the branch the ready check named, else the charter's naming, else `mainquest/<quest>`) and record it in `status.md`. That switch is yours and does not trip stop condition 6.
- If the plan turns out wrong mid-flight → **go back to STRAT** and re-plan inside the ready-check answers, then continue. Never quietly bend the plan. Record the change in `status.md`.

**Something the ready check did not cover** — do not ask. Pick the option most consistent with the ready-check answers and the project's rules, write it under `assumptions:` in `status.md` (what, why, how to undo), and keep going. Every assumption is listed in the final report.

**Stop conditions** — the only reasons to ask a human after the ready check. Gather every pending question and ask them together in one round, then run on:

1. The work would contradict a ready-check answer or widen the scope
2. An irreversible or outward-facing step that nothing authorized (push, deploy, delete, send to an outside service, touch shared data). The ready check authorizes such a step. So does a side quest the charter switched on, for the steps its file names. In the solo lane, the user's own instruction for this quest authorizes the end action it names. The side quest and the solo instruction hold only within the limits §1 sets for them. A solo end action outside those limits is not a question: leave it undone and report it (§1)
3. The wipe limit (§9)
4. A security or production-data problem
5. A blocker only a person can clear (access, credentials, hardware, a login)
6. The working copy changed and you did not change it: the branch or HEAD no longer matches the gear-check record, a quest is resumed from state older than the limit in §11, or a file you did not edit changed and overlaps this quest. Offer: continue on the new state / start over / discard. If the work continues, INSPECT runs again from its first step
7. Any stop condition the charter adds

**Output →** `.mainquest/<quest>/artifacts/build.md` — paths created or changed, the interfaces actually written, anything that could not be done.

---

## 8. INSPECT — no ready check, ends in a report

**Role:** sentinel and inspector.

**Order:**

1. **Tests** — the sentinel builds the case matrix, writes and **runs** the tests, and compares the counts with the baseline. A test that was not run verifies nothing.
2. **Eval** — when the ready check set one: run the same case set on the code before the change and after it, and report both as counts (for example 17/21 → 20/21).
3. **Code review** — find bugs.
4. **Challenge** — does it actually do what the plan said?
5. **Security review** — mandatory in the risky lane. In other lanes it is optional, and the report says whether it ran.
6. **Refactor → before/after equivalence** — the sentinel runs the same characterization tests on the code before the refactor and after it. The outputs must be identical; any difference is a blocker.
7. **Debugging discipline** — whenever something breaks: reproduce it → trace the failing path → try to disprove your explanation → check the explanation against every earlier observation.
8. **Steps the charter adds.**

Steps 3 to 5 only read the same diff, so they pass the check of §2: after steps 1 and 2, run them as parallel agents, one per step, where the review is delegated (§3). Test runs that share a device, a port or a database do not pass it: run those in order.

When the tool has no built-in review, the inspector works through this checklist and says so in the report. Code review: does the traced path produce the claimed behavior · which inputs break it (empty, missing, many, invalid, repeated) · what changed silently for other callers · do the tests exercise the changed path. Security review: access checks · secrets in code or logs · unvalidated input reaching a query, a command or a page · personal data exposed or stored where it should not be.

Findings from review are fixed in the same run (back to RAID or STRAT, §9) until the done criteria from the ready check are met or the wipe limit stops you.

**Before the end action**, check stop condition 6 again: the branch and HEAD match the gear-check record apart from your own work branch and commits, and nothing you did not edit has changed under this quest.

**Then the end action the ready check chose** (leave uncommitted / commit / push / draft PR; in the solo lane, the solo end action of §1) — that and nothing more, apart from the write to an outside knowledge-out source (§3) when the ready check approved it at row 8. An end action that nothing authorized is never a default: it is stop condition 2 (§7), or, in the solo lane, the case §1 settles without a question. Use the commands under the charter's Code host and end actions heading. With none there, use plain `git` to commit and push; if a draft PR cannot be opened without a host command, push the branch and report that the PR was not opened.

**Final report (TURN-IN, not a question):** what was built + real test results (pass/fail counts against the baseline) + eval results when there was one + what review found and what was fixed + **every assumption taken** + every step skipped and why + **known gaps** + the end action performed + a command written or proposed for a repeated request, when there is one (below). The user reads it and may start a new loop. Sending it sets `stage: DONE` in `status.md`.

**Repeated requests.** After the end action and before the report is sent, read `.mainquest/history.md`. Something is due when this quest's line makes three or more lines of the same kind of quest, or the same standing instruction now stands on three or more lines, and the quest history has no `suggested` or `command` line for it yet. Decide yourself what the repeated thing should become, and do not ask:

| What repeats | It should become | What you do |
|---|---|---|
| The same kind of quest, and the four tests below all hold | A command | **Write it** (below), and say so in the report |
| The same kind of quest, and you cannot tell whether the four tests hold | Perhaps a command | Write nothing. The report carries a name, one sentence on what it would do, and the line to type: `/mainquest:new-command <name> <what it does>` |
| The same standing instruction about how to work | A line in the charter | Write nothing. The report carries the heading and the exact line: a Stage extras row, a Tightened limits row or a Lesson. An instruction that would loosen core (§3) cannot become one: say so instead |
| The same fact about the project, told again | A line in the project's instruction file, or under the charter's Project facts | Write nothing. The report carries the exact line |
| Quests that only look alike, where each needs its own decisions | Nothing | Nothing |

**The four tests for a command.** All four must hold:

1. The quests were done by the same steps each time.
2. Those steps can be written down without a decision that differs from quest to quest. A kind of quest whose every instance needs its own design is not a command.
3. What changed between the quests is only values the user can type after the command's name (a code, a package, a path).
4. No command or skill, in the project or on the machine, already does this.

**Writing the command.** Write one file, `<project>/.claude/skills/<name>/SKILL.md`, in the shape and under the rules of the `mainquest:command-shape` skill: load it and follow its section "When MAINQUEST writes the command itself". The steps in the file are the ones this quest and the earlier ones actually followed, read from this run and from the quest folders that still exist. Then:

- It is the one file a quest writes outside its scope. It holds steps and facts and never a ready-check answer (§2), so it cannot skip the ready check, fix an end action or loosen core. A standing instruction the user repeated that would do so is left out of the file, and the report says it was.
- It is written after the end action, so it is never part of this quest's commit, push or pull request. It stays uncommitted, and it is the user's to keep, change, commit or delete.
- Only the user starts it. You write the file; you never run the command.
- The report gives its path, the line to type, what it does in one sentence, and how to undo it (delete the folder).
- A charter may switch this off under Tightened limits ("Commands written from repeated requests: off"). Then nothing is written, and the report carries the proposal instead.

Afterwards add one line to the quest history for each thing you wrote, proposed or turned down, so that it is done once: `command: <name> · <date> · written by MAINQUEST` for a command you wrote, `suggested: <what repeats> · <date>` for a proposal, and the same `suggested:` line, ending in `· not possible: loosens core`, for an instruction that cannot become a charter line. Deleting the command's folder does not bring it back: the line in the quest history stays. The solo lane does all of this too.

**Output →** `.mainquest/<quest>/artifacts/proof.md`, and `eval.md` when the ready check set an eval.

---

## 9. Wipe — INSPECT has more than one exit

| What you found | Go back to | Ask the user? |
|---|---|---|
| Ordinary bug, logic slip | **RAID** (with the debugging discipline) | no |
| Some eval cases fail | **RAID** | no |
| Wrong approach, the design does not hold | **STRAT** (re-plan inside the ready-check answers) | no — yes only if the fix needs a ready-check answer changed |
| The eval got worse across the whole set | **STRAT** | no — yes only if the fix needs a ready-check answer changed |
| Missing information about the code or the system | **SCOUT** | no — yes only if a person must supply it |
| Built correctly but solves the wrong problem | **BRIEF** | yes — one round, all questions together |

**Wipe limit:** count the wipes in `status.md`. One return to an earlier stage counts as one wipe, however many findings it fixes. **After 2 wipes, stop and talk to a human about why this is not converging.** Never start a third wipe on your own. The charter may lower the limit to 1. It may not raise it. In a side quest, its file says what counts as one wipe (for example one round); the limit is the same, and inside one such round the work goes back to an earlier step at most twice.

---

## 10. DEBRIEF — optional, the last part of the report

Run it when the charter switches it on, after the end action and before the final report is sent. `/mainquest:debrief` runs it for one quest on the user's request, whether or not the charter switches it on. Measure four things from the files in `.mainquest/<quest>/`:

| Measure | Read from | It tells you |
|---|---|---|
| Number of assumptions | `status.md` | The ready check did not ask enough |
| Number of wipes | `status.md` | The plan or the survey was too thin |
| Review findings that STRAT should have caught | `proof.md` | The challenge at STRAT was weak |
| Stop conditions that fired | `status.md` | A charter slot is missing |

The result is a **proposed change to the charter** (a new ready-check question, a new risk area, a lesson) for a person to approve. DEBRIEF asks nothing and never edits the charter on its own: the proposal is the last section of the final report and is saved as `artifacts/lessons.md`, and the user's reply is the approval. An approved lesson is added under the charter's Lessons heading, where every later ready check reads it (§5 row 9), and is also sent to the knowledge-out source when the charter names one (an outside source only when the ready check approved that write at §5 row 8). A change approved after the end action is written as an uncommitted change and named in the reply as the user's to commit. Later quests treat it as the user's uncommitted work (§13 rule 11): while the charter has any uncommitted change, a newly approved change is named in the reply for the user to add, and the file is not edited.

---

## 11. State — `.mainquest/<quest>/`

```
<project>/.mainquest/
├── history.md                one line per quest, kept across quests (§4 step 6, §8)
└── <quest>/
    ├── status.md             stage · lane · ready check passed · end action · wipe count · assumptions · gear check · updated
    ├── findings.md           output of SCOUT
    └── artifacts/
        ├── decisions.md      after the ready check — every question and its answer
        ├── blueprint.md      after STRAT (built from decisions.md)
        ├── build.md          reports from the crafters
        ├── proof.md          test results + review findings + final report
        ├── eval.md           only when the ready check set an eval
        └── lessons.md        only when DEBRIEF ran
```

`<quest>` is a short name for the quest, starting with the issue key when there is one (`482-order-export`), so two quests in one repository never share a folder.

**Rules**

- Write `decisions.md` **only after the ready check passes**. It is the one file that means "a human approved this". The others are records of the run, built from it.
- Update `status.md` on every stage change, and add each assumption (§7) the moment you take it.
- `.mainquest/` belongs in `.gitignore`.
- Keep `.mainquest/<quest>/` until the quest is closed: the user says it is finished, or the end action has been merged. The follow-up lane works for as long as the folder exists. Then delete it. It is not a permanent record.
- `history.md` is the one file that stays when a quest's folder is deleted. It holds a line per quest, a line per proposal made and a line per command written (by `/mainquest:new-command`, or by MAINQUEST itself, §8), never a request's full text and nothing secret. Deleting it only starts the count again.

**Resume.** A new session that finds `.mainquest/<quest>/` for the same quest reads `status.md`, compares the working copy with the recorded gear check (the stale check below), then records the new gear check and continues from the recorded stage. A follow-up request (§1) enters at RAID instead. If `decisions.md` exists, never ask its questions again.

**Stale state.** If the branch or HEAD no longer matches the gear-check record apart from this quest's own work branch and commits, or `updated` is older than the limit (7 days; the charter may shorten it), ask one question: continue / start over / discard. This is stop condition 6 (§7) applied at resume, so it may be asked after the ready check, and in the follow-up lane.

**`status.md` shape:**

```markdown
# STATUS
quest: export the order list as CSV
issue: none
lane: party
stage: RAID
ready_check_passed: 2026-03-04
end_action: push a branch, no PR
wipe_count: 0
gear_check: branch feature/order-export · HEAD 4c1d9ae · uncommitted: none
assumptions:
  - dates in the file use ISO 8601 (decisions.md is silent; matches the API) — undo: change the formatter in order_export
notes: the api crafter owns the export endpoint, the web crafter is waiting on its signature
updated: 2026-03-04
```

**`history.md` shape** — one line per quest, then the proposals made and the commands written:

```markdown
2026-03-04 · party · export a list as a file · instructions: run the linter before the tests
2026-03-09 · solo · add a currency to the currency table · instructions: none
command: add-currency · 2026-03-20 · written by MAINQUEST
suggested: a charter line for "run the linter before the tests" · 2026-03-20
```

---

## 12. Quick reference

| Stage | Role | Calls | Ready check | Artifact |
|---|---|---|---|---|
| SCOUT | raid leader | pending state, charter check, gear check, intake, the `mainquest:scout` agent (code sweep), baseline | — | `findings.md` |
| BRIEF | strategist | interview skill, challenge skill on the draft approach | **the only ready check** — every question, approach and end action included | `decisions.md` |
| STRAT | strategist | challenge skill | — (notice, no wait) | `blueprint.md` |
| RAID | raid leader → crafters | coding discipline, charter's scaffolding commands | — (stop conditions only, §7) | `build.md` |
| INSPECT | sentinel, inspector | tests, eval, code review, challenge, security review, equivalence check | — (final report) | `proof.md`, `eval.md` |
| TURN-IN | raid leader | the final report (§8) | — (not a question) | in `proof.md` |
| DEBRIEF | raid leader | — | — (proposes in the report, a person approves) | `lessons.md` |
| Side quest | as its file says | as its file says | as its file says | as its file says |

Each stage also runs the extras the charter lists for it (Stage extras).

In any stage, independent pieces of work, and research, go to other agents: after the check of §2 (Delegating), never before it.

### Commands

The rules are in §2. `go` as the last word of a stage command means "then run the rest of the loop".

| Command | Runs | Needs | Ends with |
|---|---|---|---|
| `/mainquest:run <quest>` | The whole loop, in the lane SCOUT picks | — | The final report |
| `/mainquest:scout <quest>` | SCOUT (§4) | A request, or an open quest | The lane and the unknowns · next: `/mainquest:brief` |
| `/mainquest:brief` | The ready check (§5) | `findings.md` | `decisions.md`, once the ready check passes · next: `/mainquest:strat` |
| `/mainquest:strat` | STRAT (§6) | `decisions.md` | `blueprint.md` · next: `/mainquest:raid` |
| `/mainquest:raid` | RAID (§7) | `decisions.md` and `blueprint.md` | `build.md` · next: `/mainquest:inspect` |
| `/mainquest:inspect` | INSPECT, the end action and the final report (§8) | `decisions.md` and `build.md` | The final report, or the command of the stage to go back to (§9) |
| `/mainquest:debrief` | DEBRIEF (§10) | `proof.md` of a quest whose INSPECT passed | The proposal |
| `/mainquest:status` | Nothing. It reads `.mainquest/` and changes no file | — | Each open quest with its stage, lane, age and next command, and the commands written and proposals made in the quest history |
| `/mainquest:solo <quest>` | The solo lane, whole (§1) | — | Its report. A quest that outgrows solo becomes a party quest, as §1 says |
| `/mainquest:followup <instruction>` | The follow-up lane (§1) | A quest whose `decisions.md` still exists | Its report |
| `/mainquest:review <pull request>` | The `pr-review` side quest | The side quest switched on in the charter | The side quest's report |
| `/mainquest:automate <cases>` | The loop, for turning manual test cases into automated tests, in the lane the quest calls for | The `mainquest:automate-manual-cases` skill | The final report with one row per case: its verdict, its test and its result |
| `/mainquest:new-command <name> <what it does>` | Writes a new command for this project | — | One new command file, uncommitted, and its line in the quest history |

### Capability table — what core's words mean in a given tool

Core uses the words in the left column. The Claude Code column ships with MAINQUEST. For another tool, fill in its own column.

| Core says | Claude Code | If the tool has nothing for it |
|---|---|---|
| Ask with options | `AskUserQuestion` | Print the options as a numbered list and wait for the answer |
| Delegate to another agent | A subagent (the `Agent` tool) | One agent wears the hats in turn |
| Sweep the code | The `mainquest:scout` agent, or the built-in `Explore` agent | Search and read it yourself |
| Invoke a skill | The `Skill` tool | Read the skill's file and follow it |
| A command the user types | A skill typed as `/<name>` (MAINQUEST's own are `/mainquest:<name>`), marked `disable-model-invocation: true` so that only the user starts it | The user asks for the same thing in words ("run only STRAT for the export quest"). The rules of §2 hold either way |
| Say that the core must be loaded, and remind before a code change | The plugin's `SessionStart` and `PreToolUse` hooks (`hooks/hooks.json`) | A line in that tool's instruction file |
| Set the effort level | `effort` when delegating, or in the agent's frontmatter | Run at the session's level, and say so at SCOUT step 5 and in the report |
| Read code on a mid-tier model | The `mainquest:scout` agent (`model: sonnet`, `effort: medium`) | Read at the session's level |
| Code review, security review | The built-in `code-review` and `security-review` | The inspector's checklist in §8 |

### Where each piece comes from

| Piece | Source | If it is missing |
|---|---|---|
| `mainquest:raid-leader` `mainquest:strategist` `mainquest:crafter` `mainquest:sentinel` `mainquest:inspector` `mainquest:scout` | `agents/` shipped with MAINQUEST, or the agents the charter maps the roles to | One agent wears the hats |
| `mainquest:interview` `mainquest:challenge` `mainquest:debug-steps` `mainquest:enlist` `mainquest:automate-manual-cases` | `skills/` shipped with MAINQUEST | The fallback in §3 |
| `mainquest:core` (this document), `mainquest:pr-review`, `mainquest:charter-template`, `mainquest:command-shape` | `skills/` shipped with MAINQUEST | Without the core there is no loop: say so and stop |
| `/mainquest:run` and the other commands of the table above | `skills/` shipped with MAINQUEST | Ask for the stage in words. The rules of §2 hold either way |
| Built-in review tools | The tool you run in | The inspector's checklist in §8. **Say plainly** that no built-in tool was available. Never skip silently |
| Intake source, knowledge sources | Whatever the charter connects under Sources | Work from what the user typed and from the code. Say so once |
| Scaffolding commands | The project, listed in the charter | Write the code normally |

---

## 13. Rules that are never bent

1. **Never skip the ready check on your own.** It is where a human decides, not where you notify them. Only three code-changing lanes run without a ready check of their own, and none is yours to widen: solo (inside the limits of §1), follow-up (inside answers a human already gave at an earlier ready check), and a side quest that a person switched on in the charter.
2. **Ask everything at the ready check, nothing after it.** No follow-up questions during STRAT, RAID or INSPECT. Not covered → decide, record the assumption, continue. Only a stop condition (§7) may ask again, and then all pending questions go in one round.
3. **Never ask a vague "does this look ok?"** Every question is asked with options a person can actually choose between.
4. **Never write code before the ready check passes** (the solo and follow-up lanes, and side quests without a ready check, excepted).
5. **Never report done without running the tests.** Tests that cannot run on this machine are reported as not run, never as passed.
6. **Never go back more than twice (two wipes, §9) without talking to a human.**
7. **Never over-engineer.** Small work takes the solo lane. Do not drag every stage onto a typo fix.
8. **Never take an irreversible or outward-facing step that nothing authorized.** The ready check authorizes one. So does a side quest the charter switched on, for exactly the steps its file names. In the solo lane, the user's own instruction for the quest authorizes the end action it names. The side quest and the solo instruction hold only within the limits §1 sets for them. Running long means not asking about choices inside the scope. It does not mean acting beyond it.
9. **Never start code-changing work without re-reading this file first.** This holds when the quest is handed to a raid leader agent too: the hand-off does not exempt the quest from the loop or its ready check. The raid leader runs the loop; it does not bypass it.
10. **Never ship a refactor without the before/after equivalence check.** The same tests on the code before and after, identical outputs. "The existing tests still pass" is not that check.
11. **Never touch work in the working copy that is not yours.** Other people's uncommitted work is not edited, moved, stashed or committed along with yours. When the working copy changes under you, stop (§7, condition 6).
12. **A charter adds and tightens. It never loosens.** A charter line that loosens core has no effect, and the user is told at SCOUT.
13. **Never invent data to stand in for a system that is not there.** Skip the step and say why.
14. **Never start work in parallel before the check of §2 passes.** Work that only looks separate (the same file, one piece that needs another's output, one device) runs in order. Parallel is for work that is really independent. It is not a way to look fast.
