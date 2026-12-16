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
