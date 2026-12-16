---
id: FR-0025
status: built
work-package: WP-0005
business-activity: BA-0007
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:25:55Z"
code-inspection: pending
---

# FR-0025 Replace the PHI values of a message

## Requirements

- **R1** — WHERE the user gives `--mask`, pipehat SHALL replace each PHI value of PID, NK1, GT1, and IN1 by its fake value, in each segment and each repetition.
- **R2** — pipehat SHALL keep every other value of the message, and the parts of a PHI field that identify no person, such as the assigning authority of an identifier.
- **R3** — WHERE the user gives `--mask`, pipehat SHALL report on the standard error that only these four segments are masked, and that other text is not.
- **R4** — IF the environment variable `PIPEHAT_MASK_KEY` is absent or has fewer than 16 characters, THEN pipehat SHALL refuse to mask, and exit with status 2.
- **R5** — IF a line of the file belongs to no segment, THEN pipehat SHALL leave it out of the masked text and report how many lines it left out.

The PHI values are the names, identifiers, birth and death dates, addresses, and phone numbers of the patient, the next of kin, the guarantor, and the insured person. `lib/pipehat/features/mask_message/phi_fields.ex` lists each field. The masked text ends each segment with a carriage return, as HL7 states.

**Some PHI is not masked.** It can be in NTE-3, OBX-5, the visit number in PV1-19, the earlier identifiers in MRG, a Z-segment, and any other segment. The engineer accepted the fixed list, on condition that the output says so. R3 is that condition.

The feature needs no design package of its own. The design of FR-0026 holds the choices that others rely on.
