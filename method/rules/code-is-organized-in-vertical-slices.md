# Code is organized in vertical slices

**The `arc-vertical-slice` skill decides how the code is organized.** Each use case is one directory that holds what the use case needs.

**Why:** a change to one use case then stays in one directory.

**How to apply:** before adding a use case or a module, read the `arc-vertical-slice` skill in `.claude/skills/`. A new slice boundary is a decision of the engineer.

Related:

- the the-engineer-decides-dependencies-architecture-and-tooling rule
