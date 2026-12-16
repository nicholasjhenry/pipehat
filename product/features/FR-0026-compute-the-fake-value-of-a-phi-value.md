---
id: FR-0026
status: built
work-package: WP-0005
business-activity: BA-0007
requirements: approved
approved-by: agent
approved-at: "2026-12-16T06:25:55Z"
code-inspection: pending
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
