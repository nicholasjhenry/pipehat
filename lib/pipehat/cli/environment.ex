defmodule Pipehat.CLI.Environment do
  @moduledoc """
  What a command reads from the system it runs on.

  `terminal?` states whether the output goes to a terminal.
  """

  @enforce_keys [:terminal?, :read_file, :read_standard_input]
  defstruct [:terminal?, :read_file, :read_standard_input]

  @type t :: %__MODULE__{
          terminal?: boolean(),
          read_file: (Path.t() -> {:ok, binary()} | {:error, File.posix()}),
          read_standard_input: (-> binary())
        }

  @doc "The environment of the running system."
  @spec system() :: t()
  def system do
    %__MODULE__{
      terminal?: terminal?(),
      read_file: &File.read/1,
      read_standard_input: &read_standard_input/0
    }
  end

  defp terminal? do
    case :io.getopts() do
      options when is_list(options) -> Keyword.get(options, :stdout, false) == true
      {:error, _closed} -> false
    end
  end

  defp read_standard_input do
    case IO.binread(:stdio, :eof) do
      text when is_binary(text) -> text
      _eof_or_error -> ""
    end
  end
end
