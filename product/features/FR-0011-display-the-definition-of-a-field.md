---
id: FR-0011
status: done
work-package: WP-0001
business-activity: BA-0003
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:15:35Z"
code-inspection: passed
---

# FR-0011 Display the definition of a field

## Requirements

- **R1** — WHEN the user asks to explain the path of a field, pipehat SHALL display the name of the field, its segment, whether it is required, its maximum repetitions, and its maximum length.
- **R2** — WHEN the user asks to explain the path of a component or a subcomponent, pipehat SHALL display the name of that component or subcomponent, whether it is required, and its maximum length.
- **R3** — WHERE the user names a version or a file, pipehat SHALL explain the path with the dictionary of that version or of the message in that file.
- **R4** — IF the selected dictionary is not that of the declared version, THEN pipehat SHALL display the version it used and the reason.
- **R5** — IF the text is not the path of a field, THEN pipehat SHALL refuse it and show the form of a path.
- **R6** — IF the dictionary does not define the path, THEN pipehat SHALL report that the version does not define it.

- **R7** — IF the user gives both a version and a file, THEN pipehat SHALL refuse the arguments.

The command is `pipehat explain PATH [FILE | --hl7-version VERSION]`. It needs no design package: it reads the dictionary of FR-0010 and stores nothing.

## Build record

- The tests of the message reader, `reading messages of text with …`, passed on their first run, because the reader was written before them. Temporary change: the reader in `lib/pipehat/shared/message_reader.ex` gave the text to `elixir_hl7` unchanged. Five of the eight tests failed: MLLP framing, a byte order mark, two messages, two messages with a blank line between them, and Latin-1. The code was restored, and all eight passed. The tests for the three line endings did not fail, because `elixir_hl7` accepts each line ending itself.
- The commit of this feature, `153aeb9`, stated this result before it was seen. The first temporary change did not apply, and no test failed. The result above was seen after that commit.

## Code inspection

Inspected with the work package WP-0001 at `24d068a`, by a fresh agent that did not write the code. The first inspection did not pass. It found fifteen items, and each one is corrected in the commit that adds this section.

- **The built program wrote a log line of `back_breeze` to its output.** The program now starts no application by itself.
- **The built program encoded text twice.** It now writes bytes unchanged.
- **Tests were missing** for a field that is not required, its repetitions, a length that is not given, the limits of a component, the form of a path, the standard input, and the help. They are added, and temporary changes to the code made them fail.
- **The reader refused a batch file, and one broken message hid its cause.** It now drops the batch segments, and names the broken message.
- **Errors were misleading** for too many arguments, an option with no value, and a closed pipe. They are corrected, and a version together with a file is refused.
- **The data of version 2.6** held five damaged names and one data type listed as a segment. `priv/dictionary/SOURCE.md` records the correction.
- **This record and the overall model** left out facts that the build added.
