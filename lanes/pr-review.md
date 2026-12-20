# Add-on lane: PR review — review, fix, fix PR

lane: pr-review
needs: spine-version 1

> An add-on lane for SPINE. It is off until the project's profile lists it under **Add-on lanes** with the name of the person who switched it on and the date.
>
> **This lane has no human gate.** That is a person's decision, recorded in the profile. It is never the agent's decision. Switching the lane on authorizes exactly two outward-facing steps: pushing the fix branch and opening the fix pull request (step 4). The stops are the ones this file names, plus SPINE's stop conditions.

**Trigger:** the user asks to review an existing pull request (a link, or repository + number), in words or with `/spine-review`.
**Roles:** the orchestrator runs the lane · the reviewer reviews · builders fix · the tester tests.

"Review only" → the reviewer alone. Nothing is changed.

```
REVIEW (reviewer, remote) ─► FIX (temp clone) ─► TEST ─► PUSH fix branch + FIX PR ─► RE-REVIEW (reviewer, fix PR)
                                 ▲                                                        │
                                 └──── blocker/major/minor left, round < 2 ───────────────┘
```

The reviewed pull request is **never pushed to**. Fixes go on a new branch and are offered as a second pull request into the reviewed one's branch. Its owner decides whether to merge it.

Extras the profile lists for this lane (a Stage extras row whose stage is `pr-review: <step>`) run at that step.

---

## 1. REVIEW

The reviewer reviews the pull request straight from the code host at its head commit. Read-only, as always.

- No finding of **blocker / major / minor**, and not a refactor → done. Report the verdict and any nits.
- "Review only" → stop here and report. Nothing below runs.
- The reviewer says the pull request **is a refactor** → set up the clone (step 2) and run the equivalence check, as part of REVIEW, even if there is nothing to fix. The tester runs the before/after check from its own instructions with *before* = the merge base of the pull request's base and head, *after* = the head. Each output difference becomes a **blocker** finding ("behavior changed in a refactor") and enters FIX like any other. It is auto-fixable only when restoring the old behavior is unambiguous.

## 2. FIX

Only findings the reviewer marked **blocker / major / minor** and **auto-fixable**. Never fixed, only reported:

- nits and questions
- `rethink` findings (a different approach to the whole pull request) — redesigning someone's pull request is not a fix
- findings that need a decision only the author or another person can make

Where the work happens — never in a checkout that already exists on this machine:

- Make a fresh temporary directory, clone the repository into it, and check out the pull request's head (see *Host commands*).
- `HEAD` must equal the commit the reviewer reviewed. If the branch moved, go back to REVIEW on the new head. Do not fix code you did not review.
- The orchestrator sends each finding to the builder that owns its path (the profile's Roles table), with the clone path, the finding and the reviewer's suggested fix. Never two builders on one file. SPINE's coding discipline applies: fix the finding, nothing else. The project's conventions are read inside the clone.

## 3. TEST

- The tester adds a regression test for each blocker and major finding where the project has a test suite, then runs the project's tests in the clone.
- Red → back to FIX within the same round, at most twice. Still red → stop and report.
- Cannot run them on this machine (a missing SDK, device or secret) → say so in the report and rely on the host's checks. Never claim they passed.
- The pull request touches a risk area → also run a security review on the fix diff.
- Refactor → re-run the equivalence check against the fixed code (same *before*). It must come out identical before anything is pushed. Characterization tests stay in the clone and are never pushed.

## 4. PUSH

The fixes go on a new branch `review-fix/pr-<n>-<sha8>`, made from the reviewed head (`<sha8>` = the first 8 characters of that commit). One commit per round, listing each finding fixed. Round 1 pushes the branch and opens a pull request from it into the reviewed pull request's branch, titled `fix(review): findings from #<n>`, with a body that says what was fixed and the test results. Round 2 pushes more commits to the same branch, so the same fix pull request updates.

- **Never** force-push, and never rebase or merge to make a push succeed. Rejected → stop and report. A fix branch that already exists from an earlier run is never overwritten → stop.
- **Never** push when the pull request is closed or merged, or when its head moved off the commit the fixes are built on. Check again right before every push.
- A pull request from a fork gets review only: a fix pull request cannot target a fork's branch.
- Commit only the files the builders and the tester reported writing. Never stray build or test output.
- The orchestrator makes the commit and the push. Builders and the tester never commit.
- Follow the profile's commit message format and its list of branches that are never touched.

## 5. RE-REVIEW

The reviewer re-reviews the fix pull request's head: each earlier finding resolved or not, plus anything the fix commits introduced.

- No blocker / major / minor left → done.
- Some left, and this was round 1 → round 2 (back to FIX).
- Some left after round 2 → **stop and tell the human** what is left and why it is not converging. Never a third round.

## Finally

Delete the temporary directory. Report: the pull request link, the fix pull request link and its commits, findings fixed and not fixed (with why), test results, the host's check results, remaining nits, and the **impact / QA retest** list from the reviewer's last review (the whole pull request, fixes included, must-retest first).

Loop state lives in `STATE.md` inside the temporary directory, outside the clone, so it is never committed. This lane does not use `.STATE/`.

---

## Rules of this lane

1. The reviewed pull request is never pushed to.
2. Never force-push, rebase or merge to get a push through.
3. Never more than two rounds without a human. A round is this lane's loop (SPINE §9), so two rounds is the limit of SPINE §13 rule 6, and a profile loop limit of 1 means one round. Inside a round, TEST sends the work back to FIX at most twice.
4. A pull request from a fork is reviewed, never fixed.
5. Tests that could not run are reported as not run.
6. All of SPINE's stop conditions and never-bent rules still apply. The lane has no gate, and the only outward-facing steps it may take are the two in step 4.

---

## Host commands

The lane needs these operations from the code host. The profile's **Code host and end actions** heading may replace the commands. The set below is the default, for GitHub with the `gh` CLI. `R` = `<owner>/<repo>`, `N` = the pull request number, `SHA` = its head commit.

| Operation | GitHub (`gh`) |
|---|---|
| Read the pull request | `gh pr view $N --repo $R --json title,body,author,state,baseRefName,headRefName,headRefOid,isCrossRepository,files,commits` |
| Read the diff | `gh pr diff $N --repo $R` |
| Read the discussion | `gh pr view $N --repo $R --comments` |
| Read the checks | `gh pr checks $N --repo $R` |
| Read one file at the head | `gh api -H "Accept: application/vnd.github.raw" "repos/$R/contents/<path>?ref=$SHA"` |
| List every path at the head | `gh api "repos/$R/git/trees/$SHA?recursive=1" --jq '.tree[] \| select(.type=="blob") \| .path'` |
| Compare two commits | `gh api "repos/$R/compare/<old>...<new>"` |
| Clone into the temporary directory | `gh repo clone $R "$WORK/repo"` |
| Check out the pull request | `gh pr checkout $N` (inside the clone) |
| Open the fix pull request | `gh pr create --repo $R --base <reviewed branch> --head review-fix/pr-$N-<sha8> --title "fix(review): findings from #$N" --body-file <file>` |

Make the temporary directory with `WORK=$(mktemp -d)`.

For another host, fill in the same ten operations with its own CLI or API and put them in the profile.
