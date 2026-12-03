# Folding corrections

Read this wherever corrections are landed. `<base>` is the commit before the first commit the corrections may fold into, and `<built>` is the commit you were on before the agent made them. A correction is folded into its target only when the commit style makes corrections fixups and one rebase moves them all there cleanly. Folding saves effort and is never required.

1. When the style makes corrections fixups, run `GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash --exec '<gate>' <base>`, which runs the gate on every rewritten commit and not only on the tip.
2. When the rebase stops on a conflict or a commit is red, run `git rebase --abort`, which leaves the corrections on top. Never resolve a conflict or fix a commit mid-rebase, and never reset.
3. Only when fixup commits remain on top, resume the agent that made them with SendMessage as `On top:` and `Range: <built>..HEAD`, with the instruction to read `On top:` in `SLICE.md`. Under a style that makes each correction a commit of its own, nothing is rewritten, since the gate has already run on each.

The slice's row keeps the `done` set by the commit that set it, and a correction on top never sets it again.

After the whole-branch challenge the agents ran one after another, so each one's corrections are contiguous. Send `On top:` to each agent in turn, with `<built>` the commit before that agent's first correction, so each rewords only its own commits.
