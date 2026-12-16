# A draft for review is written to drafts, and is never committed

**A draft that the engineer must review before a decision is written to `drafts/`, at the root of the project.** Its file name starts with the UTC timestamp, as `2026-12-16T06-02-33Z-feature-list-candidates.md`. This rule decides over the global rule that names `tmp/`.

**A file in `drafts/` is never committed.** Only `drafts/.gitkeep` is tracked. The directory is not in `.gitignore`, because Delta hides a file that git ignores.

**A commit names the paths it adds.** `git add -A` and `git add .` would add the drafts.

**A draft is deleted once its decision is made.**

**Why:** the engineer reviews in Delta, and a draft in the ignored `tmp/` directory did not show there.

**How to apply:** before a prompt that asks about a draft, write the draft to `drafts/` and name its path in the question. After the answer, delete the draft. When committing, add each path by name.

Related:

- the a-change-is-committed-on-develop-when-the-engineer-asks-and-mix-precommit-passes rule
