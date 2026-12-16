# A test is written first, from controls, acts once, and is named by given

**Each of these skills applies to every test:**

- `dev-test-first-design` — the test of each outcome is written before its implementation, and the agent waits at each pivotal decision.
- `dev-controls` — the known inputs of a test are controls. The controls ship in `lib/`, under `Pipehat.Controls`.
- `testing-act-once` — a test file acts on the unit once, and asserts each outcome in its own test.
- `testing-names-given` — a describe block names a behavior, and a test name states the outcome, then the condition after "given".

**Why:** a skill applies only when its description matches the task, and this rule makes the four apply to every test.

**How to apply:** before writing a test, read the four skills in `.claude/skills/`.

Related:

- the code-is-organized-in-vertical-slices rule
