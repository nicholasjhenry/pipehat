defmodule Pipehat.Shared.LabelledView.LabelledField do
  @moduledoc """
  One repetition of a field, with its path and its value. The definition and the data
  type are `nil` where the dictionary does not define the field.

  The data type is the one of the value. It differs from the definition in OBX-5, whose
  data type OBX-2 declares.

  The issues are empty where the message was not checked.
  """

  alias Pipehat.Shared.ConformanceIssue
  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.LabelledView.PresentField

  @enforce_keys [:path, :definition, :data_type_code, :value]
  defstruct [:path, :definition, :data_type_code, :value, issues: []]

  @type t :: %__MODULE__{
          path: HL7.Path.t(),
          definition: FieldDefinition.t() | nil,
          data_type_code: String.t() | nil,
          value: :empty | PresentField.t(),
          issues: [ConformanceIssue.t()]
        }

  @spec name(t()) :: String.t() | nil
  def name(%__MODULE__{definition: nil}), do: nil
  def name(%__MODULE__{definition: definition}), do: definition.name
end
