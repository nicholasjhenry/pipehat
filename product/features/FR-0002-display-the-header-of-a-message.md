---
id: FR-0002
status: done
work-package: WP-0006
business-activity: BA-0001
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:31:50Z"
code-inspection: passed
---

# FR-0002 Display the header of a message

## Requirements

- **R1** — WHEN pipehat prints the labelled view of a message, it SHALL print above it a header with the type of the message, the description of the type, the version, the sending and the receiving application, the time, and the control id.
- **R2** — IF the message does not hold one of these values, THEN pipehat SHALL leave it out of the header.
- **R3** — IF one of the two applications is absent, THEN pipehat SHALL print a question mark in its place.
- **R4** — IF the dictionary is not that of the declared version, THEN the header SHALL state the version whose dictionary names the fields.

The description is that of the message code with its trigger event, such as ADT_A01, or else that of the message code alone. The feature needs no design package. FR-0001 holds the labelled view, and the overall model holds the header.

## Code inspection

A fresh agent inspected work package WP-0006 at `b4ddc28`, and reported three findings that must be fixed and nine minor ones. The agent that wrote the code corrected them in the commit that adds this section, and no second inspection followed.

- **Not changed** — the description of some tables is long, because the text comes from the standard.
- **A limit** — the view of a message with 60,000 segments and every empty field takes about 14 seconds.
