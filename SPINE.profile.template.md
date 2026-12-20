# SPINE profile — <project name>

spine: 1

<!--
How to use this file
- Copy it to <project>/.claude/SPINE.profile.md, or let the `onboard-me` skill write it for you.
- Keep all nine headings, in this order. Write `none` in a slot that does not apply.
- A profile adds and tightens. It never loosens core (SPINE.md §3). A line that loosens core is ignored and reported.
- Delete these comments when the file is filled in.
-->

## 1. Project facts

<!-- Commands are run exactly as written. Leave a row as `none` rather than guessing. -->

| Fact | Value |
|---|---|
| Stack | <language, framework, package manager> |
| Test — whole suite | `<command>` |
| Test — one part | `<command with a placeholder for the path or name>` |
| Lint / format | `<command>` |
| Build | `<command>` |
| Run locally | `<command>` |
| Eval — command | `<command>` or `none` |
| Eval — case set | `<path>` or `none` |
| Eval — pass threshold | `<for example 18 of 20>` or `none` |

## 2. Roles

<!-- Map each role to an agent. One builder that owns `**` is the default.
     Several builders: give each a set of paths. The sets must not overlap. -->

| Role | Agent | Owns |
|---|---|---|
| orchestrator | orchestrator | shared files no builder owns |
| analyst | analyst | — |
| builder | builder | `**` |
| tester | tester | test files |
| reviewer | reviewer | — |

## 3. Sources

<!-- Where work comes from and where knowledge lives. `none` means the step is skipped and said once. -->

| Source | Where | How to read or write it |
|---|---|---|
| Intake (issue tracker) | <system and project, or `none`> | <command or tool> |
| Knowledge in | <docs folder, wiki, or `none`> | <command or tool> |
| Knowledge out | <where lessons and decisions are sent, or `none`> | <command or tool> |
| Project rules | <paths of rule and architecture files> | read |

## 4. Code host and end actions

| Item | Value |
|---|---|
| Code host | <host and repository, or `none`> |
| Main branch | `<name>` |
| Branches never touched | `<names or patterns>` |
| End actions allowed | <any of: leave uncommitted, commit locally, push a branch, open a draft PR> |
| Express end action | <leave uncommitted, or commit locally; nothing further> |
| Commit message format | <convention, or `none`> |
| Work branch name | `<pattern, for example feature/<task>>` |
| Push a branch | `<command, or none>` |
| Open a draft PR | `<command, or none>` |
| Add-on lane host commands | <only when they differ from the defaults in the lane files> |

## 5. Risk areas

<!-- Added to core's list (access control, money, migrations, personal or customer data, sending data to an outside system). Nothing here removes one of core's. -->

- <path or keyword that forces the risky lane, or `none`>

## 6. Stage extras

<!-- Extra work per stage. Kind is one of: step, gate question, stop condition, scaffolding command. Add only.
     Stage is a core stage, or `<lane>: <step>` for an add-on lane (for example `pr-review: PUSH`). -->

| Stage | Extra | Kind |
|---|---|---|
| <ASSEMBLE / DISCUSS / PLAN / EXECUTE / VERIFY / RETRO> | <what to do or ask> | <kind> |

## 7. Add-on lanes

<!-- A lane without a gate is a person's decision. Record who switched it on and when.
     A lane file can authorize only a push of a branch the lane created and a pull request (SPINE §1). -->

| Lane | File | Switched on by | Date |
|---|---|---|---|
| <lane name, or `none`> | `lanes/<file>.md` | <name> | <YYYY-MM-DD> |

## 8. Tightened limits

<!-- Stricter only. Core's values: 2 loops, express = one file, state goes stale after 7 days, ASSEMBLE thinking at high effort,
     a command written when the same kind of task has come up three times (SPINE §8). -->

| Limit | Core | Here |
|---|---|---|
| Loops before stopping | 2 | <1 or 2> |
| Express lane | one file | <for example: one file under 50 changed lines> |
| State goes stale after | 7 days | <7 days or fewer> |
| Effort, per stage | ASSEMBLE thinking: high | <the same or higher; other stages may be raised> |
| RETRO | off | <on or off> |
| Commands written from repeated requests | on | <on, or off: then SPINE only proposes them in the report> |
| Code reader | mid-tier model, medium effort | <a cost default: may be changed either way> |

## 9. Lessons

<!-- Lessons from RETRO that a person approved. Every gate reads them. Append only. One line each, with the date. -->

- none
