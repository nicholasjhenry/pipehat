# The modeling practice is functional

**The models built after the concept map are product types and sum types.** An entity with a lifecycle also takes a state machine. An entity with no lifecycle takes none.

**The types of an HL7 message are those of the `elixir_hl7` package.** The overall model does not model them again.

**Why:** the engineer selected the practice on the agent's recommendation. The domain that remains beside `elixir_hl7` is reference data and view values, and few of its entities have a lifecycle.

**How to apply:** in the Develop an Overall Model process, build these models and no other. Name a state machine only for an entity whose states the domain names.

Related:

- the work-is-managed-with-feature-driven-development rule
