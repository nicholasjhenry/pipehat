---
id: FR-0022
status: built
work-package: WP-0004
business-activity: BA-0005
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:21:48Z"
code-inspection: pending
---

# FR-0022 Exclude the ignored fields of a comparison

## Requirements

- **R1** — pipehat SHALL leave MSH-7, the time of the message, and MSH-10, its control id, out of the differences of a comparison.
- **R2** — WHERE the user gives `--ignore` with the path of a field, pipehat SHALL leave that field out too, in each segment of that name. The option can be given more than once.
- **R3** — IF the path given to `--ignore` is not the path of a whole field, THEN pipehat SHALL report the path, and exit with status 2.

MSH-7 and MSH-10 differ between any two messages, so they say nothing about a comparison. The feature needs no design package of its own. The design of FR-0021 holds the comparison.
