# How skills are evaluated

A skill's behaviour is pinned by eval cases in `evals/<skill>-*`, but no case runs live unless the user asks for it, and no release waits on a live run. A slice writes its cases and checks each grader offline, against saved traces where they exist and otherwise against simulated output that should pass it and output that should fail it. When the user does ask, a few named cases run with `evals/run.sh <case>`, typically those pinning a weak spot of a skill whose text changed.

A case is cheap to write and costly to run, so cases are shaped for few runs. A new property is graded on an existing case whose setup already reaches it, and two cases stay separate only when their setups cannot share one run. Graders stay independent of each other, so one early miss does not zero the rest. A skill adapted from another source with little logic of its own, such as `pr`, `prototype`, `wait-what` and `diagnosing-bugs`, ships no cases.

## Why

Evals spend the same usage limit as feature work. Before this rule, one slice's red and green runs took nearly a whole five-hour window, and one run of a single skill's cases would have taken about eight. Both features built under the earlier per-slice rule had to override it to finish at all.

A live run of the whole suite cost about $22 for 130 of its 146 cases, most of a five-hour window, and about two thirds of its failures lay in the cases rather than the skills: graders matching words in a command's description, a recording that could not be resumed, fixtures holding the defect a model rightly found, and graders left behind by a change of wording elsewhere. The three skill defects it found came from a handful of cases. A suite that mostly tests itself is not worth that limit before every release.

What is lost is the red run before the skill text, which showed that a case fails without the text that should turn it green, and the catch, before users install a version, of an instruction no model follows. An offline check of each grader against output that should fail it stands in for the first. The second is left to use, and to the few cases the user chooses to run.

The adapted skills follow sources that ship no evals, and they reshape text more than they decide anything, which is where a case pins least.

## History

**2026-11-23.** The rule was a red run with a baseline arm and a green run of three runs per slice, then a rerun of every changed skill's cases at the end of each slice. It was replaced because one run of the `build` feature's cases alone would have needed eight five-hour windows.
