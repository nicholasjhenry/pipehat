defmodule Pipehat.Shared.Dictionary.SegmentDefinition do
  @moduledoc "The definition of a segment: its name, and its field definitions by position."

  alias Pipehat.Shared.Dictionary.FieldDefinition

  @enforce_keys [:segment_id, :name, :field_definitions]
  defstruct [:segment_id, :name, :field_definitions]

  @type t :: %__MODULE__{
          segment_id: String.t(),
          name: String.t(),
          field_definitions: %{pos_integer() => FieldDefinition.t()}
        }
end
