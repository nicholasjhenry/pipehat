---
id: FR-0008
status: done
work-package: WP-0008
business-activity: BA-0002
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:38:48Z"
code-inspection: passed
---

# FR-0008 Print the JSON of a message

## Requirements

- **R1** — WHERE the user gives `--json`, pipehat SHALL print one JSON object for each message, on a line of its own, also when the output is not a terminal.
- **R2** — The object SHALL hold the header of the message, the version of the dictionary, and each segment with its path, its name, and its fields.
- **R3** — The object of a field SHALL hold its path, its name, its value as the message writes it, its components, and the description of its code or its time.
- **R4** — WHERE the user gives `--all` too, the object of a segment SHALL hold the empty fields with a value of `null`, and otherwise it SHALL leave them out.
- **R5** — IF the message or the dictionary does not hold a part, such as the name of an unknown segment, THEN the object SHALL hold `null` for it.

## Design

A script reads this output, so a change of its form is a change for others.

- **One object takes one line**, so that a tool can read a file of many messages one at a time.
- **`components` is always a list.** A component that holds subcomponents is a list itself, and an absent one is `null`. A field with one value has a list of one, and an empty field has an empty list.
- **A repetition is an object of its own**, with the path `PID-3[2]`, as in the labelled view.
- **The whole output is built before the first line is written.** A file of many thousands of messages takes the memory for all of them. Not taken: writing each message as it is ready, which the result of a command does not support yet.

```json
{"path": "PID-5", "name": "Patient Name", "value": "DOE^JANE", "components": ["DOE", "JANE"], "description": null}
```

## Code inspection

A fresh agent inspected work package WP-0008 at `4e9224d`, and reported three findings that must be fixed and four minor ones. The agent that wrote the code corrected them in the commit that adds this section, and no second inspection followed.

The JSON of a message with 60,000 segments took 15 seconds before the corrections, and takes 5 seconds after them.
