---
id: FR-0014
status: done
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:41:35Z"
code-inspection: passed
---

# FR-0014 Open the browser for a message

## Requirements

- **R1** — WHEN the user runs `pipehat -i` with a file on a terminal, pipehat SHALL open a full-screen browser of the first message, with the cursor on its first field.
- **R2** — The browser SHALL display the type of the message, the segments, the path, the name, the data type, and the value of the field under the cursor, and the raw line of its segment.
- **R3** — WHERE the file holds several messages, the browser SHALL state how many there are, and that it shows the first.
- **R4** — WHERE the user gives `--all` too, the browser SHALL hold the empty fields, and otherwise it SHALL leave them out.
- **R5** — WHEN the user presses `q` or Ctrl+C, the browser SHALL close, and the terminal SHALL be as it was before.
- **R6** — IF the input or the output is not a terminal, or the file is `-`, THEN pipehat SHALL report it, and exit with status 2.
- **R7** — IF the user gives `-i` and `--json` together, THEN pipehat SHALL report it, and exit with status 2.

**A limit:** where another program ends pipehat with a signal, such as `kill`, the terminal can stay on the screen of the browser. The command `reset` restores it.

## Design

The feature adds the browser, its state, and its screen. FR-0015 to FR-0020 each add a key.

### Decisions

- **The state of the browser is a plain value, and the Breeze view only passes keys to it.** A test then needs no terminal. Not taken: the state in the assigns of the view.
- **The screen is a list of lines of text, computed from the state and the size of the terminal.** Not taken: a tree of Breeze boxes. Two boxes on one line do not lay out side by side in Breeze 0.6, and the marker under the raw line needs exact columns.
- **The cursor is a path of `elixir_hl7`**, as the overall model states. It addresses a field, or a segment where the segment holds no field.
- **The states are Browsing and Searching**, as the state machine of the overall model names them.
- **The browser is opened through the environment of the command line**, so that a test can look at the browser that a command opens.

### Specifications

- **S1** — Given the canonical message, then the cursor is `MSH-1` (R1).
- **S2** — Given a screen of 80 by 20, then it has 20 lines, and no line is wider than 80 columns (R2).
- **S3** — Given two messages, then the first line holds `message 1 of 2` (R3).
- **S4** — Given the view and the key `q`, then the view stops (R5).
- **S5** — Given an output that is a pipe, or the file `-`, then the status is 2 (R6).

## Build record

- The tests of this feature passed on their first run, because they were run only after the code was written. Six temporary changes each made a test fail: `q` that does not stop the view, lines that are not cut, a message count that is not shown, a mark on no segment, the second message in place of the first, and empty fields that stay.
- The built program ran in a pseudo-terminal. It drew the screen, closed on `q` with status 0, and restored the terminal.

## Code inspection

A fresh agent inspected work package WP-0009 at `8bac8c9`, and reported three findings that must be fixed and six minor ones. The agent that wrote the code corrected them in the commit that adds this section, except those below, and no second inspection followed.

- **Not changed** — where a signal such as `kill` ends pipehat, the terminal stays on the screen of the browser. FR-0014 states it.
- **Not changed** — Escape and another key that arrive in one read are both lost, and an input byte that is not UTF-8 breaks the drawing. Both happen inside Breeze.
