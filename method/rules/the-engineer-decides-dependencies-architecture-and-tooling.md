# The engineer decides dependencies, architecture, and tooling

**These decisions belong to the engineer:**

- **Dependencies** — adding, removing, or upgrading a package.
- **Architecture** — slice boundaries, module structure, and the public API.
- **Tooling** — which tools, services, and project files the project uses.

**These decisions belong to the agent:**

- **Domain terms** — the HL7 vocabulary, and the names of concepts in code and documents.
- **UI and key bindings** — screen layout, navigation, and the keys the viewer responds to.

**When the agent finds a decision of the engineer during a task, it stops and asks.** It puts the decision through the selection interface, and acts only on the answer.

**Why:** the engineer asked the agent to confirm such decisions, after the agent chose which fire starter tooling to carry over without asking.

**How to apply:** before adding a package, a tool, a project file, a slice, or a public function, ask. Decide a domain term or a key binding without asking, and state it in the reply that ends the task.

Related:

- the work-is-managed-with-feature-driven-development rule
