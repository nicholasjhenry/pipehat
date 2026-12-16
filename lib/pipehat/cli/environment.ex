defmodule Pipehat.CLI.Environment do
  @moduledoc """
  What a command reads from the system it runs on.

  `terminal?` states whether the output goes to a terminal. `masking_key` is the
  value of the variable `PIPEHAT_MASK_KEY`, or `nil`.
  """

  @enforce_keys [:terminal?, :read_file, :read_standard_input, :masking_key]
  defstruct [:terminal?, :read_file, :read_standard_input, :masking_key]

  @type t :: %__MODULE__{
          terminal?: boolean(),
          read_file: (Path.t() -> {:ok, binary()} | {:error, File.posix()}),
          read_standard_input: (-> {:ok, binary()} | {:error, term()}),
          masking_key: String.t() | nil
        }

  @doc "The environment of the running system."
  @spec system() :: t()
  def system do
    %__MODULE__{
      terminal?: terminal?(),
      read_file: &File.read/1,
      read_standard_input: &read_standard_input/0,
      masking_key: System.get_env("PIPEHAT_MASK_KEY")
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
      text when is_binary(text) -> {:ok, text}
      :eof -> {:ok, ""}
      {:error, reason} -> {:error, reason}
    end
  end
end
