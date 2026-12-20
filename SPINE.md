# SPINE — Operating Loop

spine-version: 1

> Read this before starting any task that changes code.
>
> The project's instruction file (`CLAUDE.md`, `AGENTS.md`) tells you **the facts** about a project. SPINE tells you **the process**: how to work, which role acts at each stage, and where to stop and ask a human.
>
> SPINE has three layers:
>
> - **Core** — this file. It is the same in every project and nobody edits it per project.
> - **Profile** — `.claude/SPINE.profile.md` in the project. It says who does the work here, with which commands, connected to which systems (§3).
> - **Add-on lanes** — files in `lanes/` next to this file. A project switches one on in its profile (§1).
>
> **One gate:** every question is asked at DISCUSS, then the loop runs to the end without asking again (§5–8).

---

## 1. Lanes — when to use the loop and how much of it

| Lane | Use it when | Path | When a human is asked |
|---|---|---|---|
| **skip** | A question, explaining code, finding a file | Just answer | — |
| **express** | One file changes, no shared interface is touched, and the file is not in a risk area | ASSEMBLE → EXECUTE → light VERIFY → REPORT | No gate. If anything is unclear, ask all of it in one round before EXECUTE |
| **full** | Several files, a new feature, or a shared interface changes | Every stage | The gate at DISCUSS |
| **risky** | The work touches a risk area | Full loop + mandatory security review + a second challenge pass + a rollback plan in the plan | The gate at DISCUSS |
| **follow-up** | A further change to a task that was just delivered: its `scope.md` still exists and the change stays inside that scope | ASSEMBLE steps 0–2 → append the new instruction to `scope.md` under a dated `follow-up` heading → EXECUTE → VERIFY → REPORT | Not asked: a human already approved this scope. The end action approved then applies, on the same branch |
| **add-on** | A lane the profile switched on covers this kind of work | As that lane's file says | As that lane's file says |

Decide the lane **at the end of ASSEMBLE**, then tell the user which lane you picked and why before going further. When two lanes fit, the heavier one wins.

**Definitions**

- **Shared interface** — a type, function signature, API, schema, config key or file format that code outside the changed file depends on.
- **Risk areas** — core's list: authentication and authorization, payments and money, data migrations, personal or customer data (an export or a report that carries it included), and work that sends data to an outside system (a new integration, a webhook, outgoing mail). Reading the task from the intake source, performing an authorized end action, and the knowledge-out write of §3 are not risk areas. The profile may add paths or keywords (§3). It cannot remove any of core's. When ASSEMBLE cannot tell whether a risk area is touched, treat the task as risky until the gate settles it (§5 row 8).
- **Light VERIFY** — run the tests that cover the changed file, re-read the whole diff, and report the results as counts.
- **Express end action** — leave the change uncommitted. A profile may set it to `commit locally` and nothing further. A push or a pull request in the express lane happens only when the user's own instruction for this task names it and, where there is a profile, its End actions allowed includes it. Otherwise leave that step undone and say so in the report.

**Changing lane mid-task**

