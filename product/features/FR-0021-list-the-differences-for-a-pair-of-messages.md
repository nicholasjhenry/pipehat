---
id: FR-0021
status: built
work-package: WP-0004
business-activity: BA-0005
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:21:48Z"
code-inspection: pending
---

# FR-0021 List the differences for a pair of messages

## Requirements

- **R1** — WHEN the user runs `pipehat diff` with two files, pipehat SHALL list each field that differs between the two messages, with its path, its value in the first message, and its value in the second.
- **R2** — WHERE a field holds repetitions, pipehat SHALL compare each repetition with the repetition at the same position, and list its path.
- **R3** — WHERE a segment is in one message only, pipehat SHALL list the segment once, with its text.
- **R4** — pipehat SHALL treat a field that is absent, a field that is empty, and trailing empty components as equal.
- **R5** — pipehat SHALL treat a field that holds `""`, the HL7 null, as different from an empty field.
- **R6** — IF the messages differ, THEN pipehat SHALL exit with status 1, and otherwise with status 0.
- **R7** — IF a file holds more than one message, THEN pipehat SHALL report the file, and exit with status 2.

## Design

The feature adds the finding that a comparison gives. FR-0022 leaves fields out of it.

### Decisions

- **Two segments are compared when they have the same name and the same position among the segments of that name.** The second OBX is compared with the second OBX. Not taken: an alignment that looks for the most similar segments. It gives a shorter list where a segment is inserted in the middle, but the path of a difference would then address another segment in each message.
- **The unit of a difference is a repetition of a field, and not a component.** A name such as `DOE^JANE^Q` is read as a whole.
- **Values are compared as parsed, and not as text.** Two messages that declare different delimiters can then be equal in each field except MSH-1 and MSH-2.
- **A file with several messages is an error.** Not taken: comparing the first message of each file, which would hide the others without a word.

### Specifications

- **S1** — Given two equal messages, then the list is empty, and the status is 0 (R1, R6).
- **S2** — Given a name that differs, then the list holds `PID-5` with both values, and the status is 1 (R1, R6).
- **S3** — Given a second identifier that differs, then the list holds `PID-3[2]` and not `PID-3` (R2).
- **S4** — Given a second OBX that differs, then the list holds `OBX[2]-5` (R1).
- **S5** — Given an NTE in the second message only, then the list holds `NTE` with its text (R3).
- **S6** — Given `DOE^JANE` and `DOE^JANE^^`, and an absent and an empty last field, then the list is empty (R4).
- **S7** — Given an empty field and a field that holds `""`, then the list holds the field (R5).
- **S8** — Given a file that holds two messages, then the status is 2 (R7).
