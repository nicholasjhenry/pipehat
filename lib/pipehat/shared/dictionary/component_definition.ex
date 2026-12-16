defmodule Pipehat.Shared.Dictionary.ComponentDefinition do
  @moduledoc """
  The definition of a component of a data type, at its position.

  `maximum_length` and `table_number` are `nil` where the version gives none.
  """

  @enforce_keys [:position, :name, :data_type_code]
  defstruct position: nil,
            name: nil,
            data_type_code: nil,
            required?: false,
            maximum_length: nil,
            table_number: nil

  @type t :: %__MODULE__{
          position: pos_integer(),
          name: String.t(),
          data_type_code: String.t(),
          required?: boolean(),
          maximum_length: pos_integer() | nil,
          table_number: pos_integer() | nil
        }
end
