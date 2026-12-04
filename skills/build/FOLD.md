# Folding corrections

Read this wherever corrections are landed. `<base>` is the commit before the first commit the corrections may fold into, and `<built>` is the commit you were on before the agent made them. A correction is folded into its target only when the commit style makes corrections fixups and one rebase moves them all there cleanly. Folding saves effort and is never required.

1. When the style makes corrections fixups, run `GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash --update-refs --exec '<gate>' <base>`, which runs the gate on every rewritten commit and not only on the tip, and moves each slice branch an ignored plan keeps along with the commits it marks.
2. When the rebase stops on a conflict or a commit is red, run `git rebase --abort`, which leaves the corrections on top. Never resolve a conflict or fix a commit mid-rebase, and never reset.
3. Only when fixup commits remain on top, resume the agent that made them with SendMessage as `On top:` and `Range: <built>..HEAD`, with the instruction to read `On top:` in `SLICE.md`. Under a style that makes each correction a commit of its own, nothing is rewritten, since the gate has already run on each.

4. Only when corrections remain on top, and `<built>` is the commit that only sets the `done` of the slice they correct, move that commit after them with one reorder: `GIT_SEQUENCE_EDITOR=<script> git rebase -i --update-refs --exec '<gate>' <built>^`, the script moving the first `pick` of the todo, with the `exec` after it, to the end. A correction touches no plan, so the reorder cannot conflict. When it does or a commit is red, run `git rebase --abort` and stop, naming the commit and the kind of failure. When `<built>` is not that slice's `done` commit, because a later slice was built after it or the corrections belong to an earlier slice, the corrections stay on top after what they correct.

A correction never sets a row to `done`. The slice's last commit is still the one that only sets it, so the check that it is stays strict.

With an ignored plan there is no such commit, so skip the reorder. When `<built>` is the tip of the slice branch of the slice the corrections belong to, nothing was built after the slice, and you move that branch to the corrections with `git branch -f slices/<feature>/S<n> HEAD`, so the slice's last commit is still the one its branch marks. Otherwise leave the branch where it is, as the reorder is skipped for a slice with later work.

After the whole-branch challenge the agents ran one after another, so each one's corrections are contiguous. Send `On top:` to each agent in turn, with `<built>` the commit before that agent's first correction, so each rewords only its own commits.
