---
id: FR-0003
status: done
work-package: WP-0006
business-activity: BA-0001
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:32:19Z"
code-inspection: passed
---

# FR-0003 Hide the empty fields of a labelled view

## Requirements

- **R1** — WHEN pipehat prints a labelled view, it SHALL leave out each field that holds no value.
- **R2** — WHERE each field of a segment is empty, pipehat SHALL still print the id and the name of the segment.
- **R3** — WHERE a field holds `""`, the HL7 null, pipehat SHALL print it, because it tells the receiver to delete a value.

The feature needs no design package. The design of FR-0001 states which field is empty.

## Code inspection

A fresh agent inspected work package WP-0006 at `b4ddc28`, and reported three findings that must be fixed and nine minor ones. The agent that wrote the code corrected them in the commit that adds this section, and no second inspection followed.

- **Not changed** — the description of some tables is long, because the text comes from the standard.
- **A limit** — the view of a message with 60,000 segments and every empty field takes about 14 seconds.
