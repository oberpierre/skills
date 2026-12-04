# Reading the argument

The argument is what the user typed after `/build`. Read it for what the user means: the forms below are what it usually looks like, and an argument that can only mean one of them is that form, however it is written. `review M1-M7` names `M1` to `M7`, and a sentence after it answering the last round in the conversation gives that round's answers, recorded as the step that asked it says.

- `review`, followed by a pull request number such as `7`, follows `PR.md`. Followed by Minor finding IDs or nothing, it follows `REVIEW.md`. Either takes no plan.
- `close`, before or after a plan, follows `CLOSE.md`.
- `S<n>` builds that slice of the plan, and every word after it is a review comment, so `S2 close the loop` is a comment on S2.
- A plan alone builds every remaining slice, as `FEATURE.md` says.
- Nothing at all lists the slices, as `LIST.md` says.

A plan is a path or the name of a folder under `docs/work/`. A word is never a plan when it is `close` or a slice id, even where a folder has that name. When no plan is named, the plan is the only one under `docs/work/`, and with several or none, ask which and stop before anything is built or closed, naming each plan you found. Plain `/build` is the one exception: with several plans it lists every plan, as `LIST.md` says, and asks nothing.

Stop and ask only when the argument has two readings that would do different things, or when a word can be read only by guessing, such as a plan name that matches no folder under `docs/work/`. Then build, close and commit nothing, and name the word and the plans you found, since a guessed plan gets a branch and commits.

Everything the other files say about "the plan" is the plan read here, and a plan that was named leaves every other plan untouched.
