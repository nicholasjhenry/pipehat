---
id: FR-0013
status: done
work-package: WP-0001
business-activity: BA-0003
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:17:23Z"
code-inspection: passed
---

# FR-0013 Display the table values of a field

## Requirements

- **R1** — WHERE the element at a path takes its values from an HL7 table, WHEN the user asks to explain the path, pipehat SHALL display the number and the name of the table, and each of its codes with its description.
- **R2** — IF the dictionary holds no values for the table, THEN pipehat SHALL display the number of the table and report that it has no values.

The feature adds to the output of `pipehat explain` from FR-0011. It needs no design package. A table number is written with four digits, as the HL7 standard writes it.

## Code inspection

Inspected with the work package WP-0001 at `24d068a`, by a fresh agent that did not write the code. The first inspection did not pass. It found fifteen items, and each one is corrected in the commit that adds this section.

- **The built program wrote a log line of `back_breeze` to its output.** The program now starts no application by itself.
- **The built program encoded text twice.** It now writes bytes unchanged.
- **Tests were missing** for a field that is not required, its repetitions, a length that is not given, the limits of a component, the form of a path, the standard input, and the help. They are added, and temporary changes to the code made them fail.
- **The reader refused a batch file, and one broken message hid its cause.** It now drops the batch segments, and names the broken message.
- **Errors were misleading** for too many arguments, an option with no value, and a closed pipe. They are corrected, and a version together with a file is refused.
- **The data of version 2.6** held five damaged names and one data type listed as a segment. `priv/dictionary/SOURCE.md` records the correction.
- **This record and the overall model** left out facts that the build added.
