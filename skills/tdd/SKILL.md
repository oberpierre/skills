---
name: tdd
description: Use when building or changing one behaviour with a test, red first and then green, at a seam the user agreed to, before the code exists. Leaves the green change uncommitted.
argument-hint: "<behaviour>"
---

# Test-driven development

Build this one behaviour with a test that fails first: $ARGUMENTS. Commit nothing: whoever called you decides when and how the green change lands.

The agent instructions file wins over this skill's defaults: when one of its rules conflicts with a step that writes, commits or pushes, follow the rule.

## Before the first test

1. Take the gate from the arguments when they name one, and otherwise from `gate` in `.agents/config.yml`. When the file is not valid YAML, stop, name the parser's message and the line that causes it, and tell the user to run `/setup` to repair it. When the file or the key is missing, ask the user for a command that checks the whole repository, and stop until they answer.
2. Take the seam from the arguments when they name one. A seam is the interface a test observes the behaviour through, such as a public function, an HTTP route or a CLI command. When they name none, find what the code already offers, then ask the user one question, proposing a seam with the reason you recommend it and the nearest alternative, and stop. Write no test before the answer.
3. When the named seam does not exist yet, create it as part of the behaviour. When it cannot be built as named, stop as for a wrong premise below.

## A choice the caller did not make

When the behaviour needs a choice with more than one defensible answer, such as where data lives or which of two designs to follow, and the arguments do not make it, stop before writing code. Reply with the question, the options and the one you recommend, and ask the user directly when you were called directly. When the arguments carry an answer to it, and a red test for the behaviour is already in the tree, keep that test and reuse it instead of writing a second one.

## The loop

1. Write a test through the seam that fails because the behaviour is missing. It asserts the observable result, so it cannot pass while the behaviour is absent.
2. Run the gate and read the failure. It must fail for that reason, not because of a typo or an unrelated import. Against a seam the behaviour creates, the right reason is a failure that names that missing seam, such as the import of the new module. Fix the test until it does, and stop at the third run that fails for another reason, typically as a broken environment.
3. Write the least code that makes the test pass.
4. Run the gate on its own and read its exit status. A pipe or a following command hides it.
5. When the gate fails after a code change, fix the cause and run it again. Never weaken, skip or delete a test, and never change the gate, to turn it green.

Stop at the third failure after a code change, or at once when you see that the arguments or the code contradict each other. Leave the changes in the working tree and reply with the failing command, the output that matters, what you tried, and which kind of failure you believe it is:

- **A defect in your own code.**
- **A wrong premise**, where the request or the arguments contradict what the code or the data does. Quote both sides and put the question the user must answer.
- **A broken environment**, such as a missing dependency, a service that is down or an expired credential. Say what is missing.

## When it is green

Leave every file you wrote or edited uncommitted and unstaged. Reply with the test and the assertion that pins the behaviour, the gate's result, and the files changed.
