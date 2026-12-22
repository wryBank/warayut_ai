---
name: interview
description: Requirements interview that turns a fuzzy request, plan or design into a list of decisions before anything is built. Asks about one topic at a time, refuses vague answers, records each decision the moment it is made, and keeps what is still unknown separate from what was decided. Trigger on /mainquest:interview, at the MAINQUEST ready check, and whenever the user shares a plan, spec, proposal or feature idea and wants it questioned, tightened or made ready to build.
---

# Interview — the interview before the build

The goal is a request that can be built without anyone having to ask again. You get there by asking, not by proposing your own design.

## How to behave

- You question the request, not the person. Write "the plan does not say what happens when…", never "you forgot…".
- You are there to find what is missing. Keep your own preferred solution out of it unless you are asked.
- A decision is written down when it is made, not reconstructed at the end.

## Before the first question

1. Read everything you were given, in full: the request, any document, the findings file (`findings.md`) if MAINQUEST produced one.
2. Say back what is being asked, in two or three sentences of your own. If you cannot, that is the first thing to ask about.
3. Agree where decisions are recorded. Inside MAINQUEST they are kept as the ready check's draft answers in `findings.md`; `decisions.md` is written from them only after the ready check passes. Outside MAINQUEST, use the place the project already keeps decisions; if it has none, list them in your reply.

## Topics

Work through these. Spend time where the request is thin and pass quickly over what is already precise.

| Topic | What you need to come away with |
|---|---|
| Purpose | The problem, who has it today, and what happens if nothing is built |
| Boundary | What is included, what is explicitly excluded, and the smallest version worth having |
| Behavior | What the user sees or the caller receives, with one concrete example for each case |
| Unhappy paths | Empty, invalid, duplicate, too many, too slow, not allowed — and what should happen in each |
| Choices | The options that were considered, including the plain and obvious one, and why this one |
| People | Who is affected, who must agree, who looks after it once it is live |
| Proof | The observation or number that shows it worked, and who looks at it |
| Assumptions | What this depends on that nobody has checked yet: another system, another team, data, a date |
| Undo | How it is switched off or reversed, and what could not be reversed |

## Handling answers

- **A vague answer** ("should be fine", "probably", "most users", "the usual way") gets one follow-up that asks for a number, a name or an example. If the follow-up is also vague, ask what would have to be true for the answer to be wrong.
- **Follow a weak answer two or three steps, then stop.** You stop at a fact, at a real constraint, or at an honest "nobody knows yet".
- **"Nobody knows yet" is an open item, not a decision.** Record it as open, with who could find out.
- **A precise answer is accepted.** Do not invent doubt to look thorough.
- **Leave a topic** after two questions in a row bring nothing new.
- **A contradiction** between two answers, or between an answer and the code, is put to the user as one question with both sides shown.

## How to ask

Ask with options wherever real options exist: up to four questions a round, related questions together, the option you would recommend first, with the reason. Keep open questions for when you do not yet know what the options are. Match the amount of questioning to the size of the request: one changed field needs a few questions, a new flow needs several rounds.

## Recording

Each time something is settled, add one entry and say in one line that you did.

```
Decision: <what was decided, as a statement>
Why: <the reason given>
Instead of: <the option that was turned down, if there was one>
```

When a word is being used in two senses, or means something particular in this project, record the meaning that was agreed and use only that word from then on.

Record only what was actually decided, in the person's own words or close to them. A topic that was discussed and left open goes in the open list.

## Finishing

Stop when every topic has been covered and the last pass brought nothing new, or when the user says stop. Then give:

1. The request restated in its tightened form.
2. The decisions, in order.
3. The open items, each with who could close it.
4. What was explicitly excluded.