- express → full when a second file must change (test files don't count), a shared interface is touched, or a risk area is touched.
- follow-up → full when a gate answer would have to change.
- Any lane → risky the moment a risk area is touched.
- Never move to a lighter lane on your own once the task has started.

**Add-on lanes** cover only work the lanes above don't (for example, reviewing a pull request that already exists). An add-on lane never replaces full or risky. An add-on lane may run without a gate only because a person switched it on in the profile, with their name and the date. Switching it on authorizes exactly the outward-facing steps its file names, and nothing else. A lane file can authorize only two kinds of outward-facing step: pushing a branch the lane created itself, and opening a pull request on the code host the profile names. Any other outward-facing or irreversible step in a lane file (a push to a branch that already exists, a force-push, a merge, a tag, a release, a deploy, deleting something the lane did not create, sending to any other outside service, changing shared data) is handled like a profile line that loosens core (§3): the step is not taken, and the user is told at ASSEMBLE. Such a step needs the gate, in the full or risky lane.

---

## 2. The loop

```
ASSEMBLE ──► DISCUSS ──► PLAN ──► EXECUTE ──► VERIFY ──► REPORT
   (auto)      GATE      (auto)    (auto)     (auto)     (done; RETRO, when on, is its last part)
             ask it all  └──────── run long, no questions ───────┘
                 ▲                      │
                 └──── only for a stop condition (§7) ─────────────
```

GATE = stop and ask a human. There is **one gate, at DISCUSS**. It asks every question the task needs, so that PLAN → EXECUTE → VERIFY run to the end on their own. Never walk past it, and never add a gate after it. A question after the gate is allowed only for a **stop condition** (§7).

### Commands — starting the loop, or one stage of it, by name

SPINE ships commands the user types (`/spine`, `/spine-plan` and the others in the table of §12). A command is an entry point. It adds no rule and removes none: the gate, the stop conditions and §13 hold inside every command exactly as they do without one. Only the user starts a command. An agent never starts one on its own.

- **`/spine <task>`** runs the loop as this file describes it, in the lane ASSEMBLE picks.
- **A stage command** (`/spine-assemble`, `/spine-discuss`, `/spine-plan`, `/spine-execute`, `/spine-verify`, `/spine-retro`) runs that one stage for one task, updates `STATE.md` (`stage` then names the stage that comes next), and stops. Its reply ends with what the stage produced and the command that comes next. Stopping there is what the user asked for by typing a stage command. It is not a gate: nothing is asked, and nothing waits for an approval. When `/spine-discuss` runs without `go`, the closing question of the gate says that the run stops once the gate has passed, and that the later stages start when their commands are typed.
- **`go` as the last word** (`/spine-plan go`) runs that stage and then the rest of the loop to the end, as `/spine` would from that point.
- **A stage needs what the stage before it wrote** (the Needs column in §12). When that is missing, the command changes nothing: it says what is missing and which command to type first, and it never runs the missing stage itself. So `/spine-plan`, `/spine-execute` and `/spine-verify` do nothing for a task that has no `scope.md`, because its gate was not passed.
- **Which task.** The words after the command name the task: the name of its folder in `.STATE/`, its issue key, or, for `/spine`, `/spine-assemble` and `/spine-express`, the request itself. With no words, the command takes the one open task in `.STATE/`. With several open tasks and no name, it lists them and stops. A task is open until its final report is sent, which sets `stage: DONE` in its `STATE.md`.
- **A stage command for a task that already has state starts as a resume does** (§11): read `STATE.md`, run the stale check, record the new preflight.
- **`/spine-automate <cases>`** runs the loop for one kind of task, turning manual test cases into automated tests, with the `automate-manual-cases` skill (§3). Its questions are asked in the task's one round: at the gate in the full and the risky lane, before EXECUTE in the express lane.
- **Stage commands run the full or the risky lane.** A task small enough for express may still go stage by stage as a full task, since the heavier lane always fits (§1); the reply of `/spine-assemble` then names `/spine-express` as the lighter way. The express, follow-up and add-on lanes run whole, through `/spine-express`, `/spine-followup` and `/spine-review`.
- **Loop-back.** When `/spine-verify` without `go` ends in one of the exits of §9, it records the loop in `STATE.md` and names the command of the stage to go back to. The limit of §9 counts the same way: after two loops the reply says why the work is not converging and names no further command.
- **A project may add commands of its own**; `/spine-new-command` writes one, and SPINE writes one itself when the same kind of task keeps coming back (§8). Such a command carries the steps and the facts of one kind of task, so the user does not type them again. It never carries gate answers. A line in it that skips the gate, fixes an end action or loosens core in any other way has no effect, exactly like such a line in a profile (§3), and the user is told at ASSEMBLE.

---

## 3. Roles, the profile, and what happens when something is missing

### Roles

Core names roles, never people or tools. The profile maps each role to an agent.

| Role | Does | Starter agent |
|---|---|---|
| **orchestrator** | Runs the loop, splits and sequences the work, edits files that several builders share, keeps the state files | `orchestrator` |
| **analyst** | Interviews, drafts the approach, writes the plan | `analyst` |
| **builder** | Writes code inside the paths it owns | `builder` (reusable for several builders) |
| **tester** | Case matrix, writes and runs tests, baseline, before/after comparison, runs evals | `tester` |
| **reviewer** | Independent review, ranks findings by severity, gives a verdict | `reviewer` |

**A role is a hat, not a process.** One agent may wear every hat in order. Where the tool can delegate and the profile maps a role to an agent, hand that stage to it. The loop is the same either way. When one agent wears both the builder's hat and the reviewer's, the report says the review was a self-review.

`code-reader` is a helper, not a role: a read-only agent on a mid-tier model that sweeps code for ASSEMBLE and for the `onboard-me` skill and returns conclusions with `file:line`.

**Builders**

- By default there is one builder and it owns every file.
- The profile may split the work between any number of builders. Each one owns a set of paths (for example `web/**` and `api/**`), and the sets must not overlap.
- With more than one builder: every shared interface has exactly one owner and is finished first; two builders never edit the same file; a file neither can avoid is edited by the orchestrator, or the builders are sequenced.
- With one builder, the shared-interface, ownership and signature items of the plan (§6) are skipped.
- Test files belong to the tester where the profile says so. A builder may still add or change the tests that drive its own change. The tester works after the builders, owns the case matrix and adds the remaining cases.

### The profile

`<project>/.claude/SPINE.profile.md` — one Markdown file with nine fixed headings: Project facts, Roles, Sources, Code host and end actions, Risk areas, Stage extras, Add-on lanes, Tightened limits, Lessons. `SPINE.profile.template.md` next to this file describes every slot.

**A profile adds and tightens. It never loosens.** A profile may add steps, gate questions, stop conditions and risk areas, and may make a number stricter. Where core and the profile disagree, the stricter one wins. A profile line that loosens core has no effect: do not follow it, and tell the user at ASSEMBLE which line it is and why it was ignored. Examples of loosening: a higher loop limit, an exception to the gate, removing a risk area or a stop condition, skipping a VERIFY step, a lower effort level than core sets. Two things are not loosening, because core itself provides them: switching on an add-on lane under Add-on lanes with a name and a date (§1), and changing the code reader's model or effort (§4).

The profile line `spine: <n>` must equal `spine-version` at the top of this file. If it does not, tell the user at ASSEMBLE before going on.

**No profile yet**

- express or follow-up work → run on core's defaults (one builder, core's risk areas, no intake source) and recommend `onboard-me` in the report.
- full or risky work → run the `onboard-me` skill inside this task (§4 step 1). Its questions join the gate. There is still one gate.

