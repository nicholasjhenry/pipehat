defmodule Pipehat.Features.ExplainField.Explanation do
  @moduledoc "What the dictionary of a version says about the element at a path."

  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.Dictionary.ComponentDefinition
  alias Pipehat.Shared.Dictionary.DataType
  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.Dictionary.SegmentDefinition

  @enforce_keys [:path, :version, :selection, :segment_definition, :definition, :data_type]
  defstruct [:path, :version, :selection, :segment_definition, :definition, :data_type]

  @type t :: %__MODULE__{
          path: HL7.Path.t(),
          version: String.t(),
          selection: Dictionary.selection(),
          segment_definition: SegmentDefinition.t(),
          definition: FieldDefinition.t() | ComponentDefinition.t(),
          data_type: DataType.t()
        }
end
