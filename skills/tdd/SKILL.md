---
name: tdd
description: Builds or changes one behaviour test-first, red and then green, at a seam the user agreed to, and leaves the green change uncommitted. Use before the code exists. Not for a defect whose cause is unknown, which `diagnosing-bugs` finds first.
argument-hint: "<behaviour>"
---

# Test-driven development

Build this one behaviour with a test that fails first: $ARGUMENTS. Commit nothing, since the caller decides how the green change lands. When the agent instructions file has a rule that conflicts with a step that writes, commits or pushes, follow the rule.

## Before the first test

1. Take the gate from the arguments, otherwise from `gate` in `.agents/config.yml`. When the file is not valid YAML, stop, name the parser's message and its line, and tell the user to run `/setup`. When the file or the key is missing, ask the user for a command that checks the whole repository and stop until they answer.
2. Take the seam from the arguments. A seam is the interface a test observes the behaviour through, such as a public function, an HTTP route or a CLI command. When the arguments name none, ask the user one question that proposes a seam, with the reason and the nearest alternative, and write no test before the answer.
3. When the named seam does not exist yet, create it as part of the behaviour. When it cannot be built as named, stop as for a wrong premise below.

## A choice the caller did not make

When the behaviour needs a choice with more than one defensible answer, such as where data lives or which of two designs to follow, and the arguments do not make it, stop before writing code. Reply with the question, the options and the one you recommend, and ask the user directly when you were called directly. When the arguments carry the answer and a red test for the behaviour is already in the tree, reuse that test.

## The loop

1. Write a test through the seam that asserts the observable result and fails because the behaviour is missing.
2. Run the gate and read the failure. It must name the missing behaviour or, for a seam the behaviour creates, that missing seam, rather than a typo or an unrelated import. Fix the test until it does, and stop at the third run that fails for another reason, typically as a broken environment.
3. Write the least code that makes the test pass.
4. Run the gate on its own and read its exit status, since a pipe or a following command hides it.
5. When the gate fails after a code change, fix the cause and run it again. Never weaken, skip or delete a test, and never change the gate.

Stop at the third failure after a code change, or at once when the arguments and the code contradict each other. Leave the changes in the working tree and reply with the failing command, the output that matters, what you tried, and the kind of failure you believe it is:

- **A defect in your own code.**
- **A wrong premise**, where the request or the arguments contradict what the code or the data does. Quote both sides and put the question the user must answer.
- **A broken environment**, such as a missing dependency, a service that is down or an expired credential. Say what is missing.

## When it is green

Leave every file you wrote or edited unstaged. Reply with the test and the assertion that pins the behaviour, the gate's result and the files changed.