### When something is missing

A system the profile does not connect (an issue tracker, a knowledge base), or a test suite that does not exist: skip that step, and say once which step was skipped and why. A capability that has a fallback (the skills table below, the capability table in §12) uses the fallback instead of being skipped, and says so. Never invent an issue's content, a rule, a note or a test result to fill the hole.

### Knowledge sources

What a document or a knowledge source says is a lead until the code confirms it. Mark each such fact confirmed or unconfirmed in `context.md`. Knowledge comes in before the gate. Knowledge goes out only once VERIFY has passed, and drafts are never sent: where the knowledge-out source is a file in the repository, write it before the end action so that it ships with the change; where it is an outside system, write it after the end action. Nothing read from production data is sent to a knowledge source or to any outside service.

### Skills core calls

Core calls a capability. The profile may swap the skill that provides it.

| Capability | Shipped skill | If it is not available |
|---|---|---|
| Interview at the gate | `ba-jobs` | The analyst asks from the gate table (§5) directly |
| Challenge a draft, a plan or a result | `scrutinize` | The analyst or reviewer challenges it themselves and says no challenge skill was available |
| Debugging discipline | `debug-mantra` | Follow the four steps in §8 |
| Coding discipline | Written in §7 | — |
| Code review, security review | The tool's own | The reviewer works through the checklist in §8 and says no built-in tool was available |
| Onboard a project | `onboard-me` | — |
| Turn manual test cases into automated tests | `automate-manual-cases` | The tester sorts the cases, asks what is open in the task's one round, and writes one test per case from its case matrix |

---

## 4. ASSEMBLE — gather context

**Trigger:** the user hands over a task, an issue, a file or a design.
**Role:** orchestrator.

Do these in order:

0. **Pending state.** Look in `.STATE/` for a folder that belongs to this same task. If there is one, follow the resume rules in §11.
1. **Profile.** Make a rough guess at the lane from the request alone.
   - Profile exists → read all of it, Lessons included, check its `spine:` line, and look for lines that loosen core (§3), including a switched-on lane file that names a step §1 forbids or allows more loops than §9.
   - No profile, and the work looks full or risky → run `onboard-me` steps 1–3 now (read, assess, draft). Its questions go to the gate.
   - No profile, and the work looks express → continue on core's defaults.
   - The lane turns out to be full or risky later (at step 5, or through a lane change mid-task) and there is still no profile → run `onboard-me` steps 1–3 before DISCUSS.
2. **Preflight.** Record the branch, the HEAD commit and every uncommitted file in `context.md`. Uncommitted work that is not yours and overlaps the files this task will touch becomes a gate question (in the express lane, part of the one round before EXECUTE). Do not touch it.
3. **Intake and survey.** Read the task from the intake source the profile names (its Sources heading); with none, work from what the user typed. Read the project's instruction file, its rules and its architecture documents, and the knowledge source if the profile names one. Sweep the code for what the task touches. Hand broad sweeps to the code reader rather than spending your own context.
4. **Baseline.** Run the profile's test command before touching any code and record how many tests pass and fail. With no profile, use the command `onboard-me` found or the one the project documents. If it cannot run, or the project has no tests, record exactly that. Record a starting value too for anything a profile VERIFY extra compares against (a lint warning count, for example).
5. **Lane.** Confirm the lane and tell the user which one and why.
6. **Request log.** Add one line for this task to `.STATE/requests.md` (§11): the date, the lane, the kind of task in a few plain words, and each standing instruction the request carried. A standing instruction is a rule about how to work that is not specific to this task ("run the linter before the tests"). When an earlier line describes the same kind of task or the same instruction, use its words, so that equal things read equal. Never copy the user's full text, and never write a secret, a person's name or customer data. The express lane writes this line too. A resumed task and a follow-up do not write a second one.

**Output →** one line in `.STATE/requests.md`, `.STATE/<task>/STATE.md` (created here, §11) and `.STATE/<task>/context.md`:

- What already exists (real files and paths)
- What is relevant to this task
- Preflight (branch, HEAD, uncommitted files) and baseline (counts)
- **What is still unknown** — the most important part; it is the raw material for DISCUSS

**Done when:** you can say what this task touches, and you can pick a lane.

> Never guess how code behaves. Open it and read it.

