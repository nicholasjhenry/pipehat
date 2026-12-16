defmodule Pipehat.Features.GetValue.Query do
  @moduledoc "Finds the values at a path of a message."

  alias Pipehat.Shared.ElementText

  @doc """
  The text of each value at a path. A path with no `[*]` has one value, which is
  empty where the message holds nothing at the path.
  """
  @spec values(HL7.t(), HL7.Path.t()) :: [String.t(), ...]
  def values(message, path) do
    separators = ElementText.separators(message)
    level = if path.component, do: :component, else: :repetition

    case message |> HL7.get(path) |> List.wrap() |> List.flatten() do
      [] -> [""]
      values -> Enum.map(values, &ElementText.write(&1, level, separators))
    end
  end
end
