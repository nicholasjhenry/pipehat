defmodule Pipehat.Features.MaskMessage.Query do
  @moduledoc "Replaces the PHI values of a message by their fake values."

  alias Pipehat.Features.MaskMessage.FakeValue
  alias Pipehat.Features.MaskMessage.PHIFields
  alias Pipehat.Shared.ElementText

  @spec mask(HL7.t(), masking_key :: String.t()) :: HL7.t()
  def mask(message, masking_key) do
    escape_character = ElementText.separators(message).escape_char
    fake_value = &FakeValue.compute(&1, &2, masking_key, escape_character)
    segments = message |> HL7.get_segments() |> Enum.map(&mask_segment(&1, fake_value))

    HL7.set_segments(message, segments)
  end

  defp mask_segment(%{0 => segment_id} = segment, fake_value) do
    Map.new(segment, fn {position, value} ->
      case PHIFields.fetch_form(segment_id, position) do
        {:ok, form} -> {position, mask_field(value, form, fake_value)}
        :error -> {position, value}
      end
    end)
  end

  defp mask_field(repetitions, form, fake_value) when is_map(repetitions) do
    Map.new(repetitions, fn {number, repetition} ->
      {number, mask_repetition(repetition, form, fake_value)}
    end)
  end

  defp mask_field(value, form, fake_value), do: mask_repetition(value, form, fake_value)

  defp mask_repetition(components, form, fake_value) when is_map(components) do
    Map.new(components, fn {position, component} ->
      {position, mask_component(component, PHIFields.component_kind(form, position), fake_value)}
    end)
  end

  # A repetition with no delimiter holds its first component only
  defp mask_repetition(text, form, fake_value) do
    mask_component(text, PHIFields.component_kind(form, 1), fake_value)
  end

  defp mask_component(component, :kept, _fake_value), do: component

  defp mask_component(subcomponents, kind, fake_value) when is_map(subcomponents) do
    Map.new(subcomponents, fn {position, subcomponent} ->
      {position, fake_value.(subcomponent, kind)}
    end)
  end

  defp mask_component(text, kind, fake_value), do: fake_value.(text, kind)
end
