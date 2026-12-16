---
id: FR-0019
status: built
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:56:30Z"
code-inspection: pending
---

# FR-0019 Move the cursor to the match of a search

## Requirements

- **R1** — WHEN the user presses `/`, the browser SHALL start a search, and SHALL display the term as the user types it.
- **R2** — WHEN the user presses Enter in a search, the browser SHALL move the cursor to the next field that matches the term, and end the search.
- **R3** — A field SHALL match where its path, its name, its value, or its description holds the term. Upper case and lower case are equal.
- **R4** — IF no field after the cursor matches, THEN the browser SHALL go on from the start of the message.
- **R5** — WHEN the user presses `n`, the browser SHALL move the cursor to the next match of the last term.
- **R6** — IF no field matches, THEN the cursor SHALL stay where it is, and the browser SHALL display that there is no match, until the next key.
- **R7** — WHEN the user presses Escape in a search, or Enter with no term, the browser SHALL end the search, and the cursor SHALL stay.
- **R8** — WHILE a search is typed, each character SHALL go to the term, also `q` and `n`, and Backspace SHALL delete the last one.

A search looks at the fields that the browser shows, so it finds an empty field only with `--all`.

## Design

### Decisions

- **The state of the browser is `:browsing`, or `:searching` with the term**, as the state machine of the overall model gives it. The last term stays beside the state, for `n`.
- **A notice is part of the state, and the next key takes it away.** Not taken: a timer.

### Specifications

- **S1** — Given the cursor `MSH-1` and the term `doe`, then the cursor is `PID-5` (R2, R3).
- **S2** — Given the cursor `PV1-2` and the term `evn-1`, then the cursor is `EVN-1` (R4).
- **S3** — Given the term `zzz`, then the cursor stays, and the notice is `no match for zzz` (R6).
- **S4** — Given the keys `/`, `q`, then the browser does not close, and the term is `q` (R8).
