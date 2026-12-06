# Attacking a plan

A plan is a feature's slices and its decision log. Run the checks below, reading the repository wherever a check asks what already exists. What follows the plan's path in the argument selects the checks:

- **Nothing:** every check, on the whole plan.
- **`slices`:** the slice checks on every slice, since the decisions were challenged when they were made.
- **Slice ids, such as `S2 S3`:** the slice checks on those slices only, read against the slices around them and the decisions they carry out.

## Decisions

- **A second mechanism.** Does it build something beside a mechanism the repository already has for the same job, instead of extending that one?
- **Inferring what it could be told.** Does it guess at something a file, a configuration or the user could state, such as a value derived from naming or a format sniffed from content?
- **Malformed input.** What does it do with missing or malformed configuration, and with malformed data? A plan silent on either is a finding.
- **Contradictions.** Does a decision contradict an ADR, the glossary, the code or another decision in the plan?
- **Expensive to undo.** Which decisions would cost the most to reverse once built, such as a data format, a public interface or a stored schema? Name each whose reason the log does not give.

## Slices

- **A proof that could pass while the defect survives.** Would the slice's acceptance test still pass if the behaviour were wrong in the way the slice exists to prevent, such as a test that checks a text was sent but not from which number? Name the missing assertion.
- **A gap between slices.** Does a promised behaviour fall between two slices, so that each is built and tested while nothing joins them?
- **Contradictions.** Does a slice contradict a decision it carries out, or another slice?

Apply the decision checks to a logged decision as to any other. Do not raise a question the log has already answered, whatever the alternatives. Leave out how a slice will be coded where nothing in the plan depends on the answer, such as which exceptions to catch, what a log line holds or which package to add, because building the slice settles it. Leave out whether a mirrored issue matches its row, since `slice` mirrors the slices to issues after the challenge.
