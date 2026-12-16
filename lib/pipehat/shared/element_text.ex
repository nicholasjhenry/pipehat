defmodule Pipehat.Shared.ElementText do
  @moduledoc """
  Writes a part of a message back as text, with the delimiters that the message
  declares.
  """

  alias HL7.Separators

  @type level :: :repetition | :component

  @doc "The delimiters that a message declares in MSH-1 and MSH-2."
  @spec separators(HL7.t()) :: Separators.t()
  def separators(%HL7{} = message) do
    Separators.new(
      HL7.get(message, HL7.Path.new("MSH-1")),
      HL7.get(message, HL7.Path.new("MSH-2"))
    )
  end

  @doc """
  Writes a value of `elixir_hl7`, which is text or a map by position. The level
  tells whether the positions are components or subcomponents.
  """
  @spec write(String.t() | map() | nil, level(), Separators.t()) :: String.t()
  def write(nil, _level, _separators), do: ""
  def write(text, _level, _separators) when is_binary(text), do: text

  def write(components, :repetition, separators) do
    join(components, separators.component, &write(&1, :component, separators))
  end

  def write(subcomponents, :component, separators) do
    join(subcomponents, separators.subcomponent, &write(&1, :component, separators))
  end

  defp join(elements, delimiter, write) do
    last_position = elements |> Map.keys() |> Enum.max()

    Enum.map_join(1..last_position, delimiter, &write.(elements[&1]))
  end
end
