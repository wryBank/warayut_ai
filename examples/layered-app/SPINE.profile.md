# SPINE profile — orders-app

spine: 1

> Example profile: a web application with a browser front end in `web/` and an HTTP API in `api/`, two builders, an issue tracker and a code host. Everything here is invented for illustration.

## 1. Project facts

| Fact | Value |
|---|---|
| Stack | TypeScript · React in `web/` · Node and PostgreSQL in `api/` · npm workspaces |
| Test — whole suite | `npm test` |
| Test — one part | `npm test --workspace web -- <path>` · `npm test --workspace api -- <path>` |
| Lint / format | `npm run lint` |
| Build | `npm run build` |
| Run locally | `npm run dev` |
| Eval — command | none |
| Eval — case set | none |
| Eval — pass threshold | none |

## 2. Roles

| Role | Agent | Owns |
|---|---|---|
| orchestrator | orchestrator | `package.json`, `package-lock.json`, `shared/routes.ts` |
| analyst | analyst | — |
| builder (web) | builder | `web/**` |
| builder (api) | builder | `api/**`, `shared/types/**` |
| tester | tester | `web/**/*.test.ts*`, `api/**/*.test.ts`, `e2e/**` |
| reviewer | reviewer | — |

`shared/types/**` holds shared interfaces: builder (api) writes them first and passes the signatures on. Test files belong to the tester; a builder may add the tests that drive its own change.

## 3. Sources

| Source | Where | How to read or write it |
|---|---|---|
| Intake (issue tracker) | GitHub Issues of `example-org/orders-app` | `gh issue view <n> --repo example-org/orders-app --comments` |
| Knowledge in | `docs/` in this repository | read |
| Knowledge out | `docs/decisions/` in this repository | add one file per decision, before the end action, so it ships with the change |
| Project rules | `CLAUDE.md`, `docs/architecture.md`, `api/README.md` | read |

## 4. Code host and end actions

| Item | Value |
|---|---|
| Code host | GitHub, `example-org/orders-app` |
| Main branch | `main` |
| Branches never touched | `main`, `release/*` |
| End actions allowed | leave uncommitted, commit locally, push a branch, open a draft PR |
| Express end action | leave uncommitted |
| Commit message format | Conventional Commits |
| Work branch name | `feature/<issue number>-<short-name>` |
| Push a branch | `git push -u origin <branch>` |
| Open a draft PR | `gh pr create --draft --repo example-org/orders-app --base main --head <branch> --title "<title>" --body-file <file>` |
| Add-on lane host commands | defaults from `lanes/pr-review.md` |

## 5. Risk areas

- `api/auth/**`
- `api/migrations/**`
- `api/billing/**`
- any change to `shared/types/customer.ts` (personal data)

## 6. Stage extras

| Stage | Extra | Kind |
|---|---|---|
| DISCUSS | Does the change need a database migration, and who runs it? | gate question |
| DISCUSS | Does the change add or alter a file that users download? If so, which format and encoding? | gate question |
| EXECUTE | Create a migration with `npm run migration:new --workspace api -- <name>` | scaffolding command |
| EXECUTE | Stop before any change under `infra/` | stop condition |
| VERIFY | Run `npm run e2e:smoke` after the unit tests | step |
| VERIFY | Run `npm run lint` and report the count of new warnings | step |
| pr-review: TEST | Run `npm run e2e:smoke` in the clone as well | step |

## 7. Add-on lanes

| Lane | File | Switched on by | Date |
|---|---|---|---|
| pr-review | `lanes/pr-review.md` | R. Example (repository owner) | 2026-01-15 |

## 8. Tightened limits

| Limit | Core | Here |
|---|---|---|
| Loops before stopping | 2 | 2 |
| Express lane | one file | one file, under 40 changed lines |
| State goes stale after | 7 days | 5 days |
| Effort, per stage | ASSEMBLE thinking: high | ASSEMBLE thinking: high · PLAN: high |
| RETRO | off | on |
| Commands written from repeated requests | on | on |
| Code reader | mid-tier model, medium effort | unchanged |

## 9. Lessons

- 2026-02-02 — Exports must state their date format at the gate; one was shipped in local time and had to be redone.