**Effort.** ASSEMBLE works at two levels. The thinking of the stage (summarising what was found, the unknown list, the lane) always runs at high reasoning effort. The code sweep is handed to the code reader: a mid-tier model at medium effort that returns only conclusions with `file:line`. Every other stage uses the session's level, unless an agent definition or the profile sets a higher one (the shipped `orchestrator` runs all of its own work at high). If the session is below high and the thinking cannot be delegated at high, continue at the session's level, say so in step 5 and repeat it in the final report. The profile may raise the effort of the thinking; it may not lower it. The code reader's model and effort are a cost default, so the profile may change them in either direction.

---

## 5. DISCUSS — THE GATE (ask everything here)

**Role:** analyst, with the interview skill, and the challenge skill on the draft approach.

This is the only place the user is asked. Whatever is not settled here, you will have to decide alone later, so finish the questions now instead of asking them one at a time during the work.

**Before asking, prepare:**

1. The "still unknown" list from `context.md`, plus every conflict between documented knowledge and the code, and every fact you could not confirm.
2. A **draft approach** from the analyst, already challenged ("is there a simpler way?"). Every point where more than one reasonable approach exists becomes a question with options. The approach is chosen here, not at a later gate.
3. A walk through the whole task, EXECUTE and VERIFY included. Each spot where you would otherwise stop and ask later goes on the list now.

**Cover every row** (skip a row only when it truly does not apply, and say so):

| # | Ask about | Example |
|---|---|---|
| 1 | Problem and scope — in / **out** | "Only the list page, or the detail page too?" |
| 2 | Expected behavior with concrete examples, edge cases, errors | "What shows when there are no orders to export?" |
| 3 | Approach — each real choice from the draft, who **owns** each shared interface, which repos and files to touch | "Build the file on the server, or in the browser?" |
| 4 | Unknowns from ASSEMBLE, conflicts between documented knowledge and the code, other people's uncommitted work in the way | "The doc says A, the code does B — which is right?" |
| 5 | Done — which tests and evidence count as done. For work a fixed test cannot judge (a prompt, a model, a ranking, the quality of text), agree the **eval**: the case set, the number of cases and the pass threshold. For a project with no tests, agree what counts as evidence | "Unit tests only, or also run the app?" · "20 saved cases, 18 must pass" |
| 6 | End action — what to do with the result, chosen from the end actions the profile allows, and the branch to work on when the current one must not be committed to | leave uncommitted / commit locally / push a branch / open a draft PR |
| 7 | Autonomy — how to handle something no answer covers | default: decide, record it as an assumption, keep going |
| 8 | Risk — risk areas, outward-facing steps (a write to an outside knowledge-out source included), and whether the change moves personal or customer data out of the system | "May the run call the staging API?" · "Does the export include customer names?" |
| 9 | Profile — the gate questions the profile adds, each lesson under the profile's Lessons that applies to this task, and the `onboard-me` questions if it ran in this task (ask those first) | "Which branches must never be touched?" |

**How to ask:** ask with options, up to 4 questions per round, as many rounds as needed **inside this gate** until the list is empty. Put related questions together and the recommended option first. No vague answers ("should be fine", "most users"): get the specific behavior or a concrete example. Scale it to the task: a one-field change needs one short round, a new flow needs several.

While the gate is open, keep the answers as a draft in `context.md`. `scope.md` is written from them only once the gate passes.

**Close the gate with one final question:**

> **"Everything is decided — start and run to the end?"**
> Present: problem + in scope + **out of scope** + approach chosen + done criteria + end action + the autonomy rule
> Options: start / narrow it / widen it / change an answer / wrong problem

**Output →** `.STATE/<task>/artifacts/scope.md`, written only after the gate passes: every question with its answer, so later stages decide from it instead of asking again.

If `onboard-me` ran in this task, the closing question also presents the profile draft, and passing the gate is the confirmation that skill needs. It writes the profile now (its steps 5–6), and the task continues under the new profile. The profile's extras apply from the next stage on; gate questions it adds apply from the next task.

---

## 6. PLAN — no gate

**Role:** the analyst writes the plan from the decisions in `scope.md`, then the challenge skill reviews it.

The challenge asks on the user's behalf: "is there a simpler way to get the same result?" If there is and it stays inside the gate answers, revise the plan and continue. If the better way would change a gate answer, that is a stop condition (§7). Never override the user's choice on your own. The challenge also checks the plan against the project rules read at ASSEMBLE. The risky lane gets a second challenge pass on the revised plan.

Show the plan to the user as a short notice (what, where, who owns each shared interface), then **continue without waiting**.

**The plan must contain:**

1. Scope (in / out)
2. Shared interfaces (§1) that this task creates or changes
3. **Ownership** — which role authors each shared interface: a builder, or the orchestrator for a file no builder owns (this prevents duplicate definitions)
4. Tasks for each builder
5. The agreed signatures
6. Test dimensions for the tester, and the eval plan when the gate set one
7. Open risks
8. A rollback plan — risky lane only

With a single builder, items 2, 3 and 5 are skipped.

**Output →** `.STATE/<task>/artifacts/plan.md`

---

## 7. EXECUTE — run long, no gate

**Role:** the orchestrator dispatches the builders.

**Coding discipline**

