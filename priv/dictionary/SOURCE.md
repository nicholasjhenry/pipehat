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
