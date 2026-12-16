defmodule Pipehat.Features.PrintJSON.Renderer do
  @moduledoc "Writes a labelled view as a JSON object on one line."

  alias Pipehat.Shared.ElementText
  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField

  @invisible_characters ~r/[\x{7F}-\x{9F}\x{AD}\x{200B}-\x{200F}\x{2028}-\x{202E}\x{2060}-\x{206F}\x{FEFF}]/u

  @doc "Writes a view. The empty fields are left out, unless all fields are asked for."
  @spec render(LabelledView.t(), all_fields? :: boolean()) :: iodata()
  def render(view, all_fields?) do
    view = if all_fields?, do: view, else: LabelledView.hide_empty_fields(view)

    object = %{
      header: Map.from_struct(view.header),
      dictionary_version: view.version,
      segments: Enum.map(view.segments, &segment/1)
    }

    [object |> JSON.encode!() |> escape_invisible_characters(), "\n"]
  end

  # JSON lets these characters stand as they are, and a terminal can obey them
  defp escape_invisible_characters(json) do
    String.replace(json, @invisible_characters, fn <<character::utf8>> ->
      "\\u" <> (character |> Integer.to_string(16) |> String.pad_leading(4, "0"))
    end)
  end

  defp segment(segment) do
    %{path: segment.path.path, name: segment.name, fields: Enum.map(segment.fields, &field/1)}
  end

  defp field(%LabelledField{value: :empty} = field) do
    %{
      path: field.path.path,
      name: LabelledField.name(field),
      value: nil,
      components: [],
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
    if not ElementText.empty?(elements) do
      last_position = elements |> Map.keys() |> Enum.max()

      Enum.map(1..last_position, &parts(elements[&1]))
    end
  end

  defp parts(""), do: nil
  defp parts(text_or_nil), do: text_or_nil
end
