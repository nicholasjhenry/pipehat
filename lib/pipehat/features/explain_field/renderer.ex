defmodule Pipehat.Features.ExplainField.Renderer do
  @moduledoc "Writes an explanation as text."

  alias Pipehat.Features.ExplainField.Explanation
  alias Pipehat.Shared.Dictionary.DataType
  alias Pipehat.Shared.Dictionary.FieldDefinition

  @label_width 16

  @spec render(Explanation.t()) :: iodata()
  def render(%Explanation{} = explanation) do
    definition = explanation.definition
    segment_definition = explanation.segment_definition

    [
      [explanation.path.path, "  ", definition.name, "\n"],
      line("Segment", [segment_definition.segment_id, "  ", segment_definition.name]),
      line("Version", version(explanation)),
      line("Required", if(definition.required?, do: "yes", else: "no")),
      repetitions(definition),
      line("Maximum length", limit(definition.maximum_length)),
      data_type(explanation),
      components(explanation.data_type)
    ]
  end

  defp data_type(%Explanation{data_type: data_type}) do
    line("Data type", [data_type.code, "  ", data_type.name])
  end

  defp components(%DataType{component_definitions: none}) when none == %{}, do: []

  defp components(%DataType{component_definitions: component_definitions}) do
    definitions = component_definitions |> Map.values() |> Enum.sort_by(& &1.position)
    name_width = definitions |> Enum.map(&String.length(&1.name)) |> Enum.max()

    rows =
      for definition <- definitions do
        position = definition.position |> Integer.to_string() |> String.pad_leading(6)
        name = String.pad_trailing(definition.name, name_width)

        [position, "  ", name, "  ", definition.data_type_code, "\n"]
      end

    ["\n  Components\n", rows]
  end

  defp version(%Explanation{selection: :exact, version: version}), do: version

  defp version(%Explanation{selection: {:nearest, declared_version}, version: version}) do
    [version, " (the nearest to ", declared_version, ", which has no dictionary)"]
  end

  defp version(%Explanation{selection: :default, version: version}) do
    [version, " (the default, because no version number is declared)"]
  end

  defp repetitions(%FieldDefinition{maximum_repetitions: :unlimited}) do
    line("Repetitions", "no limit")
  end

  defp repetitions(%FieldDefinition{maximum_repetitions: maximum}) do
    line("Repetitions", Integer.to_string(maximum))
  end

  defp repetitions(_component_definition), do: []

  defp limit(nil), do: "not given"
  defp limit(maximum_length), do: Integer.to_string(maximum_length)

  defp line(label, value), do: ["  ", String.pad_trailing(label, @label_width), value, "\n"]
end
