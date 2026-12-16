---
id: FR-0017
status: done
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:54:00Z"
code-inspection: passed
---

# FR-0017 Display the components of a field

## Requirements

- **R1** — WHERE the data type of the field under the cursor has components, the browser SHALL display a line for each component that has a value, with its position, its name, and its value.
- **R2** — WHERE the user gives `--all` too, the browser SHALL display each component that the data type defines, also an empty one.
- **R3** — WHERE the value holds a component that the data type does not define, the browser SHALL display it with no name.
- **R4** — The data type of OBX-5 SHALL be the one that OBX-2 declares.
- **R5** — IF the lines of a field do not fit in the panel, THEN the last line SHALL be `… more`.

A component that holds subcomponents is displayed as its raw text. The confirmed feature list puts the cursor on a field, and not on a component as the pitch draws it.

## Design

### Decisions

- **The browser holds the dictionary of its view.** The components come from the data type, and the labelled view names fields only. Not taken: components in the labelled view, which the other commands would then build and not use.
- **The labelled view holds the delimiters of its message, and each labelled field holds the data type of its value.** Both are known where the view is built, and FR-0018 needs the delimiters too.

### Specifications

- **S1** — Given `DOE^JANE^Q` in PID-5, then the lines are `.1 Family Name DOE`, `.2 Given Name JANE`, and `.3` with `Q` (R1).
- **S2** — Given OBX-2 of `CWE`, then OBX-5 has the components of CWE (R4).
- **S3** — Given a panel of six lines and a field of nine components, then the sixth line is `… more` (R5).

## Code inspection

A fresh agent inspected work package WP-0009 at `8bac8c9`, and reported three findings that must be fixed and six minor ones. The agent that wrote the code corrected them in the commit that adds this section, except those below, and no second inspection followed.

- **Not changed** — where a signal such as `kill` ends pipehat, the terminal stays on the screen of the browser. FR-0014 states it.
- **Not changed** — Escape and another key that arrive in one read are both lost, and an input byte that is not UTF-8 breaks the drawing. Both happen inside Breeze.
