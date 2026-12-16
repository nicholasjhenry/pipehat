---
id: FR-0025
status: done
work-package: WP-0005
business-activity: BA-0007
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:25:55Z"
code-inspection: passed
---

# FR-0025 Replace the PHI values of a message

## Requirements

- **R1** — WHERE the user gives `--mask`, pipehat SHALL replace each PHI value of PID, NK1, GT1, and IN1 by its fake value, in each segment and each repetition.
- **R2** — pipehat SHALL keep every other value of the message, and the parts of a PHI field that identify no person, such as the assigning authority of an identifier.
- **R3** — WHERE the user gives `--mask`, pipehat SHALL report on the standard error that only these four segments are masked, and that other text is not.
- **R4** — IF the environment variable `PIPEHAT_MASK_KEY` is absent or has fewer than 16 characters, THEN pipehat SHALL refuse to mask, and exit with status 2.
- **R5** — IF a line of the file belongs to no message, THEN pipehat SHALL leave it out of the masked text and report how many lines it left out.

The PHI values are the names, identifiers, birth and death dates, addresses, and phone numbers of the patient, the next of kin, the guarantor, and the insured person. The authorization number in IN1-14 and the pre-admit certification in IN1-28 are among them. `lib/pipehat/features/mask_message/phi_fields.ex` lists each field. Inside these fields, each component is masked unless the file lists it as one that identifies no person. The masked text ends each segment with a carriage return, as HL7 states, and it keeps the encoding of the file.

**Some PHI is not masked.** It can be in NTE-3, OBX-5, the visit number in PV1-19, the earlier identifiers in MRG, the group number in IN1-8, a Z-segment, and any other segment. The engineer accepted the fixed list, on condition that the output says so. R3 is that condition.

The feature needs no design package of its own. The design of FR-0026 holds the choices that others rely on.

## Code inspection

Inspected with the work package WP-0005 at `49eb13d`, by a fresh agent that did not write the code. The inspection found ten items, and each one is corrected in the commit that adds this section.

- **Text after a birth date stayed as it was**, so a name in PID-7 survived. R8 is added.
- **The address identifier and the shared phone identifier** were not in the list of components. The list now names the components to keep, and every other one is masked.
- **Some Unicode values stopped the program from ending.** Each code point is now replaced on its own.
- **Lines before the first message and batch segments were dropped without a word.** They are now counted.
- **Most fields had no test.** `mask_each_field_test.exs` now covers each field and each component.
- **Smaller corrections:** the key is measured in characters, a licence keeps its issuing state, escape sequences and the declared escape character are respected, and a Latin-1 file stays in Latin-1.
- **IN1-14 and IN1-28 were not masked.** The inspector left the choice open. They are now masked, as the safer choice. The group number in IN1-8 is not, and the notice names it.
