defmodule Pipehat.Shared.LabelledView.LabelledField do
  @moduledoc """
  One repetition of a field, with its path and its value. The definition is `nil`
  where the dictionary does not define the field.
  """

  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.LabelledView.PresentField

  @enforce_keys [:path, :definition, :value]
  defstruct [:path, :definition, :value]

  @type t :: %__MODULE__{
          path: HL7.Path.t(),
          definition: FieldDefinition.t() | nil,
          value: :empty | PresentField.t()
        }

  @spec name(t()) :: String.t() | nil
  def name(%__MODULE__{definition: nil}), do: nil
  def name(%__MODULE__{definition: definition}), do: definition.name
end
