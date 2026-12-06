---
name: grilling
description: Puts decisions to the user in numbered rounds, each question with a recommended answer, until every decision a subject raises is made. Use when a skill or task needs the user to decide something with more than one defensible answer, or to put a challenge's findings to the user.
argument-hint: "[what to grill]"
metadata:
  credits:
    based-on: grilling
    author: Matt Pocock
    url: "https://github.com/mattpocock/skills"
---

# Grilling: $ARGUMENTS

Ask the user until every decision this subject raises is made. A decision is an answer to a question with more than one defensible answer. The user makes each one, and you recommend.

## Rounds

Work in rounds. A round asks every question that can be answered now, numbered, each with your recommended answer, then stops for the user's answers.

A question that depends on a question still open waits for a later round. After each round's answers, work out what they settled, made moot and opened. Ask what they opened and what was waiting on them, each with your recommendation, and never what the user already decided. Numbering continues across rounds.

Use this format for every round:

```
❓ **Q1 – <short title>:** <the question, with the options where they matter>
➡️ <your recommended answer, and why in one sentence>

❓ **Q2 – <short title>:** ...
➡️ ...

Answer by number, and "yes" accepts a recommendation. I'll ask the next round, or list the decisions for you to confirm once nothing is open.
```

Word each question so that "yes" accepts your recommendation, and end every round with the closing line. A recommendation that rests on a fact about the repository or a tool names its source, as `(evidence: <path>, <symbol or search string>)` or the command that showed it.

Answers to a round are material for the next round, never a go-ahead to build.

## When nothing is open

Stop asking. When a skill called this one, go on with that skill's next step. Otherwise list the decisions for the user to confirm.

## A challenge's findings

When the subject is a challenge's findings, word the round as follows. The caller says where each finding goes.

- Start the title of every finding put to the user, defect or question, with `Challenge:`.
- Phrase a defect as "Fix as stated?", recommending yes.
- Where a finding is wrong, recommend dismissing it and say why.
- List the Minor findings under a heading `Minor findings`, with duplicates merged and an ID each in order, `M1`, `M2` and so on. When no skill called this one, list them under the round, and otherwise where they go stays with the calling skill.
