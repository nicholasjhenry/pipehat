defmodule Pipehat.Features.MaskMessage.Query do
  @moduledoc "Replaces the PHI values of a message by their fake values."

  alias Pipehat.Features.MaskMessage.FakeValue
  alias Pipehat.Features.MaskMessage.PHIFields

  @spec mask(HL7.t(), masking_key :: String.t()) :: HL7.t()
  def mask(message, masking_key) do
    segments = message |> HL7.get_segments() |> Enum.map(&mask_segment(&1, masking_key))

    HL7.set_segments(message, segments)
  end

  defp mask_segment(%{0 => segment_id} = segment, masking_key) do
    Map.new(segment, fn {position, value} ->
      case PHIFields.components(segment_id, position) do
        none when none == %{} -> {position, value}
        kinds -> {position, mask_field(value, kinds, masking_key)}
      end
    end)
  end

  defp mask_field(repetitions, kinds, masking_key) when is_map(repetitions) do
    Map.new(repetitions, fn {number, repetition} ->
      {number, mask_repetition(repetition, kinds, masking_key)}
    end)
  end

  defp mask_field(value, kinds, masking_key), do: mask_repetition(value, kinds, masking_key)

  defp mask_repetition(components, kinds, masking_key) when is_map(components) do
    Map.new(components, fn {position, component} ->
      {position, mask_component(component, kinds[position], masking_key)}
    end)
  end

  # A repetition with no delimiter holds its first component only
  defp mask_repetition(text, kinds, masking_key), do: mask_component(text, kinds[1], masking_key)

  defp mask_component(component, nil, _masking_key), do: component

  defp mask_component(subcomponents, kind, masking_key) when is_map(subcomponents) do
    Map.new(subcomponents, fn {position, subcomponent} ->
      {position, FakeValue.compute(subcomponent, kind, masking_key)}
    end)
  end

  defp mask_component(text, kind, masking_key), do: FakeValue.compute(text, kind, masking_key)
end
