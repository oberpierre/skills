---
name: pr
description: Writes a pull request body with a summary visual, before and after evidence and a merge-danger assessment. Use when writing a PR body, not when opening or pushing the pull request.
metadata:
  credits:
    based-on: pr
    author: Matt Pocock
    url: "https://github.com/mattpocock/skills"
    skill: show-me
    skill-author: Dex Horthy
    organisation: Humanlayer
    skill-url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

Write the PR body as text and return it. Never push, never open the pull request. Summarise what the caller hands you, otherwise the branch's diff against its base.

Use this template:

```markdown
## Summary

<diagram, diff-sketch, or tree>

## Evidence

- **Before:** <screenshot/output/failing test run>
  **After:** <screenshot/output/passing test run>

## Merge Danger

**Door:** <one-way or two-way>

<optional: description>

**Blast Radius:** <one-word description>

<optional: potential ramifications of merge>
```

## Sections

Keep prose brief. Use the user's domain language from `GLOSSARY.md`.

### Summary

Pick the smallest view that makes the key point clear. [VISUALS.md](VISUALS.md) shows each kind, and you may use one or several. Place each visual next to the short text it supports.

### Evidence

Show a before and after.

Screenshots are S-tier - when the environment is set up for it and the change is visual.

Execution-based evidence is A-tier. Test results, console output. Show the exact test that now fails and passes, using pseudocode.

### Merge Danger

Describe whether it's a one-way or two-way door. You can walk back through two-way doors, but not one-way doors. A PR that is cheap to roll back is lower risk. Changes that involve destructive actions or hard-to-reverse decisions are one-way doors.

The blast radius is the potential impact or scope of the changes introduced by this PR. Consider all possibilities. Examples are layout shift, breakages for consumers, mobile responsiveness, etc.
