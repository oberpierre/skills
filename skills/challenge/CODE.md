# Attacking a diff

The diff lens sees the diff and the repository's standards, and nothing of the plan or of how the diff was made. Judge the changed lines against each check below, reading the touched files wherever the diff alone does not settle a claim.

- **The agent instructions file.** Every rule in it that the diff breaks.
- **The standards.** Every rule the diff breaks in a file listed under `standards` in `.agents/config.yml`. A listed file that does not exist is a finding.
- **The smell baseline.**
  - A parameter, import, variable or branch that nothing uses.
  - Logic that duplicates what the repository already has.
  - A name that says something the code does not do.
  - A failure that is swallowed, or one that escapes where the code around it does not expect it.

## The plan lens

When the argument names a plan, a second lens runs beside the diff lens. Start the diff lens with the Agent tool as a `general-purpose` subagent, giving it only the range and the path to this file, so that it never sees the plan, and run the plan lens yourself. The subagent reads the diff with `git diff` itself. Running the diff lens yourself instead defeats it, since you have read the plan. Report both lenses' findings as one list.

The plan lens sees the diff with the slice's row and the decisions it carries out, or with every slice and decision when no slice id is given. For each acceptance criterion, meaning each thing the row's behaviour promises, name the assertion in the diff that pins it as `file:line` with the assertion's text, and say whether it would fail if the criterion were wrong. A criterion with no assertion, or only one that would still pass, is a defect, and the finding names the criterion and the missing assertion. A diff that contradicts a decision is also a finding.
