# MAINQUEST charter — tasklist

mainquest: 1

> Example charter: a single-package command-line tool with one maintainer, no issue tracker and no separate agents. Everything here is invented for illustration.

## 1. Project facts

| Fact | Value |
|---|---|
| Stack | Python 3.12 · one package in `src/tasklist/` · `pyproject.toml` |
| Test — whole suite | `pytest` |
| Test — one part | `pytest <path>::<test name>` |
| Lint / format | `ruff check .` · `ruff format --check .` |
| Build | `python -m build` |
| Run locally | `python -m tasklist <command>` |
| Eval — command | none |
| Eval — case set | none |
| Eval — pass threshold | none |

## 2. Roles

One agent wears every hat in order. There is one crafter.

| Role | Agent | Owns |
|---|---|---|
| raid leader | mainquest:raid-leader | — |
| strategist | mainquest:strategist | — |
| crafter | mainquest:crafter | `**` |
| sentinel | mainquest:sentinel | `tests/**` |
| inspector | mainquest:inspector | — |

## 3. Sources

| Source | Where | How to read or write it |
|---|---|---|
| Intake (issue tracker) | none | work from what the user typed |
| Knowledge in | `README.md`, `docs/usage.md` | read |
| Knowledge out | none | lessons are appended under Lessons below |
| Project rules | `CONTRIBUTING.md` | read |

## 4. Code host and end actions

| Item | Value |
|---|---|
| Code host | GitHub, `example-user/tasklist` |
| Main branch | `main` |
| Branches never touched | `main` |
| End actions allowed | leave uncommitted, commit locally |
| Solo end action | leave uncommitted |
| Commit message format | none |
| Work branch name | `work/<short-name>` |
| Push a branch | none |
| Open a draft PR | none |
| Side quest host commands | none |

## 5. Risk areas

- none beyond core's list. The tool reads and writes only the user's own task file.

## 6. Stage extras

| Stage | Extra | Kind |
|---|---|---|
| BRIEF | Does the change alter any existing command's output? Scripts depend on it | ready-check question |
| INSPECT | Run `ruff check .` and report the result | step |
| INSPECT | Run `python -m tasklist --help` and confirm it still lists every command | step |

## 7. Side quests

| Lane | Skill | Switched on by | Date |
|---|---|---|---|
| none | — | — | — |

## 8. Tightened limits

| Limit | Core | Here |
|---|---|---|
| Wipes before stopping | 2 | 2 |
| Solo lane | one file | one file |
| State goes stale after | 7 days | 7 days |
| Effort, per stage | SCOUT thinking: high | unchanged |
| DEBRIEF | off | on |
| Commands written from repeated requests | on | on |
| Scout | mid-tier model, medium effort | unchanged |

## 9. Lessons

- none
