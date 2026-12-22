---
name: debug-steps
description: Debugging discipline in four steps taken in order — reproduce, locate, disprove, reconcile — that stops a fix from being proposed before the failure is understood. Keeps a log of every experiment so that an explanation has to fit all of them. Trigger on /mainquest:debug-steps, from MAINQUEST whenever something breaks, and whenever the user reports a bug, a failing test, a crash or an error log, or asks to debug, diagnose or investigate.
---

# Debug steps

**Reproduce. Locate. Disprove. Reconcile.**

Say that line once, at the start of a debugging session, so the user knows the order you will work in. Then take the four steps in order. No fix is proposed before step 3 is done.

## Step 1 — Reproduce

You need a way to make the failure happen on demand before you reason about it.

| What you have | What to do |
|---|---|
| It fails every time | Save the exact steps, input and environment as something runnable: a failing test, a script, a single command |
| It fails sometimes | Do not start explaining yet. Raise the failure rate first: repeat the trigger in a loop, run copies in parallel, add load, shrink the timing window. A failure you can produce half the time can be worked on. One in a hundred cannot |
| It does not fail for you | Stop and say so. Ask for what would let you see it: access to the environment, a saved request or log, a crash dump, permission to add logging. Do not move to step 2 on a description alone |

Aim for a check that gives a clear pass or fail in a few seconds. Remove what varies between runs: fix the clock and the random seed, replace the network, use a clean working directory.

## Step 2 — Locate

Find the exact place where the program stops doing what you expect. Use the cheapest method that works, and move to the next only when it does not.

1. **Watch it run.** If a debugger can attach, stop at the failure and look at the real values. This comes before any theory.
2. **Read the path and list what can vary.** Without a debugger, read the code from the entry point to the failure and write down everything that could change the outcome: configuration, environment variables, feature switches, the shape of the input, which branch is taken, timing, how it was built. Change **one** at a time and see whether the failure moves.
3. **Add probes.** When nothing outside moves it, print the state at the points you suspect. Give every probe the same unusual tag so they can all be found and removed with one search afterwards.

You are done with this step when you can point to a line, or a narrow region, and say: correct before here, wrong after.

## Step 3 — Disprove

Now explain it — and then attack the explanation before you trust it.

- Write down several possible causes, not one, and order them by how well each fits what you saw. The first idea that sounds right is the one most likely to be accepted without being checked.
- For the leading one, walk it from the cause to the symptom. Does it account for everything observed, or only for the last thing you looked at?
- Ask what you would see if it were **wrong**. Run that check first. An explanation that survives an honest attempt to break it is worth acting on. One that fails has cost you a single run instead of an afternoon.

## Step 4 — Reconcile

Keep a log from the first run of the session. One line per experiment:

```
<what was changed> → <what happened> → <what that rules in or out>
```

- Before accepting an explanation, check it against **every** line of the log, not just the recent ones. One earlier result that it cannot account for means it is wrong or incomplete.
- When two explanations both fit, design the one experiment whose outcome separates them, and run that next rather than several runs that would look the same either way.
- Add to the log after every run. It is what stops you from circling.

## After the cause is known

- Make the fix, then run the reproduction from step 1. It must now pass.
- Keep the reproduction as a regression test where the project has a test suite.
- Remove every probe (search for the tag).
- Report: how it was reproduced, where it failed, the cause, what was ruled out and how, and the fix.

## Rules

- The order is fixed. If you catch yourself proposing a fix without a reproduction, go back to step 1.
- "I could not reproduce it" is a result to report, not a reason to guess.
- If the user asks you to skip the opening line, skip the line, not the steps.
- Inside MAINQUEST, a bug found during INSPECT that needs a different design is not patched here: it goes back to STRAT.
