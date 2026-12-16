---
id: FR-0016
status: done
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:53:16Z"
code-inspection: passed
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

## Code inspection

A fresh agent inspected work package WP-0009 at `8bac8c9`, and reported three findings that must be fixed and six minor ones. The agent that wrote the code corrected them in the commit that adds this section, except those below, and no second inspection followed.

- **Not changed** — where a signal such as `kill` ends pipehat, the terminal stays on the screen of the browser. FR-0014 states it.
- **Not changed** — Escape and another key that arrive in one read are both lost, and an input byte that is not UTF-8 breaks the drawing. Both happen inside Breeze.
