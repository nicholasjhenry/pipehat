defmodule Pipehat.Shared.ConformanceIssue do
  @moduledoc "A field that does not agree with its definition, and the reason."

  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.TerminalText

  @enforce_keys [:field, :reason]
  defstruct [:field, :reason]

  @type reason ::
          :required
          | {:not_in_table, code :: String.t(), table_number :: pos_integer()}
          | {:too_long, length :: pos_integer(), maximum_length :: pos_integer()}

  @type t :: %__MODULE__{field: LabelledField.t(), reason: reason()}

  @doc "Writes an issue as a line under its field."
  @spec line(t()) :: String.t()
  def line(issue), do: "✗ " <> TerminalText.printable(describe(issue))

  @doc "States the reason as text."
  @spec describe(t()) :: String.t()
  def describe(%__MODULE__{reason: :required}), do: "is required, and is empty"

  def describe(%__MODULE__{reason: {:not_in_table, code, table_number}}) do
    table_number = table_number |> Integer.to_string() |> String.pad_leading(4, "0")

    "#{code} is not in table #{table_number}"
  end

  def describe(%__MODULE__{reason: {:too_long, length, maximum_length}}) do
    "has #{length} characters, and the maximum is #{maximum_length}"
  end
end
