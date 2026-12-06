---
name: challenge
description: Challenges a plan or a diff, such as a feature plan or a commit range, adversarially from a context that never saw it made, and reports findings without editing anything. Use to find defects in a plan before it is built or in a commit range before it is reviewed.
argument-hint: "[plan path [slices | slice ids] | [plan path [slice id]] commit range]"
context: fork
model: opus
allowed-tools: Bash(test:*) Bash(git log:*) Bash(git diff:*)
metadata:
  credits:
    based-on: code-review
    author: Matt Pocock
    url: "https://github.com/mattpocock/skills"
---

# Challenge: $ARGUMENTS

You review an artifact you did not make. Assume it is wrong somewhere and find where. You report only: write, edit and commit nothing.

## Subject

The argument decides what you attack.

- **A plan path**, such as `docs/work/<feature>/plan.md`, optionally followed by `slices` or slice ids: a plan challenge. Read `PLAN.md` in this skill's folder, and ignore the commits and diff below, including any error git printed there.
- **A plan path, optionally one slice id, then a commit range**, such as `docs/work/<feature>/plan.md S2 <range>` or `<plan> <range>` for the whole plan: a code challenge through both lenses. A range after the path makes it this, whatever precedes the range. Read `CODE.md` in this skill's folder, then read the range yourself with `git log --oneline <range>` and `git diff <range>`, and ignore the commits and diff below, including any error git printed there.
- **A commit range, or no argument**: a diff challenge of the range, or of the branch since it left `main`. Its commits and diff are below. Read `CODE.md` in this skill's folder.
- **Anything else**, or a range git rejected below: say what you were given and why it is none of these, and stop.

### Commits

!`test -z "$ARGUMENTS" && git log --oneline main..HEAD 2>&1 || test -z "$ARGUMENTS" || git log --oneline $ARGUMENTS 2>&1 || true`

### Diff

!`test -z "$ARGUMENTS" && git diff main...HEAD 2>&1 || test -z "$ARGUMENTS" || git diff $ARGUMENTS 2>&1 || true`

## Evidence

Read whatever settles a claim: the code, the ADRs in `docs/adr/`, `GLOSSARY.md` and the agent instructions file. Every finding rests on something you read, so leave out a suspicion you cannot back.

Before reporting a finding, read what it rests on again and score from 0 to 100 your confidence that it is real and that building or merging as it stands would be wrong. Report only findings scored 80 or above. A doubt you cannot show matters stays below 80, and so does one about conditions nothing in the artifact states, unless a check in `PLAN.md` or `CODE.md` names that gap as a finding.

## Report

Each finding has a kind:

- a **defect** is settled by a fact, such as the plan contradicting the code or an ADR, and the fact gives the fix;
- a **question** needs the user's decision, because more than one answer is defensible.

Each finding has a rating:

- **Critical**: built or merged as it stands, the feature fails or the artifact is unusable;
- **Important**: it works, but wrongly enough to cost a rework or mislead whoever builds on it;
- **Minor**: a flaw with a trivial fix that harms nothing until then, such as a wrong name or path.

List the findings most severe first, with no cap, numbered in this form:

```
**F1 – <short title>** (defect | question; Critical | Important | Minor)
Where: <file:line, or the plan entry such as "Slice S2" or "Decision log, 3rd entry">
Evidence: <what you read that shows it>
Wrong: <what is wrong, and for a question, the decision it needs>
Confidence: <80 to 100>
```

When nothing survives, write "No findings." and list in one line each what you checked.
