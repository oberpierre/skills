# Reading the argument

The argument is what the user typed after `/build`. An argument that can only mean one of these forms is that form, however it is written.

- `S<n>` builds that slice of the plan, and every word after it is a comment on that slice, so `S2 close the loop` is a comment on S2.
- A plan alone builds every remaining slice, as `FEATURE.md` says.
- No argument lists the slices, as `LIST.md` says.

A plan is a path or the name of a folder under `docs/work/`, and a slice id is never a plan. When no plan is named, the plan is the only one under `docs/work/`. With several or none, ask which, naming each plan you found, and build nothing. Plain `/build` asks nothing: with several plans it lists every plan, as `LIST.md` says.

Ask only when two readings would do different things or a word can be read only by guessing, such as a plan name that matches no folder under `docs/work/`. Then build and commit nothing, and name the word and the plans you found, since a guessed plan gets a branch and commits.

"The plan" in every other file is the plan read here, and every other plan stays untouched.
