---
name: is-config-sane
description: Use to check that `.agents/config.yml` is valid and its values usable, before reading a key from it. Reports each problem with its line and repairs nothing.
---

# Is the config sane

Check `.agents/config.yml` and report what is wrong with it. Change nothing, since the caller decides what a problem means: `build` stops, `setup` repairs and `retro` drops the proposal. When the caller names a changed copy of the file, check that copy.

## The checks

- The file exists and is valid YAML. Report the parser's message and the line that causes it, which a parser often reports as the line after the fault. Run no other check on an invalid file.
- `gate` and `commit_style` are present.
- `gate`, and `e2e` when present, are non-empty strings.
- `commit_style` names a preset, which is the file of that name in `../build/styles/` beside this skill, or an existing file in the repository. Reading these presets is allowed, since they are data.
- A style file, or the preset, that `extends:` another style does not extend a style that itself extends another.
- `tracker`, when present, is `markdown` or `github`.

Leave out `build_model`, which cannot be checked in advance, and `gh auth status`, since a logged-out or missing `gh` breaks the environment and not the file. Never guess a value from the repository.

## The report

Reply with `sane` when every check passes. Otherwise list each problem on a line of its own: the line of `.agents/config.yml` or of the style file that holds it, the key, the check it fails, and the line to add or change, which for a missing key is the end of the file.
