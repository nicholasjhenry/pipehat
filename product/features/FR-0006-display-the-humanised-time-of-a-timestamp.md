---
id: FR-0006
status: built
work-package: WP-0006
business-activity: BA-0001
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:36:17Z"
code-inspection: pending
---

# FR-0006 Display the humanised time of a timestamp

## Requirements

- **R1** — WHERE a field holds a date, a time, or a timestamp, pipehat SHALL print it after the value in a form that a person reads, such as `2026-12-15 14:30`, with no more precision than the value has.
- **R2** — WHERE the value has seconds other than zero, a fraction, or a time zone, pipehat SHALL print them.
- **R3** — IF the value is not a valid date or time, THEN pipehat SHALL print the value alone.
- **R4** — WHERE OBX-2 says that the value in OBX-5 is a date, a time, or a timestamp, pipehat SHALL print OBX-5 in the same form.
- **R5** — pipehat SHALL print the time in the header of a message in this form only, or as the message writes it where it is not valid.

The feature needs no design package. The form is the description of the labelled field, which FR-0005 added.
