---
id: FR-0026
status: done
work-package: WP-0005
business-activity: BA-0007
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:25:55Z"
code-inspection: passed
---

# FR-0026 Compute the fake value of a PHI value

## Requirements

- **R1** — WHEN pipehat computes the fake value of a PHI value twice with the same masking key, it SHALL give the same fake value.
- **R2** — WHEN the masking key is another one, pipehat SHALL give another fake value.
- **R3** — pipehat SHALL give a fake value that differs from the PHI value.
- **R4** — WHERE the PHI value is an identifier, an address, or a phone number, pipehat SHALL replace each digit by a digit and each letter by a letter of the same case, and keep every other character.
- **R5** — WHERE the PHI value is a name, pipehat SHALL give a name from its own list, in capitals where the PHI value is in capitals.
- **R6** — WHERE the PHI value is a date, pipehat SHALL give a valid date of the same length, and replace a time of day by zeros.
- **R7** — IF the PHI value holds no letter and no digit, as the HL7 null `""` does, THEN pipehat SHALL keep it.
- **R8** — WHERE text other than a time follows a date, pipehat SHALL replace the whole value as R4 states, because the text can hold a name.
- **R9** — WHERE the PHI value holds an escape sequence, pipehat SHALL keep one that stands for a delimiter or for layout, and drop one that stands for characters.

## Design

The feature adds the fake value. FR-0025 puts it in the place of a PHI value.

### Decisions

- **A fake value is computed with HMAC-SHA256 from the masking key, the kind of the value, and the value in capitals.** Nothing is stored, as the overall model states. The same record number then has the same fake in each message and each run, whatever its case.
- **The fake value of an identifier keeps the form of the identifier.** Not taken: a hash of fixed length, which a system that checks lengths refuses.
- **Two PHI values can have the same fake value.** This is the cost of keeping the form: five digits give a hundred thousand fakes. A short identifier, and a name from a list, can meet another one. Not taken: a permutation that keeps the form and never repeats, which needs a cipher that pipehat would have to write itself.
- **The masking key decides the protection.** A person who holds the key can compute the fake of each possible identifier, and find the original.

### Specifications

- **S1** — Given `12345` twice, then both fakes are equal, and hold five digits (R1, R4).
- **S2** — Given `12345` and another key, then the fake differs (R2).
- **S3** — Given each digit and each letter alone, then the fake differs from it (R3).
- **S4** — Given `12 Main St. Apt-4b`, then the fake has the same spaces, marks, and letter cases (R4).
- **S5** — Given `DOE`, then the fake is in capitals. Given `Doe`, then it is the same name with one capital (R5).
- **S6** — Given `1980`, `198001`, `19800101`, and `19800101143000-0500`, then each fake is as long, and starts with a valid date (R6).
- **S7** — Given `""`, then the fake is `""` (R7).

## Code inspection

Inspected with the work package WP-0005 at `49eb13d`, by a fresh agent that did not write the code. The inspection found ten items, and each one is corrected in the commit that adds this section.

- **Text after a birth date stayed as it was**, so a name in PID-7 survived. R8 is added.
- **The address identifier and the shared phone identifier** were not in the list of components. The list now names the components to keep, and every other one is masked.
- **Some Unicode values stopped the program from ending.** Each code point is now replaced on its own.
- **Lines before the first message and batch segments were dropped without a word.** They are now counted.
- **Most fields had no test.** `mask_each_field_test.exs` now covers each field and each component.
- **Smaller corrections:** the key is measured in characters, a licence keeps its issuing state, escape sequences and the declared escape character are respected, and a Latin-1 file stays in Latin-1.
- **IN1-14 and IN1-28 were not masked.** The inspector left the choice open. They are now masked, as the safer choice. The group number in IN1-8 is not, and the notice names it.
