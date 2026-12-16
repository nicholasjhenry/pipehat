---
id: FR-0023
status: built
work-package: WP-0007
business-activity: BA-0006
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:37:18Z"
code-inspection: pending
---

# FR-0023 List the conformance issues of a message

## Requirements

- **R1** — WHEN the user runs `pipehat check` with a file, pipehat SHALL print a line for each conformance issue, with the path and the name of the field.
- **R2** — IF a required field of a segment is empty, THEN pipehat SHALL list it as an issue.
- **R3** — IF the code of a field is not in the HL7 table of the field, THEN pipehat SHALL list it as an issue, with the code and the number of the table.
- **R4** — IF the value of a field is longer than the maximum length of the field, THEN pipehat SHALL list it as an issue, with both lengths.
- **R5** — WHERE a field names a coding system other than HL7, or the dictionary holds no values for its table, pipehat SHALL not check the code.
- **R6** — WHERE the value is `""`, the HL7 null, pipehat SHALL not check its code or its length, and SHALL count the field as present.
- **R7** — IF pipehat lists an issue, THEN it SHALL exit with status 1, and otherwise with status 0.
- **R8** — WHERE the file holds several messages, pipehat SHALL print the number, the type, and the control id of each message that has an issue.
- **R9** — IF the dictionary is not that of the declared version, THEN pipehat SHALL report on the standard error which version it checked against, and SHALL not check the code of the version in MSH-12.

**Pipehat does not check** the order and the presence of segments, the number of repetitions, the components inside a field, or whether a date or a number is valid. The engineer accepted this scope. No issue does not mean that a message conforms.

A site can add codes to a table that HL7 leaves to the user, such as 0001. Pipehat knows the suggested values only, so an issue on such a table can be no fault.

The feature needs no design package. The overall model gives the conformance issue, and the labelled view of FR-0001 gives the fields.
