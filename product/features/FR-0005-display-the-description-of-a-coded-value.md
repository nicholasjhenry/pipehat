---
id: FR-0005
status: built
work-package: WP-0006
business-activity: BA-0001
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:35:34Z"
code-inspection: pending
---

# FR-0005 Display the description of a coded value

## Requirements

- **R1** — WHERE a field takes its values from an HL7 table, pipehat SHALL print the description of the code after the value, in parentheses.
- **R2** — WHERE the table belongs to the first component of a field, and the value holds that component only, pipehat SHALL print the description too. The processing id in MSH-11 is such a field.
- **R3** — IF the dictionary holds no description for the code, THEN pipehat SHALL print the value alone.

The feature needs no design package. The labelled field gains the description that the overall model gives it.
