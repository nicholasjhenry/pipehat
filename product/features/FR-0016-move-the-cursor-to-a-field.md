---
id: FR-0016
status: built
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:53:16Z"
code-inspection: pending
---

# FR-0016 Move the cursor to a field

## Requirements

- **R1** — WHEN the user presses the right key, the browser SHALL move the cursor to the next field that it shows.
- **R2** — WHEN the user presses the left key, the browser SHALL move the cursor to the previous field that it shows.
- **R3** — Each repetition of a field SHALL be a stop of its own.
- **R4** — IF the cursor is on the last field of a segment, THEN the right key SHALL move it to the first field of the next segment, and the left key SHALL do the reverse.
- **R5** — WHERE a segment holds no field, the segment itself SHALL be a stop.
- **R6** — IF there is no field in that direction, THEN the cursor SHALL stay where it is.

The feature needs no design package. FR-0014 gives the state of the browser, and how a key reaches it.
