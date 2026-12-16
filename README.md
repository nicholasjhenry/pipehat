# Pipehat

A viewer for HL7 messages on the command line, written in Elixir with [Breeze](https://hexdocs.pm/breeze).

## Setup

Prerequisite: [mise-en-place](https://mise.jdx.dev/).

```sh
git submodule update --init
mise install
mise exec -- mix setup
mise exec -- mix precommit
```

## Build

`mix escript.build` writes one executable file, `pipehat`. It needs Erlang on the machine that runs it.

```sh
MIX_ENV=prod mise exec -- mix escript.build
```

## Use

| Command                       | What it does                                                       |
| ----------------------------- | ------------------------------------------------------------------ |
| `pipehat FILE`                | Displays each segment and field with its name, and what codes mean |
| `pipehat -i FILE`             | Opens the first message in a browser, which shows its keys         |
| `pipehat get PID-3[2].1 FILE` | Prints the value at a path, with a line for each message           |
| `pipehat explain PV1-2`       | Displays the definition, the data type, and the codes of a field   |
| `pipehat diff FILE FILE`      | Lists the fields that differ, and leaves out MSH-7 and MSH-10      |
| `pipehat check FILE`          | Lists the fields that do not conform: required, codes, and lengths |

`FILE` can be `-` for the standard input, except with `-i`. When the output is not a terminal, `pipehat FILE` passes the message through unchanged. `pipehat help` lists every option.

- **`--all`** displays the empty fields too.
- **`--check`** displays the conformance issues under each field.
- **`--json`** prints one JSON object for each message, and cannot be given with `--check`.
- **`--mask`** replaces the identifying values of PID, NK1, GT1, and IN1 with invented ones. The same value and key always give the same result. The key comes from the variable `PIPEHAT_MASK_KEY`, and needs 16 characters or more.

**`--mask` does not make a message anonymous.** It leaves free text, the group number in IN1-8, and every other segment as they are, such as NTE-3, OBX-5, PV1-19, and MRG.

A conformance check looks at fields only, and no issue does not mean that a message conforms. `priv/dictionary/SOURCE.md` states where the definitions come from, and their known faults.
