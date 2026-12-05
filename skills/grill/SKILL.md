---
name: grill
description: Interview me about a feature idea, in rounds of questions with your recommended answers, until every decision is made. Nothing gets built during it.
argument-hint: "[the idea or feature to grill]"
disable-model-invocation: true
metadata:
  credits:
    based-on: grill-with-docs
    author: Matt Pocock
    url: "https://github.com/mattpocock/skills"
---

# Grill: $ARGUMENTS

Call the Skill tool with `grilling`, with the idea as its argument, and ask every round as it says, until every decision the idea raises is made.

Where a rule in the agent instructions file conflicts with a step that writes, commits, pushes or files an issue, follow the rule, and ask the user only when following it leaves the step undone.

Write no code during the session, and change no file except the records under Recording and the plan under Ending. Building is a separate step afterwards.

## Recording

Record as soon as an answer settles something, before asking the next round.

**A term.** When an answer fixes what a word means in this project, add one entry to `GLOSSARY.md` at the repository root, creating the file if it is absent. Define the term in one or two sentences and list the words to avoid:

```
**Channel**:
One way of reaching a customer, such as email or SMS.
_Avoid_: medium, transport
```

**An ADR.** When a decision is hard to reverse, would surprise a later reader and was a real trade-off between alternatives, write `docs/adr/NNNN-<slug>.md`, numbered one past the highest there. Its title states the decision, and one paragraph gives the context and the user's reason. Every other decision goes into the plan.

## Ending

When no open question is left, write the plan before listing the decisions.

1. **Write the plan.** Name the feature with a short kebab-case slug and tell the user it. Write the decisions to `docs/work/<slug>/plan.md` under `## Decision log`, one entry each: the decision in one sentence and the user's reason. Name a rejected alternative, with why, only when a later reader would propose it unprompted. When the file exists, add to its decision log and change nothing else. Do not commit it.
2. **Challenge it.** Call the Skill tool with `challenge`, with the plan's path as its only argument.
3. **Ask the findings.** Call the Skill tool with `grilling`, with the findings as its argument, since they are a new subject. Ask every Critical and Important finding as one round and list the Minor findings under it. With no findings, say so.

Challenge the plan once per session, and record the findings round's answers in the plan. Then list the decisions and wait for the user to confirm before acting on any.
