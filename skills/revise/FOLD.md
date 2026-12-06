# Folding corrections

`<base>` is the parent of the oldest target a correction may fold into, and `<built>` is the commit you were on before the agent made the corrections. Folding saves effort and is never required.

1. When the style makes corrections fixups, run `GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash --update-refs --exec '<gate>' <base>`, which runs the gate on every rewritten commit and not only on the tip.
2. When the rebase stops on a conflict or a commit is red, run `git rebase --abort`, which leaves the corrections on top. Never resolve a conflict or fix a commit mid-rebase, and never reset.
3. Only when fixup commits remain on top, resume the agent with SendMessage as `On top:` and `Range: <built>..HEAD`, with the instruction to read `On top:` in `CODER.md`. Under a style that makes each correction a commit of its own, nothing is rewritten, since the gate has already run on each.
4. Only when corrections remain on top, and `<built>` is a commit whose diff is a plan file alone setting a row to `done`, move that commit after them with one reorder: `GIT_SEQUENCE_EDITOR=<script> git rebase -i --update-refs --exec '<gate>' <built>^`, the script moving the first `pick` of the todo, with the `exec` after it, to the end, so a later `/build S<n> <comment>` still finds the corrections before the slice's last commit. A correction touches no plan, so the reorder cannot conflict. When it does or a commit is red, run `git rebase --abort` and stop, naming the commit and the kind of failure. With an ignored plan there is no such commit, so skip the reorder.
