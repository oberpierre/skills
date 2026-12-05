# How build debugs a defect

When the gate stays red on a defect in the coding agent's own code and the user accepts the offer to debug it, `build` resumes the same agent with `Debug:`, the failing command and its output. The agent then works through four steps:

1. It calls `diagnosing-bugs` and stops it at a confirmed diagnosis and a reproduction, so the skill makes no fix.
2. It removes what the diagnosis left behind, such as instrumentation and throwaway harnesses, and keeps only the reproduction that becomes the test.
3. It calls `tdd` with the same behaviour, seam and gate, plus the diagnosis, which starts a fresh count of three attempts.
4. It finishes the section of `SLICE.md` it stopped in, under that section's own rules.

A gate that is still red goes back through the usual "gate stays red" report. There is no separate cap on debug rounds, because the user accepts each one.

A question the agent needs answered while it diagnoses comes back as `Debug question:`, and `build` puts it to the user as a `grilling` round. `build` then resumes the agent with `Debug answer:`, and `diagnosing-bugs` continues from where it asked. This pair writes nothing to the plan's decision log and adds no retro note.

## Why

`diagnosing-bugs` is good at finding a cause, and `tdd` is where every change to a behaviour is made, with the attempt counter that stops a guessing agent. Letting `diagnosing-bugs` make the fix as it does on its own would open a second way to change code with no counter and no test-first rule. The limit is written in `SLICE.md` rather than in the skill, so the skill keeps Matt Pocock's text and still fixes the bug when it runs on its own.

A debug question asks about the defect, such as what the user saw or which environment failed. It does not ask about a choice the plan missed. Sent through the `Question:` relay, it would be logged as a decision and a retro note, both of them false, and the relay's `Answer:` would restart `tdd` partway through a diagnosis.

ADR 0005 decides that `build` offers to debug a defect together with the user, and this record decides how that debugging runs.