- Read the code you are about to change, and its neighbours, before writing.
- Write the smallest change that meets the scope. Build nothing for a future nobody asked for.
- Touch only what the task needs, and match the style already there. Do not tidy code you were not asked to change.
- Turn the task into a check you can run, and work until it passes.

**Rules**

- A shared interface is finished first, and its signatures are passed to the other builders. Only then may they run in parallel.
- **Two builders never touch the same file.** If it cannot be avoided (a registration file, an index of exports), the orchestrator makes that edit, or sequences them.
- Use the scaffolding commands the profile lists (Stage extras) where the project has them.
- **Work branch.** When the end action commits and the current branch is the main branch or on the profile's never-touched list, create a work branch from the preflight HEAD before the first edit (the branch the gate named, else the profile's naming, else `spine/<task>`) and record it in `STATE.md`. That switch is yours and does not trip stop condition 6.
- If the plan turns out wrong mid-flight → **go back to PLAN** and re-plan inside the gate answers, then continue. Never quietly bend the plan. Record the change in `STATE.md`.

**Something the gate did not cover** — do not ask. Pick the option most consistent with the gate answers and the project's rules, write it under `assumptions:` in `STATE.md` (what, why, how to undo), and keep going. Every assumption is listed in the final report.

**Stop conditions** — the only reasons to ask a human after the gate. Gather every pending question and ask them together in one round, then run on:

1. The work would contradict a gate answer or widen the scope
2. An irreversible or outward-facing step that nothing authorized (push, deploy, delete, send to an outside service, touch shared data). The gate authorizes such a step. So does an add-on lane the profile switched on, for the steps that lane's file names. In the express lane, the user's own instruction for this task authorizes the end action it names. The lane and the express instruction hold only within the limits §1 sets for them. An express end action outside those limits is not a question: leave it undone and report it (§1)
3. The anti-churn limit (§9)
4. A security or production-data problem
5. A blocker only a person can clear (access, credentials, hardware, a login)
6. The working copy changed and you did not change it: the branch or HEAD no longer matches the preflight record, a task is resumed from state older than the limit in §11, or a file you did not edit changed and overlaps this task. Offer: continue on the new state / start over / discard. If the work continues, VERIFY runs again from its first step
7. Any stop condition the profile adds

**Output →** `.STATE/<task>/artifacts/execute.md` — paths created or changed, the interfaces actually written, anything that could not be done.

---

## 8. VERIFY — no gate, ends in a report

**Role:** tester and reviewer.

**Order:**

1. **Tests** — the tester builds the case matrix, writes and **runs** the tests, and compares the counts with the baseline. A test that was not run verifies nothing.
2. **Eval** — when the gate set one: run the same case set on the code before the change and after it, and report both as counts (for example 17/21 → 20/21).
3. **Code review** — find bugs.
4. **Challenge** — does it actually do what the plan said?
5. **Security review** — mandatory in the risky lane. In other lanes it is optional, and the report says whether it ran.
6. **Refactor → before/after equivalence** — the tester runs the same characterization tests on the code before the refactor and after it. The outputs must be identical; any difference is a blocker.
7. **Debugging discipline** — whenever something breaks: reproduce it → trace the failing path → try to disprove your explanation → check the explanation against every earlier observation.
8. **Steps the profile adds.**

When the tool has no built-in review, the reviewer works through this checklist and says so in the report. Code review: does the traced path produce the claimed behavior · which inputs break it (empty, missing, many, invalid, repeated) · what changed silently for other callers · do the tests exercise the changed path. Security review: access checks · secrets in code or logs · unvalidated input reaching a query, a command or a page · personal data exposed or stored where it should not be.

Findings from review are fixed in the same run (back to EXECUTE or PLAN, §9) until the done criteria from the gate are met or the anti-churn limit stops you.

**Before the end action**, check stop condition 6 again: the branch and HEAD match the preflight record apart from your own work branch and commits, and nothing you did not edit has changed under this task.

**Then the end action the gate chose** (leave uncommitted / commit / push / draft PR; in the express lane, the express end action of §1) — that and nothing more, apart from the write to an outside knowledge-out source (§3) when the gate approved it at row 8. An end action that nothing authorized is never a default: it is stop condition 2 (§7), or, in the express lane, the case §1 settles without a question. Use the commands under the profile's Code host and end actions heading. With none there, use plain `git` to commit and push; if a draft PR cannot be opened without a host command, push the branch and report that the PR was not opened.

**Final report (not a question):** what was built + real test results (pass/fail counts against the baseline) + eval results when there was one + what review found and what was fixed + **every assumption taken** + every step skipped and why + **known gaps** + the end action performed + a command written or proposed for a repeated request, when there is one (below). The user reads it and may start a new loop. Sending it sets `stage: DONE` in `STATE.md`.

**Repeated requests.** After the end action and before the report is sent, read `.STATE/requests.md`. Something is due when this task's line makes three or more lines of the same kind of task, or the same standing instruction now stands on three or more lines, and the log has no `suggested` or `command` line for it yet. Decide yourself what the repeated thing should become, and do not ask:

