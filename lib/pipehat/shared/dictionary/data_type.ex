defmodule Pipehat.Shared.Dictionary.DataType do
  @moduledoc "A data type: its name, and its component definitions by position."

  alias Pipehat.Shared.Dictionary.ComponentDefinition

  @enforce_keys [:code, :name, :component_definitions]
  defstruct [:code, :name, :component_definitions]

  @type t :: %__MODULE__{
          code: String.t(),
          name: String.t(),
          component_definitions: %{pos_integer() => ComponentDefinition.t()}
        }
end
