# Code is organized in vertical slices

**The `arc-vertical-slice` skill decides how the code is organized.** Each use case is one directory under `lib/pipehat/features/`, named as `verb_noun`, such as `explain_field/`.

**A slice holds no command, event, or handler file.** Pipehat only reads messages. A file in a slice is named for its role: `query.ex` computes the answer, `renderer.ex` writes it as text, and `view.ex` is an interactive screen.

**The other code has these places:**

- `lib/pipehat/cli.ex` parses the arguments and calls the slice of the command.
- `lib/pipehat/shared/` holds each module that two or more slices use.
- `lib/pipehat/controls/` holds the controls.

**`pipehat` is built as an escript.** An escript cannot read `priv/` when it runs, so data from `priv/` is compiled into a module.

**Why:** a change to one use case then stays in one directory. The skill is written for Phoenix commands and events, and the engineer accepted this form of it for a viewer.

**How to apply:** before adding a use case or a module, read the `arc-vertical-slice` skill in `.claude/skills/`. A new slice boundary is a decision of the engineer.

Related:

- the the-engineer-decides-dependencies-architecture-and-tooling rule