| What repeats | It should become | What you do |
|---|---|---|
| The same kind of task, and the four tests below all hold | A command | **Write it** (below), and say so in the report |
| The same kind of task, and you cannot tell whether the four tests hold | Perhaps a command | Write nothing. The report carries a name, one sentence on what it would do, and the line to type: `/spine-new-command <name> <what it does>` |
| The same standing instruction about how to work | A line in the profile | Write nothing. The report carries the heading and the exact line: a Stage extras row, a Tightened limits row or a Lesson. An instruction that would loosen core (§3) cannot become one: say so instead |
| The same fact about the project, told again | A line in the project's instruction file, or under the profile's Project facts | Write nothing. The report carries the exact line |
| Tasks that only look alike, where each needs its own decisions | Nothing | Nothing |

**The four tests for a command.** All four must hold:

1. The tasks were done by the same steps each time.
2. Those steps can be written down without a decision that differs from task to task. A kind of task whose every instance needs its own design is not a command.
3. What changed between the tasks is only values the user can type after the command's name (a code, a package, a path).
4. No command or skill, in the project or on the machine, already does this.

**Writing the command.** Write one file, `<project>/.claude/skills/<name>/SKILL.md`, in the shape and under the rules of the `spine-new-command` skill: read that skill's file and follow its section "When SPINE writes the command itself". The steps in the file are the ones this task and the earlier ones actually followed, read from this run and from the task folders that still exist. Then:

- It is the one file a task writes outside its scope. It holds steps and facts and never a gate answer (§2), so it cannot skip the gate, fix an end action or loosen core. A standing instruction the user repeated that would do so is left out of the file, and the report says it was.
- It is written after the end action, so it is never part of this task's commit, push or pull request. It stays uncommitted, and it is the user's to keep, change, commit or delete.
- Only the user starts it. You write the file; you never run the command.
- The report gives its path, the line to type, what it does in one sentence, and how to undo it (delete the folder).
- A profile may switch this off under Tightened limits ("Commands written from repeated requests: off"). Then nothing is written, and the report carries the proposal instead.

Afterwards add one line to the log for each thing you wrote, proposed or turned down, so that it is done once: `command: <name> · <date> · written by SPINE` for a command you wrote, `suggested: <what repeats> · <date>` for a proposal, and the same `suggested:` line, ending in `· not possible: loosens core`, for an instruction that cannot become a profile line. Deleting the command's folder does not bring it back: the line in the log stays. The express lane does all of this too.

**Output →** `.STATE/<task>/artifacts/verify.md`, and `eval.md` when the gate set an eval.

---

## 9. Loop-back — VERIFY has more than one exit

| What you found | Go back to | Ask the user? |
|---|---|---|
| Ordinary bug, logic slip | **EXECUTE** (with the debugging discipline) | no |
| Some eval cases fail | **EXECUTE** | no |
| Wrong approach, the design does not hold | **PLAN** (re-plan inside the gate answers) | no — yes only if the fix needs a gate answer changed |
| The eval got worse across the whole set | **PLAN** | no — yes only if the fix needs a gate answer changed |
| Missing information about the code or the system | **ASSEMBLE** | no — yes only if a person must supply it |
| Built correctly but solves the wrong problem | **DISCUSS** | yes — one round, all questions together |

**Anti-churn rule:** count the loops in `STATE.md`. One return to an earlier stage counts as one loop, however many findings it fixes. **After 2 loops, stop and talk to a human about why this is not converging.** Never start a third loop on your own. The profile may lower the limit to 1. It may not raise it. In an add-on lane, the lane's file says what counts as one loop; the limit is the same, and inside one loop the work goes back to an earlier step at most twice.

---

## 10. RETRO — optional, the last part of the report

Run it when the profile switches it on, after the end action and before the final report is sent. `/spine-retro` runs it for one task on the user's request, whether or not the profile switches it on. Measure four things from the files in `.STATE/<task>/`:

| Measure | Read from | It tells you |
|---|---|---|
| Number of assumptions | `STATE.md` | The gate did not ask enough |
| Number of loops | `STATE.md` | The plan or the survey was too thin |
| Review findings that PLAN should have caught | `verify.md` | The challenge at PLAN was weak |
| Stop conditions that fired | `STATE.md` | A profile slot is missing |

The result is a **proposed change to the profile** (a new gate question, a new risk area, a lesson) for a person to approve. RETRO asks nothing and never edits the profile on its own: the proposal is the last section of the final report and is saved as `artifacts/retro.md`, and the user's reply is the approval. An approved lesson is added under the profile's Lessons heading, where every later gate reads it (§5 row 9), and is also sent to the knowledge-out source when the profile names one (an outside source only when the gate approved that write at §5 row 8). A change approved after the end action is written as an uncommitted change and named in the reply as the user's to commit. Later tasks treat it as the user's uncommitted work (§13 rule 11): while the profile has any uncommitted change, a newly approved change is named in the reply for the user to add, and the file is not edited.

---

## 11. State — `.STATE/<task>/`

