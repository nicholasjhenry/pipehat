defmodule Pipehat.Features.CompareMessages.Query do
  @moduledoc """
  Finds the differences between two messages. A segment is compared with the one of
  the same name and number, and a repetition with the one at the same position.
  """

  alias Pipehat.Features.CompareMessages.Difference
  alias Pipehat.Features.CompareMessages.IgnoredFields
  alias Pipehat.Shared.ElementText
  alias Pipehat.Shared.NumberedSegments

  @spec differences(HL7.t(), HL7.t(), IgnoredFields.t()) :: [Difference.t()]
  def differences(left_message, right_message, ignored_fields) do
    left = side(left_message)
    right = side(right_message)

    (left.keys ++ right.keys)
    |> Enum.uniq()
    |> Enum.flat_map(&compare_segments(&1, left.segments[&1], right.segments[&1], {left, right}))
    |> Enum.reject(&ignored?(&1, ignored_fields))
  end

  defp side(message) do
    numbered_segments = NumberedSegments.number(message)

    %{
      separators: ElementText.separators(message),
      keys: for({segment_id, number, _segment} <- numbered_segments, do: {segment_id, number}),
      segments:
        Map.new(numbered_segments, fn {segment_id, number, segment} ->
          {{segment_id, number}, segment}
        end)
    }
  end

  defp compare_segments(key, left_segment, nil, {left, _right}) do
    [difference(segment_path(key), ElementText.write_segment(left_segment, left.separators), nil)]
  end

  defp compare_segments(key, nil, right_segment, {_left, right}) do
    [
      difference(
        segment_path(key),
        nil,
        ElementText.write_segment(right_segment, right.separators)
      )
    ]
  end

  defp compare_segments(key, left_segment, right_segment, {left, right}) do
    left_repetitions = repetitions(left_segment)
    right_repetitions = repetitions(right_segment)
    positions = Map.keys(left_repetitions) ++ Map.keys(right_repetitions)

    for position <- positions |> Enum.uniq() |> Enum.sort(),
        left_repetitions[position] != right_repetitions[position] do
      difference(
        repetition_path(key, position),
        write(left_repetitions[position], left.separators),
        write(right_repetitions[position], right.separators)
      )
    end
  end

  # Each repetition that holds a value, by the position of its field and its own
  defp repetitions(segment) do
    for {field, value} <- segment,
        field > 0,
        {repetition, value} <- by_repetition(value),
        significant_value = drop_empty(value),
        into: %{} do
      {{field, repetition}, significant_value}
    end
  end

  defp by_repetition(repetitions) when is_map(repetitions), do: repetitions
  defp by_repetition(value), do: %{1 => value}

  # `DOE`, `DOE^`, and `DOE&` are the same value. An element that holds nothing is nil.
  defp drop_empty(""), do: nil
  defp drop_empty(text) when is_binary(text), do: text

  defp drop_empty(elements) do
    elements
    |> Enum.map(fn {position, element} -> {position, drop_empty(element)} end)
    |> Enum.reject(fn {_position, element} -> is_nil(element) end)
    |> case do
      [] -> nil
      [{1, text}] when is_binary(text) -> text
      significant_elements -> Map.new(significant_elements)
    end
  end

  defp write(nil, _separators), do: nil
  defp write(value, separators), do: ElementText.write(value, :repetition, separators)

  defp difference(path, left_value, right_value) do
    %Difference{path: HL7.Path.new(path), left_value: left_value, right_value: right_value}
  end

  defp segment_path({segment_id, 1}), do: segment_id
  defp segment_path({segment_id, number}), do: "#{segment_id}[#{number}]"

  defp repetition_path(key, {field, 1}), do: "#{segment_path(key)}-#{field}"
  defp repetition_path(key, {field, number}), do: "#{segment_path(key)}-#{field}[#{number}]"

  defp ignored?(%Difference{path: %HL7.Path{field: nil}}, _ignored_fields), do: false

  defp ignored?(%Difference{path: path}, ignored_fields) do
    IgnoredFields.ignored?(ignored_fields, path.segment, path.field)
  end
end
