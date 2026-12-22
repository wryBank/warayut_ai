---
name: automate-manual-cases
description: Turns manual test cases (steps a person follows and what they should see) into automated tests in the project's own test suite. Reads the cases and the project first, asks only what they leave open in one round, writes one traceable test per case at the lowest level that proves it, runs them (in a browser or on a simulator when a case is about the screen, on the target the user chooses), proves each can fail, and reports case by case — including the cases that must stay manual and the bugs the cases exposed. Trigger on /mainquest:automate-manual-cases, from MAINQUEST's /mainquest:automate command, and whenever the user asks to automate manual test cases, a test script, a QA checklist or a regression sheet.
---

# Automate manual cases

A manual case says what a person does and what they should see. The job is to make the project's test suite check the same thing, so that nobody has to do it by hand again — and to say plainly which cases could not be automated and why.

Take the steps in order. **No test is written before step 4 is done.**

## Step 1 — Read the cases

The cases arrive as pasted text or as a file (plain text, Markdown, CSV; a spreadsheet you cannot read → ask for a CSV export or a paste). Put each one in this shape:

| Field | Rule |
|---|---|
| id | The case's own id. None → number them `M1`, `M2`… in the order given, and say that you did |
| title | As written |
| preconditions | State and data that must exist before the first step |
| steps | What the person does, in order |
| expected | What the person should see. **Copy it; never improve it.** Missing, or too vague to assert ("works correctly", "looks fine") → the case needs an answer |

## Step 2 — Read the project

Before asking anything, learn what the project already tells you.

1. The test commands: the MAINQUEST charter's Project facts, else the project itself (package scripts, a Makefile, the CI configuration).
2. The existing test suite: framework, layout, naming, fixtures, and **which levels exist** — logic tests, integration or API tests, an end-to-end setup that drives a browser or a device.
3. **Where an end-to-end test can run** — its *targets*: a web browser, a simulator or an emulator, a device. For each target the project supports, find the command that runs the tests on it and how the app gets there (a server to start, an app to build and install). Then check what this machine has right now, with the tooling's own listing: installed browsers, simulators and emulators, and their versions. A target the project supports but this machine cannot run (a driver or a runtime is missing) is written down as that. Nothing is installed to make it run.
4. The code each case exercises. Open it and read it. Never infer behaviour from a name. For a wide sweep use the code-reading agent if there is one.
5. Tests that already assert what a case asks. Such a case is **already covered**: name the test, do not write a second one.
6. Run the whole suite once and record the counts. That is the baseline. End-to-end tests are part of it: run them now when there is one available target, and on the chosen targets before the first new test when the target is still to be asked. No target available → say so.

## Step 3 — Sort every case

Give each case one verdict. Choose the **lowest level that proves the expected result**; a case about a rule and about a screen may split into a logic test plus one thin end-to-end check.

| Verdict | When |
|---|---|
| automate — logic | The expected result is decided by code you can drive directly, with the layer below replaced |
| automate — integration | The case is about parts working together: a request and its response, a command and its output, data that reaches the store |
| automate — end-to-end | The case is about what the user does and sees on the real screen, and the project has an end-to-end setup that runs on a target this machine has |
| needs an answer | The expected result is missing or vague, the test data is unknown, two cases contradict each other, or the case contradicts the documentation |
| needs setup | The level the case needs does not exist in this project, or none of its targets can run on this machine |
| needs a product change | The case cannot be driven or observed without changing product code (a missing hook, no stable identifier on a screen element) |
| stays manual | Judgement by eye (it looks right, it feels fast), a physical device or hardware, a third-party system with no test environment, a one-time code or a human check, anything that needs production data |
| already covered | An existing test asserts the same thing |

## Step 4 — Ask what is necessary, once

Write the questions that steps 1–3 left open, and **only those**. Nothing the cases, the code or the charter already answer is asked. Every question has options a person can choose between, the recommended one first.

