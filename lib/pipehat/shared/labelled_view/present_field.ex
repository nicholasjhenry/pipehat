defmodule Pipehat.Shared.LabelledView.PresentField do
  @moduledoc """
  The value of a field that is not empty: its text, and the element that `elixir_hl7`
  parsed from it.
  """

  @enforce_keys [:element, :text]
  defstruct [:element, :text]

  @type t :: %__MODULE__{element: String.t() | map(), text: String.t()}
end
