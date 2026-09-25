# SPINE — Operating Loop

> Read this before starting any task, before touching code.
>
> CLAUDE.md tells you **the facts** about a project · SPINE.md tells you **the process** — how to work, who to call at each stage, and where to stop and ask a human.

---

## 1. When to use it / when to skip it

| Situation | What to do |
|---|---|
| A question, explaining code, finding a file | **Skip SPINE** — just answer |
| One-file change, no contract/schema touched | **Express lane** → ASSEMBLE → EXECUTE → light VERIFY (skip GATE 1-2) |
| New feature, multiple layers, contract change | **Full loop** |
| Touches payment / auth / migration / customer data | **Full loop + mandatory** `security-review` and a second `scrutinize` pass |

Decide the lane **at the end of ASSEMBLE**, then tell the user which lane you picked and why before going further.

---

## 2. The Loop

```
   ┌──────────────────────────────────────────────────────┐
   │                                                      │
   ▼                                                      │
ASSEMBLE ──► DISCUSS ──► PLAN ──► EXECUTE ──► VERIFY ─────┘
   (auto)     🚪GATE 1   🚪GATE 2   (auto)     🚪GATE 3
                 ▲          ▲          ▲
                 └──────────┴──────────┘
                   loop back by problem type
```

🚪 = stop and ask a human. Never walk past one on your own.

---

## 3. ASSEMBLE — gather context

