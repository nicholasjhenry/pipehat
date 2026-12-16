---
id: FR-0020
status: done
work-package: WP-0009
business-activity: BA-0004
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:57:41Z"
code-inspection: passed
---

# FR-0020 Copy the path of a cursor

## Requirements

- **R1** — WHEN the user presses `y`, the browser SHALL send the path of the cursor to the clipboard.
- **R2** — WHEN the browser sent the path, it SHALL display which path it sent, until the next key.

## Design

### Decisions

- **The browser asks the terminal to fill the clipboard, with the escape sequence OSC 52.** It needs no other program, and works over SSH. Not taken: `pbcopy` and its equivalents, which fill the clipboard of the machine that pipehat runs on.
- **The notice says "sent", and not "copied".** A terminal does not answer, and some terminals ignore the sequence until the user allows it.
- **The function that copies is given to the view when it starts**, so that a test can look at the path.

### Specifications

- **S1** — Given the cursor `MSH-2` and the key `y`, then the text `MSH-2` is copied (R1).
- **S2** — Given the same, then the last line is `MSH-2   sent MSH-2 to the clipboard` (R2).

## Code inspection

A fresh agent inspected work package WP-0009 at `8bac8c9`, and reported three findings that must be fixed and six minor ones. The agent that wrote the code corrected them in the commit that adds this section, except those below, and no second inspection followed.

- **Not changed** — where a signal such as `kill` ends pipehat, the terminal stays on the screen of the browser. FR-0014 states it.
- **Not changed** — Escape and another key that arrive in one read are both lost, and an input byte that is not UTF-8 breaks the drawing. Both happen inside Breeze.
