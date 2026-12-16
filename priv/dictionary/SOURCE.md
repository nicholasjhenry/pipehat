# Source of the dictionary data

The data comes from [hl7-dictionary](https://www.npmjs.com/package/hl7-dictionary) 1.0.1 by Fernando Serrano. Its `package.json` states the MIT licence, and the package ships no licence file. The definitions derive from the HL7 v2 standard.

## Form

Each version is one file, such as `2.5.1.json`, with three maps:

- `segments` — from a segment id to its name and its fields.
- `data_types` — from a data type code to its name and its components.
- `messages` — from a message structure to its description.

A field and a component are each a list of six values, in order of position: name, data type code, required, maximum repetitions, maximum length, and table number. Zero repetitions means no limit. A missing value is `null`.

`tables.json` maps a table number to its name and its coded values. The source holds one set of tables, which every version uses.

## Conversion

- `opt` 2 in the source means required. The other values, optional, conditional, and withdrawn, become not required.
- Runs of spaces in a name become one space.
- The segment structure of each message is left out, because pipehat does not check it.
- In version 2.6, the name of the first field of IVT, PCE, PYE, REL, and VND held a dash with a damaged encoding. It is now a hyphen.
- In version 2.6, the source also lists the data type ED, "Encapsulated Data", as a segment. That segment is removed.
- In table 104, the description of version 2.5.1 read "Release 1.5.1", and that of 2.1 read "Release 2. 1". They now name their version.
- In table 125, the data types CE and TS were missing. They are added.
- In versions 2.5, 2.5.1, and 2.6, TQ1-12 named table 427, which holds incident codes. It now names table 472, as version 2.7 does.
- In version 2.3.1, the maximum length of MSH-9 was 7, which its three components do not fit. It is now 15, as in version 2.4. OBX-4 was required there, and is now optional, as in versions 2.3 and 2.4.
- The maximum length of FT1-23 in version 2.5.1 is now 427, and that of SPM-25 in version 2.6 is now 722, as the standard gives.

## Known faults

- **The lengths and the required fields of version 2.3 differ from the standard in many places.** Examples are EVN-1, which the data requires, and PV1-3, which it limits to 12 characters in place of 80. Pipehat does not check them.
- The definitions of versions 2.1, 2.2, 2.5, and 2.7.1 were not compared with the standard, and those of 2.3.1 were compared for the fields above only, with the versions next to it.