**Trigger:** the user hands over a task / ticket / JSON / design
**Who:** you (or `alice` if it's feature work)

**Call:**
- `jira-task` skill — when given a ticket key or card name
- `Explore` agent — to locate the relevant code (broad sweeps belong in a subagent; don't burn your own context)
- Read that project's `CLAUDE.md`, `.claude/rules/`, and architecture docs

**Output →** `.STATE/context.md`
- What already exists (real files + paths)
- What's relevant to this task
- **What's still unknown** ← the most important part; this is the raw material for DISCUSS

**Done when:** you can say what this task touches, and you can pick a lane (express / full / risky).

> Never guess how code behaves — open it and read it.

---

## 4. DISCUSS — 🚪 GATE 1

**Who:** `abdul` (SA/BA) + the `ba-jobs` skill

`abdul` interviews the user, starting from the "still unknown" list in context.md. `ba-jobs` is the discipline that governs it: no vague answers ("should be fine", "most users") — demand specific behavior or a concrete example.

Scale the interview to the task — a one-field change doesn't need nine lenses of interrogation.

**🚪 GATE 1 — ask via `AskUserQuestion`:**
> **"Is this the right problem, and is the scope right?"**
> Present: problem statement + in scope + **out of scope** + open questions
> Options: ✅ correct / ✂️ narrow it / ➕ widen it / ❌ wrong problem

**Output →** `.STATE/artifacts/scope.md` (written only after the gate passes)

---

## 5. PLAN — 🚪 GATE 2

**Who:** `abdul` drafts the plan → the `scrutinize` skill reviews it **before** it reaches the user

`scrutinize` asks on the user's behalf: "is there a simpler way to get the same result?" If there is, revise the plan first. Never hand a human a plan that hasn't been challenged yet.

**The plan must contain:**
1. Scope (in / out)
2. Shared contract — the entities/interfaces/use cases both sides depend on
3. **Ownership** — who authors that contract (most important; prevents duplicate definitions)
4. Presentation-side tasks (`arun`)
5. Data-side tasks (`dara`)
6. Agreed contract signatures
7. Test dimensions (for `sherlock`)
8. Open risks

**🚪 GATE 2 — ask via `AskUserQuestion`:**
> **"Is this the right approach, and who owns the contract?"**
> Present: approach summary + files to be touched + ownership + risks
> Options: ✅ approve / 🔄 different approach / 🔀 split differently / ⬅️ back to DISCUSS

**Output →** `.STATE/artifacts/plan.md`

---

## 6. EXECUTE — run long, no gate

**Who:** `alice` dispatches `arun` ∥ `dara`

**Rules:**
- Load `karpathy-guidelines` for coding discipline — surgical changes, no over-engineering, no building for hypothetical futures
- The contract must be finished first, then its signatures passed to the other specialist → only then can they run in parallel
- **Never let two specialists touch the same file.** If unavoidable (DI registration, barrel export), `alice` makes that edit herself or sequences them
- In ODA modules, use the existing slash commands: `create-mj-layer`, `create-data-layer`, `add-step`, `fix-di`
- If the plan turns out wrong mid-flight → **stop, go back to PLAN.** Never quietly bend the plan

**Output →** `.STATE/artifacts/execute.md` — paths created/changed, contracts actually written, anything that couldn't be done

---

## 7. VERIFY — 🚪 GATE 3

**Who:** `sherlock` + review skills

**Order:**
1. `sherlock` — build the case matrix, then write and **run** the tests (an unrun test is not verified)
2. `code-review` — find bugs
3. `scrutinize` — does it actually do what the plan said?
4. `security-review` — mandatory when touching auth / payment / customer data
5. `debug-mantra` — whenever something breaks: reproduce → trace the fail path → falsify the hypothesis → cross-reference

**🚪 GATE 3 — ask via `AskUserQuestion`:**
> **"Ship it?"**
> Present: what was built + real test results (pass/fail) + what review found + **known gaps**
> Options: 🚀 ship / 🔧 fix these / ⬅️ back to PLAN / ⬅️ back to DISCUSS

**Output →** `.STATE/artifacts/verify.md`
After shipping: use `management-talk` if a summary is needed for Jira or leadership.

---

## 8. Loop-back — VERIFY has more than one exit

| What you found | Go back to |
|---|---|
| Ordinary bug, logic slip | **EXECUTE** (with `debug-mantra`) |
| Wrong approach, architecture doesn't hold | **PLAN** |
| Built correctly but solves the wrong problem | **DISCUSS** |
| Missing information about the code/system | **ASSEMBLE** |

**Anti-churn rule:** count the loops in `STATE.md` — **after 2 loops, stop and talk to a human about why this isn't converging.** Never start a third loop on your own.

---

## 9. State — `.STATE/`

```
<project>/.STATE/
├── STATE.md              current stage · gates passed · loop count · ticket key
├── context.md            output of ASSEMBLE
└── artifacts/
    ├── scope.md          after GATE 1
    ├── plan.md           after GATE 2
    ├── execute.md        reports from arun/dara
    └── verify.md         test results + review findings
```

**Rules:**
- Write an artifact **only after its gate passes** — files in `artifacts/` mean "a human approved this", not "draft"
- Update `STATE.md` on every stage transition
- `.STATE/` belongs in `.gitignore`
- Delete it when the task ships — it is not a permanent record

**`STATE.md` shape:**
```markdown
# STATE
task: allow vouchers to stack with promotions at checkout
ticket: APPR-1234
lane: full
stage: EXECUTE
gates_passed: [GATE1 ✅ 2026-09-11, GATE2 ✅ 2026-09-11]
loop_count: 0
notes: dara owns CartDiscountEntity, arun is waiting on it
```

---

## 10. Quick reference

| Stage | Calls | Gate | Artifact |
|---|---|---|---|
| ASSEMBLE | `jira-task`, `Explore`, read CLAUDE.md/rules | — | `context.md` |
| DISCUSS | `abdul` + `ba-jobs` | 🚪 right problem? | `scope.md` |
| PLAN | `abdul` → `scrutinize` | 🚪 right approach? who owns the contract? | `plan.md` |
| EXECUTE | `alice` → `arun` ∥ `dara` + `karpathy-guidelines` | — | `execute.md` |
| VERIFY | `sherlock`, `code-review`, `scrutinize`, `security-review` | 🚪 ship it? | `verify.md` |

### Where each of these comes from

| | Source | If it's missing |
|---|---|---|
| `alice` `abdul` `arun` `dara` `sherlock` | `warayut_ai/agents/` — **ours** | — |
| `ba-jobs` `scrutinize` `debug-mantra` `karpathy-guidelines` `management-talk` `jira-task` | `warayut_ai/skills/` — **ours** | — |
| `code-review` `security-review` `simplify` | **built into Claude Code**, not files in this repo | If a machine doesn't have them, skip that step and **say plainly why you skipped it**. Never skip silently |
| Jira intake (`mcp__atlassian__*`) | an Atlassian **MCP server configured per project** (`.mcp.json`), not this repo | not configured → work from what the user typed. Say so once; never silently invent ticket content |
| `Explore` | built-in subagent | use `general-purpose` instead |
| `create-mj-layer` `fix-di` etc. | `cart/.claude/commands/` — **ODA projects only** | other projects don't have them; write the code normally |

---

## 11. Rules that are never bent

1. **Never skip a gate on your own** — a gate is where a human decides, not where you notify them
2. **Never ask a vague "does this look ok?"** — every gate fires `AskUserQuestion` with options a person can actually choose between
3. **Never write code before GATE 2 passes** (express lane excepted)
4. **Never report done without running the tests**
5. **Never loop more than twice without talking to a human**
6. **Never over-engineer** — small work takes the express lane; don't drag five stages onto a typo fix
7. **Never start code-changing work without re-reading this file first** — this applies even when the task is routed to an orchestrator agent (e.g. `alice`). Handing off to an orchestrator does not exempt the task from ASSEMBLE/DISCUSS/PLAN/EXECUTE/VERIFY or its gates; the orchestrator must run the loop, not bypass it. Incident: 2026-09-14, a cart-module bug fix was dispatched straight to `alice` with no lane decision, no `.STATE/` files, and all three gates skipped — see `[[feedback_always_follow_spine]]` in that project's memory.
