---
id: FR-0012
status: done
work-package: WP-0001
business-activity: BA-0003
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:16:31Z"
code-inspection: passed
---

# FR-0012 Display the data type of a field

## Requirements

- **R1** — WHEN the user asks to explain a path, pipehat SHALL display the code and the name of the data type of the element at the path.
- **R2** — WHERE the data type has components, pipehat SHALL display the position, the name, and the data type code of each component, in the order of their positions.

The feature adds to the output of `pipehat explain` from FR-0011. It needs no design package. Every data type code that a version uses is defined in its dictionary, so no requirement covers an unknown code.

## Code inspection

Inspected with the work package WP-0001 at `24d068a`, by a fresh agent that did not write the code. The first inspection did not pass. It found fifteen items, and each one is corrected in the commit that adds this section.

- **The built program wrote a log line of `back_breeze` to its output.** The program now starts no application by itself.
- **The built program encoded text twice.** It now writes bytes unchanged.
- **Tests were missing** for a field that is not required, its repetitions, a length that is not given, the limits of a component, the form of a path, the standard input, and the help. They are added, and temporary changes to the code made them fail.
- **The reader refused a batch file, and one broken message hid its cause.** It now drops the batch segments, and names the broken message.
- **Errors were misleading** for too many arguments, an option with no value, and a closed pipe. They are corrected, and a version together with a file is refused.
- **The data of version 2.6** held five damaged names and one data type listed as a segment. `priv/dictionary/SOURCE.md` records the correction.
- **This record and the overall model** left out facts that the build added.
