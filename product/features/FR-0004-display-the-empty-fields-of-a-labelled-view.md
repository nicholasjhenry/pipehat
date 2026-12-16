---
id: FR-0004
status: done
work-package: WP-0006
business-activity: BA-0001
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:32:26Z"
code-inspection: passed
---

# FR-0004 Display the empty fields of a labelled view

## Requirements

- **R1** — WHERE the user gives `--all`, pipehat SHALL print each field that the dictionary defines for a segment, also the empty ones.
- **R2** — WHERE the user gives `--all`, pipehat SHALL print the labelled view also when the output is not a terminal, so that it can be read with a pager.

The feature needs no design package. It shows what FR-0003 hides.

## Code inspection

A fresh agent inspected work package WP-0006 at `b4ddc28`, and reported three findings that must be fixed and nine minor ones. The agent that wrote the code corrected them in the commit that adds this section, and no second inspection followed.

- **Not changed** — the description of some tables is long, because the text comes from the standard.
- **A limit** — the view of a message with 60,000 segments and every empty field takes about 14 seconds.
