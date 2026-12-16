---
id: FR-0023
status: done
work-package: WP-0007
business-activity: BA-0006
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:37:18Z"
code-inspection: passed
---

# FR-0023 List the conformance issues of a message

## Requirements

- **R1** — WHEN the user runs `pipehat check` with a file, pipehat SHALL print a line for each conformance issue, with the path and the name of the field.
- **R2** — IF a required field of a segment is empty, THEN pipehat SHALL list it as an issue.
- **R3** — IF the code of a field is not in the HL7 table of the field, THEN pipehat SHALL list it as an issue, with the code and the number of the table.
- **R4** — IF the value of a field is longer than the maximum length of the field, and is not a code of the table of the field, THEN pipehat SHALL list it as an issue, with both lengths.
- **R5** — WHERE a field names a coding system other than HL7, or the dictionary holds no values or only examples for its table, or the table belongs to a later component of the field, pipehat SHALL not check the code.
- **R6** — WHERE the value is `""`, the HL7 null, pipehat SHALL not check its code or its length, and SHALL count the field as present.
- **R7** — IF pipehat lists an issue, THEN it SHALL exit with status 1, and otherwise with status 0.
- **R8** — WHERE the file holds several messages, pipehat SHALL print the number, the type, and the control id of each message that has an issue.
- **R9** — IF the dictionary is not that of the declared version, THEN pipehat SHALL report on the standard error which version it checked against, and SHALL not check the code of the version in MSH-12.
- **R10** — WHERE the dictionary is that of version 2.3, pipehat SHALL check the codes only, and SHALL report on the standard error that it does.

**Pipehat does not check** the order and the presence of segments, the number of repetitions, the components inside a field, or whether a date or a number is valid. The engineer accepted this scope. No issue does not mean that a message conforms.

A site can add codes to a table that HL7 leaves to the user, such as 0001. Pipehat knows the suggested values only, so an issue on such a table can be no fault.

The feature needs no design package. The overall model gives the conformance issue, and the labelled view of FR-0001 gives the fields.

## Code inspection

A fresh agent inspected work package WP-0007 at `0a47c0f`, and compared the dictionary with the text of the standard. It reported five findings that must be fixed and four minor ones. The agent that wrote the code corrected them in the commit that adds this section, and no second inspection followed.

- **Version 2.3 is checked for codes only.** The data of that version differs from the standard in many fields, and the comparison was not complete. `priv/dictionary/SOURCE.md` states it.
- **The definitions of versions 2.1, 2.2, 2.5, and 2.7.1 were not compared** with the standard.
