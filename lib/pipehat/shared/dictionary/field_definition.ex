defmodule Pipehat.Shared.Dictionary.FieldDefinition do
  @moduledoc """
  The definition of a field of a segment, at its position.

  `maximum_repetitions` is `:unlimited` where the version sets no limit.
  `maximum_length` and `table_number` are `nil` where the version gives none.
  """

  @enforce_keys [:position, :name, :data_type_code]
  defstruct position: nil,
            name: nil,
            data_type_code: nil,
            required?: false,
            maximum_repetitions: 1,
            maximum_length: nil,
            table_number: nil

  @type t :: %__MODULE__{
          position: pos_integer(),
          name: String.t(),
          data_type_code: String.t(),
          required?: boolean(),
          maximum_repetitions: pos_integer() | :unlimited,
          maximum_length: pos_integer() | nil,
          table_number: pos_integer() | nil
        }
end
