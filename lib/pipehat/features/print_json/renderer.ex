defmodule Pipehat.Features.PrintJSON.Renderer do
  @moduledoc "Writes a labelled view as a JSON object on one line."

  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField

  @doc "Writes a view. The empty fields are left out, unless all fields are asked for."
  @spec render(LabelledView.t(), all_fields? :: boolean()) :: iodata()
  def render(view, all_fields?) do
    view = if all_fields?, do: view, else: LabelledView.hide_empty_fields(view)

    object = %{
      header: Map.from_struct(view.header),
      dictionary_version: view.version,
      segments: Enum.map(view.segments, &segment/1)
    }

    [JSON.encode_to_iodata!(object), "\n"]
  end

  defp segment(segment) do
    %{path: segment.path.path, name: segment.name, fields: Enum.map(segment.fields, &field/1)}
  end

  defp field(%LabelledField{value: :empty} = field) do
    %{
      path: field.path.path,
      name: LabelledField.name(field),
      value: nil,
      components: nil,
      description: nil
    }
  end

  defp field(%LabelledField{value: value} = field) do
    %{
      path: field.path.path,
      name: LabelledField.name(field),
      value: value.text,
      components: value.element |> parts() |> List.wrap(),
      description: value.description
    }
  end

  # An element is text, or a map by position whose missing positions are absent parts
  defp parts(elements) when is_map(elements) do
    last_position = elements |> Map.keys() |> Enum.max()

    Enum.map(1..last_position, &parts(elements[&1]))
  end

  defp parts(""), do: nil
  defp parts(text_or_nil), do: text_or_nil
end
