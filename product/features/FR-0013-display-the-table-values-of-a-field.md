---
id: FR-0013
status: built
work-package: WP-0001
business-activity: BA-0003
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:17:23Z"
code-inspection: pending
---

# FR-0013 Display the table values of a field

## Requirements

- **R1** — WHERE the element at a path takes its values from an HL7 table, WHEN the user asks to explain the path, pipehat SHALL display the number and the name of the table, and each of its codes with its description.
- **R2** — IF the dictionary holds no values for the table, THEN pipehat SHALL display the number of the table and report that it has no values.

The feature adds to the output of `pipehat explain` from FR-0011. It needs no design package. A table number is written with four digits, as the HL7 standard writes it.
