---
id: FR-0012
status: built
work-package: WP-0001
business-activity: BA-0003
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:16:31Z"
code-inspection: pending
---

# FR-0012 Display the data type of a field

## Requirements

- **R1** — WHEN the user asks to explain a path, pipehat SHALL display the code and the name of the data type of the element at the path.
- **R2** — WHERE the data type has components, pipehat SHALL display the position, the name, and the data type code of each component, in the order of their positions.

The feature adds to the output of `pipehat explain` from FR-0011. It needs no design package. Every data type code that a version uses is defined in its dictionary, so no requirement covers an unknown code.
