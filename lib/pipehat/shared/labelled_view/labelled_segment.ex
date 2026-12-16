defmodule Pipehat.Shared.LabelledView.LabelledSegment do
  @moduledoc """
  A segment with its name, its fields, and its line of the message. The name is `nil`
  where the dictionary does not define the segment.
  """

  alias Pipehat.Shared.LabelledView.LabelledField

  @enforce_keys [:path, :name, :raw_line, :fields]
  defstruct [:path, :name, :raw_line, :fields]

  @type t :: %__MODULE__{
          path: HL7.Path.t(),
          name: String.t() | nil,
          raw_line: String.t(),
          fields: [LabelledField.t()]
        }
end
