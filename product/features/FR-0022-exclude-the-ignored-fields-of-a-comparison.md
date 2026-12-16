---
id: FR-0022
status: done
work-package: WP-0004
business-activity: BA-0005
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:21:48Z"
code-inspection: passed
---

# FR-0022 Exclude the ignored fields of a comparison

## Requirements

- **R1** — pipehat SHALL leave MSH-7, the time of the message, and MSH-10, its control id, out of the differences of a comparison.
- **R2** — WHERE the user gives `--ignore` with the path of a field, pipehat SHALL leave that field out too, in each segment of that name. The option can be given more than once.
- **R3** — IF the path given to `--ignore` is not the path of a whole field, THEN pipehat SHALL report the path, and exit with status 2.

MSH-7 and MSH-10 differ between any two messages, so they say nothing about a comparison. The feature needs no design package of its own. The design of FR-0021 holds the comparison.

## Code inspection

Inspected with the work package WP-0004 at `300d90e`, by a fresh agent that did not write the code. The inspection found nine items. All but one are corrected in the commit that adds this section.

- **Two messages that differ were reported as equal**, where the difference was in a line that belongs to no segment. `pipehat diff` now refuses such a file, which R8 states.
- **A segment name in lower case stopped the program** with a stack trace. The reader now leaves such a line out and counts it.
- **Tests were missing** for a segment in the first message only, the second file with several messages, empty parts inside a field, a component that moves, different delimiters, and the order of the list. They are added.
- **`pipehat diff - -`, an empty `--ignore`, and a closed pipe** gave misleading text. They are corrected.
- **The order of segments** was not in the decisions. It is added.
- **Not changed:** the inspector found the MSH clause of `ElementText.write_segment/2` unused. FR-0001 uses it for the raw line of a segment.
