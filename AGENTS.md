---
project-folder: "product/"
---

# Pipehat

Pipehat is a viewer for HL7 messages on the command line, written in Elixir with the [Breeze](https://hexdocs.pm/breeze) terminal UI library. Editing features may follow later. It is a single Mix application.

## Facts

- **Product documentation** is in `product/`, the project folder.
- **Development practices** are in `method/`, and its rules are in `method/rules/`.
- **HL7 parsing** belongs to the [elixir_hl7](https://hexdocs.pm/elixir_hl7) package: parsing a message, querying it by path, modifying it, and reading file streams. Pipehat models the viewer, and writes no HL7 parser.
- **Tool versions** are pinned in `.tool-versions`: Elixir 1.20.5-otp-29 and Erlang 29.1.3. Run Mix through `mise exec --`.
- **The checks** are `mise exec -- mix precommit`.
- **The skills** come from the agents playbook, a git submodule at `third_party/agents-playbook`. Each selected skill is a relative symlink in `.claude/skills/`. After a fresh clone, run `git submodule update --init`.

## Rules

Decisions

- @method/rules/the-engineer-decides-dependencies-architecture-and-tooling.md
- @method/rules/a-draft-for-review-is-written-to-drafts-and-is-never-committed.md

Work

- @method/rules/work-is-managed-with-feature-driven-development.md
- @method/rules/the-modeling-practice-is-functional.md

Code and tests

- @method/rules/code-is-organized-in-vertical-slices.md
- @method/rules/a-test-is-written-first-from-controls-acts-once-and-is-named-by-given.md

Commits

- @method/rules/a-change-is-committed-on-develop-when-the-engineer-asks-and-mix-precommit-passes.md
- @method/rules/a-commit-message-follows-conventional-commits.md
