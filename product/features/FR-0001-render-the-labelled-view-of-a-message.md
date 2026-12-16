---
id: FR-0001
status: done
work-package: WP-0006
business-activity: BA-0001
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:31:04Z"
code-inspection: passed
---

# FR-0001 Render the labelled view of a message

## Requirements

- **R1** — WHILE the output is a terminal, WHEN the user runs pipehat with a file and no other command, pipehat SHALL print the labelled view of each message: the id and the name of each segment, and under it the position, the name, and the value of each field.
- **R2** — WHERE a field holds repetitions, pipehat SHALL print a line for each one, with its number.
- **R3** — WHERE a message holds several segments with one name, pipehat SHALL print the number of each one after the first.
- **R4** — IF the dictionary does not define a segment or a field, THEN pipehat SHALL print it with no name.
- **R5** — IF a value holds a control character, THEN pipehat SHALL print a replacement character in its place, so that a message cannot control the terminal.

## Design

The feature adds the labelled view, a value that joins a message with its dictionary. The header, the JSON, the browser, and the conformance issues are all read from it.

### Decisions

- **The labelled view is built once and holds every field, also the empty ones.** The renderer decides what to leave out. Not taken: leaving the empty fields out when the view is built, because `--all` and the browser need them.
- **A repetition is a labelled field of its own**, with a path of its own. Not taken: one labelled field that holds a list of repetitions. A line, a cursor position, and a difference then all have one path.
- **A value is shown as the message writes it**, such as `12345^^^HOSP^MR`. Not taken: the form in the pitch, `12345 · HOSP · MR`, because it hides which component a part is.
- **The raw line of a segment is written from the parsed segment**, with the delimiters of the message.

### Specifications

- **S1** — Given a message of version 2.5.1, then PID-5 has the name Patient Name and the value `DOE^JANE^Q` (R1).
- **S2** — Given two identifiers, then the labelled fields are `PID-3` and `PID-3[2]` (R2).
- **S3** — Given two OBX segments, then the second one is `OBX[2]`, and its fields are `OBX[2]-1` and on (R3).
- **S4** — Given a segment ZPI, or a field after the last one of its definition, then the name is absent and the value is present (R4).
- **S5** — Given a value with an escape character, then the output has none (R5).
- **S6** — Given a field that is absent, empty, or holds delimiters only, then the labelled field is empty. Given `""`, then it is present (R1).

### Earlier and later features

- FR-0010 gives the dictionary, and how it was selected.
- FR-0002 to FR-0006 add the header, the empty fields, and the descriptions. FR-0008, FR-0014, and FR-0024 read the labelled view.

## Build record

- The tests of the labelled fields, `labelling field with …` and `labelling segment with …`, passed on their first run, because the labelled view was written in the same step. Four temporary changes each made a test fail: an empty check that looks at the whole text only, a segment that ends at its definition, a repetition that always takes the first value, and a fixed repetition delimiter.

## Code inspection

A fresh agent inspected work package WP-0006 at `b4ddc28`, and reported three findings that must be fixed and nine minor ones. The agent that wrote the code corrected them in the commit that adds this section, and no second inspection followed.

- **Not changed** — the description of some tables is long, because the text comes from the standard.
- **A limit** — the view of a message with 60,000 segments and every empty field takes about 14 seconds.
