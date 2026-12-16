defmodule Pipehat.Features.CompareMessages.Difference do
  @moduledoc """
  A field, or a whole segment, that differs between two messages. A value is `nil`
  where its message does not hold the element.
  """

  @enforce_keys [:path, :left_value, :right_value]
  defstruct [:path, :left_value, :right_value]

  @type t :: %__MODULE__{
          path: HL7.Path.t(),
          left_value: String.t() | nil,
          right_value: String.t() | nil
        }
end
