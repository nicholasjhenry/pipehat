---
id: FR-0018
status: done
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:55:12Z"
code-inspection: passed
---

# FR-0018 Underline the raw text of a cursor

## Requirements

- **R1** — The browser SHALL draw a mark `▔` under each character of the raw line that belongs to the field under the cursor.
- **R2** — WHERE the cursor is on a repetition, the browser SHALL mark that repetition only.
- **R3** — WHERE the field is empty, the browser SHALL draw one mark, at the place of the field.
- **R4** — WHERE the cursor is on a segment with no field, the browser SHALL mark the segment id.
- **R5** — IF the marked text is not inside the width of the terminal, THEN the browser SHALL display a later part of the raw line, so that the text is visible.

## Design

### Decisions

- **The place of a field is computed from the raw line and the delimiters.** Not taken: an offset that the parser gives, because `elixir_hl7` gives none.
- **A width counts the columns of the terminal.** Some characters take two columns, and the marks stay under them.
- **The mark is a line of its own.** Breeze 0.6 has no style for underlined text.

### Specifications

- **S1** — Given `PID|1||12345~99887||DOE^JANE^Q` and the cursor `PID-5`, then ten marks start at column 22 (R1).
- **S2** — Given the cursor `PID-3[2]`, then five marks are under `99887` (R2).
- **S3** — Given the cursor `MSH-1`, then one mark is under the first delimiter, and `MSH-2` marks the encoding characters (R1).
- **S4** — Given a field at column 500 and a terminal of 80 columns, then the raw line starts later, and the marks are under the field (R5).

## Build record

- The failure of the new tests was not seen before the code was written. Five temporary changes to the code each made a test of this feature fail: no mark for an empty field, a wrong position in MSH, no split by repetition, no later part of the line, and a wide character that is cut with no space in its place.

## Code inspection

A fresh agent inspected work package WP-0009 at `8bac8c9`, and reported three findings that must be fixed and six minor ones. The agent that wrote the code corrected them in the commit that adds this section, except those below, and no second inspection followed.

- **Not changed** — where a signal such as `kill` ends pipehat, the terminal stays on the screen of the browser. FR-0014 states it.
- **Not changed** — Escape and another key that arrive in one read are both lost, and an input byte that is not UTF-8 breaks the drawing. Both happen inside Breeze.
