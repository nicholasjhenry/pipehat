# A change is committed on develop, when the engineer asks and mix precommit passes

**The agent commits only when the engineer asks.** A finished change stays uncommitted until then.

**`mise exec -- mix precommit` passes before each commit.** It compiles with warnings as errors, runs Credo in strict mode, runs Dialyzer, unlocks unused dependencies, formats, and runs the tests.

**Each commit goes on `develop`.** The project has no feature branches and no pull requests.

**`.tool-versions` is added with `git add -f`.** The engineer's global git ignore lists the file.

**Why:** the engineer reviews each change before it enters the history.

**How to apply:** when the engineer asks for a commit, run `mise exec -- mix precommit`. Where it passes, commit on `develop`. Where it fails, report the failure and do not commit.

Related:

- the a-commit-message-follows-conventional-commits rule
