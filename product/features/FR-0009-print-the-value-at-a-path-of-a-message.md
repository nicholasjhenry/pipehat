---
id: FR-0009
status: built
work-package: WP-0003
business-activity: BA-0002
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:20:36Z"
code-inspection: pending
---

# FR-0009 Print the value at a path of a message

## Requirements

- **R1** — WHEN the user runs `pipehat get` with a path and a file, pipehat SHALL print the value at the path on a line of its own.
- **R2** — WHERE the value holds components or subcomponents, pipehat SHALL print them joined by the delimiters that the message declares, with each escape sequence unchanged.
- **R3** — WHERE the file holds several messages, pipehat SHALL print one line for each message, in the order of the file.
- **R4** — IF a message holds no value at the path, THEN pipehat SHALL print an empty line for it.
- **R5** — WHERE the path holds a `[*]`, pipehat SHALL print each segment or repetition it addresses on a line of its own.
- **R6** — IF the path is not the path of a field, THEN pipehat SHALL report the path, and exit with status 2.

A path with no repetition addresses the first repetition, as it does in `elixir_hl7`. An empty line, rather than an error, keeps the lines of the output in step with the messages. The feature needs no design package.