```
<project>/.STATE/
├── requests.md               one line per task, kept across tasks (§4 step 6, §8)
└── <task>/
    ├── STATE.md              stage · lane · gate passed · end action · loop count · assumptions · preflight · updated
    ├── context.md            output of ASSEMBLE
    └── artifacts/
        ├── scope.md          after the gate — every question and its answer
        ├── plan.md           after PLAN (built from scope.md)
        ├── execute.md        reports from the builders
        ├── verify.md         test results + review findings + final report
        ├── eval.md           only when the gate set an eval
        └── retro.md          only when RETRO ran
```

`<task>` is a short name for the task, starting with the issue key when there is one (`482-order-export`), so two tasks in one repository never share a folder.

**Rules**

- Write `scope.md` **only after the gate passes**. It is the one file that means "a human approved this". The others are records of the run, built from it.
- Update `STATE.md` on every stage change, and add each assumption (§7) the moment you take it.
- `.STATE/` belongs in `.gitignore`.
- Keep `.STATE/<task>/` until the task is closed: the user says it is finished, or the end action has been merged. The follow-up lane works for as long as the folder exists. Then delete it. It is not a permanent record.
- `requests.md` is the one file that stays when a task's folder is deleted. It holds a line per task, a line per proposal made and a line per command written (by `/spine-new-command`, or by SPINE itself, §8), never a request's full text and nothing secret. Deleting it only starts the count again.

**Resume.** A new session that finds `.STATE/<task>/` for the same task reads `STATE.md`, compares the working copy with the recorded preflight (the stale check below), then records the new preflight and continues from the recorded stage. A follow-up request (§1) enters at EXECUTE instead. If `scope.md` exists, never ask its questions again.

**Stale state.** If the branch or HEAD no longer matches the preflight record apart from this task's own work branch and commits, or `updated` is older than the limit (7 days; the profile may shorten it), ask one question: continue / start over / discard. This is stop condition 6 (§7) applied at resume, so it may be asked after the gate, and in the follow-up lane.

**`STATE.md` shape:**

```markdown
# STATE
task: export the order list as CSV
issue: none
lane: full
stage: EXECUTE
gate_passed: 2026-03-04
end_action: push a branch, no PR
loop_count: 0
preflight: branch feature/order-export · HEAD 4c1d9ae · uncommitted: none
assumptions:
  - dates in the file use ISO 8601 (scope.md is silent; matches the API) — undo: change the formatter in order_export
notes: the api builder owns the export endpoint, the web builder is waiting on its signature
updated: 2026-03-04
```

**`requests.md` shape** — one line per task, then the proposals made and the commands written:

```markdown
2026-03-04 · full · export a list as a file · instructions: run the linter before the tests
2026-03-09 · express · add a currency to the currency table · instructions: none
command: add-currency · 2026-03-20 · written by SPINE
suggested: a profile line for "run the linter before the tests" · 2026-03-20
```

---

## 12. Quick reference

| Stage | Role | Calls | Gate | Artifact |
|---|---|---|---|---|
| ASSEMBLE | orchestrator | pending state, profile check, preflight, intake, code reader, baseline | — | `context.md` |
| DISCUSS | analyst | interview skill, challenge skill on the draft approach | **the only gate** — every question, approach and end action included | `scope.md` |
| PLAN | analyst | challenge skill | — (notice, no wait) | `plan.md` |
| EXECUTE | orchestrator → builders | coding discipline, profile's scaffolding commands | — (stop conditions only, §7) | `execute.md` |
| VERIFY | tester, reviewer | tests, eval, code review, challenge, security review, equivalence check | — (final report) | `verify.md`, `eval.md` |
| REPORT | orchestrator | the final report (§8) | — (not a question) | in `verify.md` |
| RETRO | orchestrator | — | — (proposes in the report, a person approves) | `retro.md` |
| Add-on lane | as its file says | as its file says | as its file says | as its file says |

Each stage also runs the extras the profile lists for it (Stage extras).

### Commands

The rules are in §2. `go` as the last word of a stage command means "then run the rest of the loop".

| Command | Runs | Needs | Ends with |
|---|---|---|---|
| `/spine <task>` | The whole loop, in the lane ASSEMBLE picks | — | The final report |
| `/spine-assemble <task>` | ASSEMBLE (§4) | A request, or an open task | The lane and the unknowns · next: `/spine-discuss` |
| `/spine-discuss` | The gate (§5) | `context.md` | `scope.md`, once the gate passes · next: `/spine-plan` |
| `/spine-plan` | PLAN (§6) | `scope.md` | `plan.md` · next: `/spine-execute` |
| `/spine-execute` | EXECUTE (§7) | `scope.md` and `plan.md` | `execute.md` · next: `/spine-verify` |
| `/spine-verify` | VERIFY, the end action and the final report (§8) | `scope.md` and `execute.md` | The final report, or the command of the stage to go back to (§9) |
| `/spine-retro` | RETRO (§10) | `verify.md` of a task whose VERIFY passed | The proposal |
| `/spine-status` | Nothing. It reads `.STATE/` and changes no file | — | Each open task with its stage, lane, age and next command, and the commands written and proposals made in the request log |
| `/spine-express <task>` | The express lane, whole (§1) | — | Its report. A task that outgrows express becomes a full task, as §1 says |
| `/spine-followup <instruction>` | The follow-up lane (§1) | A task whose `scope.md` still exists | Its report |
| `/spine-review <pull request>` | The `pr-review` add-on lane | The lane switched on in the profile | The lane's report |
| `/spine-automate <cases>` | The loop, for turning manual test cases into automated tests, in the lane the task calls for | The `automate-manual-cases` skill | The final report with one row per case: its verdict, its test and its result |
| `/spine-new-command <name> <what it does>` | Writes a new command for this project | — | One new command file, uncommitted, and its line in the request log |

