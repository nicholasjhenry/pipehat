defmodule Pipehat.Features.ExplainField.Explanation do
  @moduledoc """
  What the dictionary of a version says about the element at a path.

  `table` is `nil` where the element takes its values from no table, or where the
  dictionary holds no values for it. The table number of the definition tells the
  two apart.
  """

  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.Dictionary.ComponentDefinition
  alias Pipehat.Shared.Dictionary.DataType
  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.Dictionary.SegmentDefinition
  alias Pipehat.Shared.Dictionary.Table

  @enforce_keys [:path, :version, :selection, :segment_definition, :definition, :data_type]
  defstruct [:path, :version, :selection, :segment_definition, :definition, :data_type, :table]

  @type t :: %__MODULE__{
          path: HL7.Path.t(),
          version: String.t(),
          selection: Dictionary.selection(),
          segment_definition: SegmentDefinition.t(),
          definition: FieldDefinition.t() | ComponentDefinition.t(),
          data_type: DataType.t(),
          table: Table.t() | nil
        }
end
