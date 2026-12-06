# Arlo's Commit Notation

A condensed [Arlo's Commit Notation](https://github.com/RefactoringCombos/ArlosCommitNotation).

A subject is `<risk> <intention> <summary>`, with the summary in the imperative or present tense, such as `^ F Orders can be cancelled before they ship`.

## Risk

- `.` Provably safe: nothing it changes can alter behaviour, such as a documentation edit or a refactoring an automated tool made.
- `^` Validated: tests show the behaviour works, and the gate passed.
- `!` Risky: something could not be verified.
- `@` Probably broken, or no attempt was made to verify it.

The coding agent that ran the gate sets the marker, and writes `!` whenever something could not be verified.

## Intention

A capital letter marks a change a user can see, and a lowercase letter one only developers can see.

- `F` / `f` a feature, new or changed behaviour.
- `B` / `b` a bug fix.
- `R` / `r` a refactoring, with no change to behaviour.
- `D` / `d` documentation.
- `E` / `e` the environment, such as the build, dependencies or tooling.
- `t` tests only.

## Corrections

Every correction is a commit of its own, with its own subject. History is never rewritten to hide one.