| Ask when | The question |
|---|---|
| A case needs an answer | Quote the case and offer the possible readings of its expected result |
| There are more cases than one run should take | All of them, or which ones first |
| A case needs data or an account | Where the test data comes from. Never real customer data, never a production credential; a fixture you create is the default |
| A case needs the running system, and the project does not say how | How to start it locally, or which test environment — one the user names |
| End-to-end cases can run on more than one available target | **Which target**: each one alone, or all of them. This is always the user's choice, because it decides what is started on their machine and how long the run takes: what the cases, the README or the CI say about targets makes an option the recommended one, it does not answer the question. Recommended: the target those name, else the one that starts fastest; all of them when the cases are about behaviour that differs by target. Not asked only when the user's own request names the target, or when one target is available; the report then says which |
| A case needs setup | Add the setup (state the cost), prove part of the case at a lower level, or leave the case manual |
| A case needs a product change | May the product code get that change (it then goes through the project's normal process for a code change), or does the case stay manual |
| The project has no convention for it | Where the test files go and how they are named |
| Other questions are being asked anyway | What to do with a new test that fails on the current code: keep it marked as a known failure with the case id (recommended), keep it failing, or leave it out. Not asked → use the recommended one and say so in the report |

- **In a project that runs MAINQUEST**, these questions are part of the ready check (§5), asked in the same round as the ready check's own. In the solo lane they are the one round before RAID. There is no second round.
- **Without MAINQUEST**, ask them in one message and wait.
- **Nothing open** → say "no questions" with the one line that makes it true (the cases are complete, the suite has the level they need), and go on. Do not invent a question.
- A case whose question is not answered stays `needs an answer` and is not automated. The others go on.

## Step 5 — Write the tests

- **Match the existing suite exactly**: framework, file layout, naming, fixtures, assertion style. A second pattern in one repository is a defect.
- **One case, one test** (or one row of a parametrized test). The case id is in the test's name or its description, in the project's own style, so that a failing test names its case.
- The test follows the case: preconditions → setup, steps → actions, expected → assertions.
- **The expectation comes from the case, never from what the code returns today.** Running the code and pasting its output into the assertion checks nothing.
- Test data lives in fixtures. No secrets, no customer data. Fix the clock and the random seed where the case depends on them. No arbitrary sleeps: use the framework's own waiting.
- End-to-end tests find elements by the stable identifiers the product already has (a test id, a key, an accessibility label), never by position on the screen or by text that gets translated. They wait for a condition, never for a fixed time, set up their own state, and clean up after themselves. Where the suite keeps one test file that runs on several targets, write the case once, in that shared place.
- **Do not change product code.** Not to make a test pass, and not to make a case reachable. That case is `needs a product change`, unless step 4 answered that the change may be made.

## Step 6 — Run them, and prove they can fail

1. Run every new test, then the whole suite. Compare the counts with the baseline. A test that cannot run on this machine is reported as **not run**, never as passed.
2. **Prove each new test can fail.** Change its expectation to a wrong value once, see it fail, restore it, and run it again to see it pass (clear the language's compiled cache if the run still shows the old result). A test that passes whatever the code does proves nothing. One check per parametrized group is enough, and for a test that runs on several targets one target is enough. Every new test gets this check, not a sample of them: one that was not seen failing is listed in the report as **not proven**.
3. **A new test fails on the current code** → look at the test first (wrong setup, wrong data). If the test is right, the product and the case disagree. That is a **finding**: a bug, or a case that is out of date. Do not fix the product and do not bend the expectation. Treat the test as step 4 answered (default: keep it, marked as a known failure in the framework's own way, with the case id and the reason in the marker). Where the framework can only skip a test, skip it with the case id and the reason, and say in the report that a skipped test will not notice when the product is fixed.

### End-to-end tests run on a real target

Take each chosen target in this order.

1. **Start it.** Use what is already running if it is the right one. Otherwise start the server, or boot the simulator or the emulator: the one the project names, else the newest one available. Write down what you started.
2. **Wait until it is ready** by asking it (the server answers, the device reports that it has booted), never by sleeping.
3. **Run** the tests on the target with its own command, and record the target, its version and the counts. Several targets → one run and one set of counts each. The first build for a simulator can take minutes; that is not a hang.
4. **On a failure, keep the evidence** the tooling gives (a screenshot, the log) where the project keeps such files, else outside what git tracks, and name the path in the report.
5. **Stop what you started, and only that.** A server, a simulator or a browser that was already running stays as it was.

A target that will not start, or a tool that is missing → the tests are **not run** on that target, with the reason; the other targets still run. Nothing is installed without asking. A test that passes on one run and fails on the next with nothing changed is **flaky**: report it as that, never as passed.

## Step 7 — Report, case by case

One row per case, none left out:

| Case | Title | Verdict | Test | Level | Result |
|---|---|---|---|---|---|
| M1 | … | automated | `path::test_name` | logic | pass |
| M2 | … | automated | `path::test_name` | integration | fails — finding 1 |
| M3 | … | automated | `path::test_name` | end-to-end · web, simulator | pass on both |
| M4 | … | stays manual | — | — | judgement by eye |

Then:

- **Counts**: cases given → automated (passing / findings), already covered, stays manual, needs an answer, needs setup, needs a product change, not run.
- **The suite** before and after, as counts, and the command that runs the new tests.
- **Targets**, when a test ran end-to-end: each target with its name and version (the browser, the simulator's device and system), its own counts, what was started and stopped for it, and where the evidence of a failure is. A target that was chosen but did not run is named with the reason.
- **Findings**: for each, the case id, expected against actual, `file:line`, and how to reproduce it.
- **Still to be done by hand**: every case that was not automated, with its reason, so the manual run can shrink to exactly that list.

## Inside MAINQUEST

The sentinel role does this work. Steps 1–3 run in SCOUT, step 4 is asked at the ready check, step 5 is RAID, steps 6–7 are INSPECT, and the report table goes in `proof.md`. Test files alone change no product file; a case that needs a product change, a new test setup, or test data in a risk area makes the quest party or risky, as §1 says.
