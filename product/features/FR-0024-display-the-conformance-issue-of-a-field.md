---
id: FR-0024
status: done
work-package: WP-0010
business-activity: BA-0006
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:59:26Z"
code-inspection: passed
---

# FR-0024 Display the conformance issue of a field

## Requirements

- **R1** — WHERE the user gives `--check`, the labelled view SHALL display each conformance issue of a field on a line of its own under the field, after the mark `✗`.
- **R2** — WHERE the user gives `--check` with `-i`, the browser SHALL display the issues of the field under the cursor.
- **R3** — WHERE a required field is empty, `--check` SHALL display the field, also without `--all`.
- **R4** — WHERE the user gives no `--check`, pipehat SHALL display no issue.
- **R5** — IF a message is not checked against its own version, or is checked for codes only, THEN pipehat SHALL report it on the standard error, as `pipehat check` does.
- **R6** — IF the user gives `--check` and `--json` together, THEN pipehat SHALL report it, and exit with status 2.

The issues are those that FR-0023 lists. The exit status is 0 also where there are issues, because `--check` is a view, and `pipehat check` is the command for a script. With `--mask`, the masked message is checked.

## Design

### Decisions

- **The issues are shown only when the user asks for them.** A site can use codes that the dictionary does not hold, and each view would then hold lines that are no fault. Not taken: issues in every view.
- **A labelled field holds its issues**, so that the view and the browser display them in the same way. The list is empty where the message was not checked.

### Specifications

- **S1** — Given PID-8 of `Q`, then the line under the field is `✗ Q is not in table 0001` (R1).
- **S2** — Given a PID with no PID-3, then the view holds PID-3 with the line `✗ is required, and is empty` (R3).

## Code inspection

A fresh agent inspected work package WP-0010 at `8e73455`, and reported four findings that must be fixed, three of which were missing tests, and six minor ones. The agent that wrote the code corrected them in the commit that adds this section, and no second inspection followed.

The browser now displays the issues before the value, because a long value filled the panel and hid them.
