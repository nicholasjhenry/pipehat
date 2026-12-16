---
id: FR-0007
status: done
work-package: WP-0002
business-activity: BA-0002
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:20:06Z"
code-inspection: passed
---

# FR-0007 Print the raw text of a message

## Requirements

- **R1** — WHILE the output is not a terminal, WHEN the user runs pipehat with a file and no other command, pipehat SHALL print the bytes of the file unchanged.
- **R2** — WHEN the file is given as `-`, pipehat SHALL read the standard input.
- **R3** — IF the file cannot be read, THEN pipehat SHALL report the file and the reason, and exit with status 2.
- **R4** — IF the output cannot be written, THEN pipehat SHALL report the reason, and exit with status 2. A pipe that its reader closed is no failure.

Pipehat does not check that the bytes are HL7, so it is safe in the middle of a script. The feature needs no design package and no slice of its own, because it computes nothing.

## Code inspection

Inspected with the work package WP-0002 at `300d90e`, by a fresh agent that did not write the code. The inspection found five items, and each one is corrected in the commit that adds this section.

- **A full disk lost the output, and the status was 0.** R4 is added. No automated test fills a disk. A run on a full disk image printed the reason and gave status 2.
- **A standard input that cannot be read was taken as empty.** It is now reported.
- **No test ran the program itself.** `test/automated/pipehat/cli/main_test.exs` runs it as a process, and compares the bytes and the status.
- **A closed pipe** printed an error report, and `pipehat -- --help` printed the help. Both are corrected.
