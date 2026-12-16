defmodule Pipehat.CLI.Result do
  @moduledoc """
  What a command gives back: its exit status, its output, and its error text.

  Status 0 means the command found nothing wrong, 1 that it found something to
  report, and 2 that it could not run.
  """

  defstruct status: 0, output: "", error: ""

  @type t :: %__MODULE__{status: 0..2, output: iodata(), error: iodata()}
end
