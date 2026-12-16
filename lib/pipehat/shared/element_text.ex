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
    join(components, 1, separators.component, &write(&1, :component, separators))
  end

  def write(subcomponents, :component, separators) do
    join(subcomponents, 1, separators.subcomponent, &write(&1, :component, separators))
  end

  @doc "Tells whether a value holds nothing but delimiters. The HL7 null is not empty."
  @spec empty?(String.t() | map() | nil) :: boolean()
  def empty?(nil), do: true
  def empty?(text) when is_binary(text), do: text == ""
  def empty?(elements), do: Enum.all?(elements, fn {_position, element} -> empty?(element) end)

  @doc "The first component of a value, or the first subcomponent of that."
  @spec first_part(String.t() | map() | nil) :: String.t() | nil
  def first_part(elements) when is_map(elements), do: first_part(elements[1])
  def first_part(text_or_nil), do: text_or_nil

  @doc "Writes a segment, without the character that ends it."
  @spec write_segment(map(), Separators.t()) :: String.t()
  def write_segment(%{0 => "MSH"} = segment, separators) do
    # MSH-1 is the delimiter itself, which the join writes
    {_field_separator, fields} = Map.pop(segment, 1)

    "MSH" <>
      separators.field <>
      join(fields, 2, separators.field, &write_field(&1, separators))
  end

  def write_segment(segment, separators) do
    join(segment, 0, separators.field, &write_field(&1, separators))
  end

  defp write_field(repetitions, separators) when is_map(repetitions) do
    join(repetitions, 1, separators.field_repeat, &write(&1, :repetition, separators))
  end

  defp write_field(value, separators), do: write(value, :repetition, separators)

  defp join(elements, first_position, delimiter, write) do
    last_position = elements |> Map.keys() |> Enum.max()

    Enum.map_join(first_position..last_position, delimiter, &write.(elements[&1]))
  end
end