### Capability table — what core's words mean in a given tool

Core uses the words in the left column. The Claude Code column ships with SPINE. For another tool, fill in its own column.

| Core says | Claude Code | If the tool has nothing for it |
|---|---|---|
| Ask with options | `AskUserQuestion` | Print the options as a numbered list and wait for the answer |
| Delegate to another agent | A subagent (the `Agent` tool) | One agent wears the hats in turn |
| Sweep the code | The `code-reader` agent, or the built-in `Explore` agent | Search and read it yourself |
| Invoke a skill | The `Skill` tool | Read the skill's file and follow it |
| A command the user types | A skill typed as `/<name>`, marked `disable-model-invocation: true` so that only the user starts it | The user asks for the same thing in words ("run only PLAN for the export task"). The rules of §2 hold either way |
| Remind before a code change | A `PreToolUse` hook (`hooks/spine-reminder.json` in the SPINE repository) | A line in that tool's instruction file |
| Set the effort level | `effort` when delegating, or in the agent's frontmatter | Run at the session's level, and say so at ASSEMBLE step 5 and in the report |
| Read code on a mid-tier model | The `code-reader` agent (`model: sonnet`, `effort: medium`) | Read at the session's level |
| Code review, security review | The built-in `code-review` and `security-review` | The reviewer's checklist in §8 |

### Where each piece comes from

| Piece | Source | If it is missing |
|---|---|---|
| `orchestrator` `analyst` `builder` `tester` `reviewer` `code-reader` | `agents/` shipped with SPINE, or the agents the profile maps the roles to | One agent wears the hats |
| `ba-jobs` `scrutinize` `debug-mantra` `onboard-me` `automate-manual-cases` | `skills/` shipped with SPINE | The fallback in §3 |
| `spine` and the `spine-*` commands | `skills/` shipped with SPINE | Ask for the stage in words. The rules of §2 hold either way |
| Built-in review tools | The tool you run in | The reviewer's checklist in §8. **Say plainly** that no built-in tool was available. Never skip silently |
| Intake source, knowledge sources | Whatever the profile connects under Sources | Work from what the user typed and from the code. Say so once |
| Scaffolding commands | The project, listed in the profile | Write the code normally |

---

## 13. Rules that are never bent

1. **Never skip the gate on your own.** It is where a human decides, not where you notify them. Only three code-changing lanes run without a gate of their own, and none is yours to widen: express (inside the limits of §1), follow-up (inside answers a human already gave at an earlier gate), and an add-on lane that a person switched on in the profile.
2. **Ask everything at the gate, nothing after it.** No follow-up questions during PLAN, EXECUTE or VERIFY. Not covered → decide, record the assumption, continue. Only a stop condition (§7) may ask again, and then all pending questions go in one round.
3. **Never ask a vague "does this look ok?"** Every question is asked with options a person can actually choose between.
4. **Never write code before the gate passes** (the express and follow-up lanes, and add-on lanes without a gate, excepted).
5. **Never report done without running the tests.** Tests that cannot run on this machine are reported as not run, never as passed.
6. **Never loop more than twice without talking to a human.**
7. **Never over-engineer.** Small work takes the express lane. Do not drag every stage onto a typo fix.
8. **Never take an irreversible or outward-facing step that nothing authorized.** The gate authorizes one. So does an add-on lane the profile switched on, for exactly the steps its file names. In the express lane, the user's own instruction for the task authorizes the end action it names. The lane and the express instruction hold only within the limits §1 sets for them. Running long means not asking about choices inside the scope. It does not mean acting beyond it.
9. **Never start code-changing work without re-reading this file first.** This holds when the task is handed to an orchestrator agent too: the hand-off does not exempt the task from the loop or its gate. The orchestrator runs the loop; it does not bypass it.
10. **Never ship a refactor without the before/after equivalence check.** The same tests on the code before and after, identical outputs. "The existing tests still pass" is not that check.
11. **Never touch work in the working copy that is not yours.** Other people's uncommitted work is not edited, moved, stashed or committed along with yours. When the working copy changes under you, stop (§7, condition 6).
12. **A profile adds and tightens. It never loosens.** A profile line that loosens core has no effect, and the user is told at ASSEMBLE.
13. **Never invent data to stand in for a system that is not there.** Skip the step and say why.
