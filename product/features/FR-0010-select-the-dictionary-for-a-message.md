---
id: FR-0010
status: done
work-package: WP-0001
business-activity: BA-0003
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:14:37Z"
code-inspection: passed
---

# FR-0010 Select the dictionary for a message

## Requirements

- **R1** — WHEN a message declares a version that has a dictionary, pipehat SHALL select the dictionary of that version.
- **R2** — IF a message declares a numbered version that has no dictionary, THEN pipehat SHALL select the dictionary of the nearest version, and SHALL report that the selection is not exact.
- **R3** — IF a message declares no version, or one that is not a version number, THEN pipehat SHALL select the dictionary of version 2.5.1, and SHALL report that it is the default.

## Design

The feature adds the dictionary of each HL7 version from 2.1 to 2.7.1, and the selection of one for a message. Each later feature that shows a name, a data type, or a coded value reads it.

### Decisions

- **The dictionary is a nested value for one version.** It holds the segment definitions, which hold their field definitions, and the data types, which hold their component definitions. Not taken: flat entries by path. The overall model chose the nested form.
- **A component has a definition of its own, and not only a name.** The overall model gives a data type the names of its components. A component also has a data type and a table, and without the table a coded component such as the identifier type in PID-3.5 cannot be decoded.
- **The dictionary also holds the description of each message type.** Not taken: a separate source for it. The header of FR-0002 needs the description for the version of the message, and the source data gives it for each version.
- **The nearest version is the highest known version below the declared one, or the lowest known version where none is below.** Not taken: the closest number in either direction. HL7 versions add to earlier ones, so a lower version defines only fields the message can hold.
- **The data is compiled into the program.** Not taken: a file read when the program runs. An escript cannot read `priv/`.

### Specifications

The design practice of these records is a given-then example for each kind of input.

- **S1** — Given a message of version 2.3, then the dictionary is that of 2.3, and the selection is exact (R1).
- **S2** — Given a message of version 2.8, then the dictionary is that of 2.7.1, and the selection is the nearest to 2.8 (R2).
- **S3** — Given a message of version 2.0, then the dictionary is that of 2.1, and the selection is the nearest to 2.0 (R2).
- **S4** — Given a message with an empty version, then the dictionary is that of 2.5.1, and the selection is the default (R3).
- **S5** — Given a message whose version is a word, then the dictionary is that of 2.5.1, and the selection is the default (R3).

### Earlier and later features

- FR-0001, FR-0005, FR-0011, FR-0012, FR-0013, FR-0017, and FR-0023 rely on the three kinds of selection and on the nested form.
- FR-0002 relies on the descriptions of the message types.

## Code inspection

Inspected with the work package WP-0001 at `24d068a`, by a fresh agent that did not write the code. The first inspection did not pass. It found fifteen items, and each one is corrected in the commit that adds this section.

- **The built program wrote a log line of `back_breeze` to its output.** The program now starts no application by itself.
- **The built program encoded text twice.** It now writes bytes unchanged.
- **Tests were missing** for a field that is not required, its repetitions, a length that is not given, the limits of a component, the form of a path, the standard input, and the help. They are added, and temporary changes to the code made them fail.
- **The reader refused a batch file, and one broken message hid its cause.** It now drops the batch segments, and names the broken message.
- **Errors were misleading** for too many arguments, an option with no value, and a closed pipe. They are corrected, and a version together with a file is refused.
- **The data of version 2.6** held five damaged names and one data type listed as a segment. `priv/dictionary/SOURCE.md` records the correction.
- **This record and the overall model** left out facts that the build added.
