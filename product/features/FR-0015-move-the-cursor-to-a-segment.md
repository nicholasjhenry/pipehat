---
id: FR-0015
status: built
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:52:48Z"
code-inspection: pending
---

# FR-0015 Move the cursor to a segment

## Requirements

- **R1** — WHEN the user presses the down key, the browser SHALL move the cursor to the first field of the next segment.
- **R2** — WHEN the user presses the up key, the browser SHALL move the cursor to the first field of the previous segment.
- **R3** — WHERE the segment holds no field, the browser SHALL put the cursor on the segment itself.
- **R4** — IF there is no segment in that direction, THEN the cursor SHALL stay where it is.

The feature needs no design package. FR-0014 gives the state of the browser, and how a key reaches it.
