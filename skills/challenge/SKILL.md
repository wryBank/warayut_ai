---
name: challenge
description: Independent challenge of a plan, a draft approach, a diff or a finished change. Answers three questions in order — should this exist in this form, does it do what it says, and what did it change that nobody mentioned — by reading the real code paths, not only the proposal or the diff. Every finding names its evidence and a concrete change. Trigger on /mainquest:challenge, from MAINQUEST's BRIEF, STRAT and INSPECT stages, and whenever the user asks for a second opinion, a sanity check or a critical read of a plan, design or change.
---

# Challenge

Read the thing as someone who was not in the room when it was decided. Answer the three questions below, in this order. An answer to an early question can make the later ones unnecessary.

Start by writing the goal in one sentence of your own. If you cannot, say what is missing and stop there: nothing can be checked against a goal that is not stated.

## Question 1 — Should this exist in this form?

Look for a smaller route to the same goal before reading any detail.

- **Nothing.** Is the problem real and current? What breaks if this is not done?
- **Something already there.** Does the codebase or a dependency already do this, or nearly?
- **Less.** Is there a version that gets most of the value with far less change and risk?
- **Elsewhere.** Would it be simpler in configuration instead of code, in one layer instead of three, at build time instead of at run time?

If a smaller route exists, it goes first in the report, with the reason. Do this pass every time, even for a small change, unless the user said the scope is not open to question.

Inside MAINQUEST: at BRIEF, before any ready-check answer exists, a smaller route becomes a ready-check question. After the ready check, one that stays within the ready-check answers is a revision, and one that would change a ready-check answer is reported as a stop condition. It is never adopted on your own.

## Question 2 — Does it do what it says?

List what the plan or the change claims. For each claim, follow the real path and write down what you saw.

- For code: from where it is called, through the branches actually taken, to the value returned, the state changed or the effect produced. Read the code around the changed lines, not only the changed lines.
- For a plan or a design: walk the proposed flow against the system as it is today, and against the project's own rules. Note each place where the plan assumes something that the code does not do.

Write each one as: **claim → path followed → what was observed → holds / does not hold**.

Then try to break it. Which input, state or order of events makes the claim false? Empty, missing, very large, repeated, out of order, two at once, a failure halfway through.

Anything on the path that you did not expect — a branch you did not know about, state held somewhere surprising, code that cannot be reached — goes in the report, whether or not it is a defect.

## Question 3 — What did it change that nobody mentioned?

- What other callers now receive, or must now send
- What happens on error, compared with before
- What is stored or sent, and in what shape
- How long it takes, on a path that runs often
- What is logged, or no longer logged

And the tests: do they run the path you just followed, or do they pass because a replaced dependency hides the part that matters?

## Report

One entry per finding, the most serious first.

- **Finding** — one specific sentence, with `file:line` where there is one
- **Consequence** — what goes wrong, for whom
- **Evidence** — the step of the path, or the input, that shows it
- **Change** — the smallest concrete thing to do about it

Mark each finding **blocker**, **major** or **minor**.

Close with one line: **go / go after fixes / rework / stop**, and the single most important reason.

## Rules

- Keep "it says" and "I checked" apart. A claim you did not follow is listed as not checked.
- Nothing about the code without a path, a file or a line behind it.
- If you found nothing, say what you followed and what you tried to break, so the reader can judge how much ground was covered. "Looks good" is not a report.
- When there is a structural problem, lead with it and leave the style points out.
- No praise, and no softening. State the finding.
