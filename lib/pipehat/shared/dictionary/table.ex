defmodule Pipehat.Shared.Dictionary.Table do
  @moduledoc "An HL7 table: its name, and the description of each coded value by its code."

  @enforce_keys [:number, :name, :coded_values]
  defstruct [:number, :name, :coded_values]

  @type t :: %__MODULE__{
          number: pos_integer(),
          name: String.t(),
          coded_values: %{String.t() => String.t()}
        }
end
