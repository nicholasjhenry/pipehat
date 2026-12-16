---
id: FR-0021
status: done
work-package: WP-0004
business-activity: BA-0005
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:21:48Z"
code-inspection: passed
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
- **R8** — IF a line of a file belongs to no segment, THEN pipehat SHALL report the file, and exit with status 2.

## Design

The feature adds the finding that a comparison gives. FR-0022 leaves fields out of it.

### Decisions

- **Two segments are compared when they have the same name and the same position among the segments of that name.** The second OBX is compared with the second OBX. Not taken: an alignment that looks for the most similar segments. It gives a shorter list where a segment is inserted in the middle, but the path of a difference would then address another segment in each message.
- **The order of segments with different names is not compared.** An OBX that moves from one OBR to the next is not a difference. This follows from the first decision.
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

## Code inspection

Inspected with the work package WP-0004 at `300d90e`, by a fresh agent that did not write the code. The inspection found nine items. All but one are corrected in the commit that adds this section.

- **Two messages that differ were reported as equal**, where the difference was in a line that belongs to no segment. `pipehat diff` now refuses such a file, which R8 states.
- **A segment name in lower case stopped the program** with a stack trace. The reader now leaves such a line out and counts it.
- **Tests were missing** for a segment in the first message only, the second file with several messages, empty parts inside a field, a component that moves, different delimiters, and the order of the list. They are added.
- **`pipehat diff - -`, an empty `--ignore`, and a closed pipe** gave misleading text. They are corrected.
- **The order of segments** was not in the decisions. It is added.
- **Not changed:** the inspector found the MSH clause of `ElementText.write_segment/2` unused. FR-0001 uses it for the raw line of a segment.
