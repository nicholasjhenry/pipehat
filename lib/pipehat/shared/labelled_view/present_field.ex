defmodule Pipehat.Shared.LabelledView.PresentField do
  @moduledoc """
  The value of a field that is not empty: its text, the element that `elixir_hl7`
  parsed from it, and what a code in it means. The description is `nil` where there is
  none.
  """

  @enforce_keys [:element, :text, :description]
  defstruct [:element, :text, :description]

  @type t :: %__MODULE__{
          element: String.t() | map(),
          text: String.t(),
          description: String.t() | nil
        }
end
