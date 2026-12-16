---
id: FR-0007
status: built
work-package: WP-0002
business-activity: BA-0002
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:20:06Z"
code-inspection: pending
---

# FR-0007 Print the raw text of a message

## Requirements

- **R1** — WHILE the output is not a terminal, WHEN the user runs pipehat with a file and no other command, pipehat SHALL print the bytes of the file unchanged.
- **R2** — WHEN the file is given as `-`, pipehat SHALL read the standard input.
- **R3** — IF the file cannot be read, THEN pipehat SHALL report the file and the reason, and exit with status 2.

Pipehat does not check that the bytes are HL7, so it is safe in the middle of a script. The feature needs no design package and no slice of its own, because it computes nothing.
