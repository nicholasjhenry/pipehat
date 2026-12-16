defmodule Pipehat.Features.ViewMessage.Renderer do
  @moduledoc "Writes a labelled view as text for a terminal."

  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.TerminalText

  @position_width 6

  @spec render(LabelledView.t()) :: iodata()
  def render(view) do
    name_width = name_width(view.segments)

    Enum.map(view.segments, &segment(&1, name_width))
  end

  defp segment(segment, name_width) do
    heading = Enum.reject([segment.path.path, segment.name], &is_nil/1)

    [
      [Enum.intersperse(heading, "  "), "\n"],
      Enum.map(segment.fields, &field(&1, name_width))
    ]
  end

  defp field(field, name_width) do
    line = [
      String.pad_leading(Integer.to_string(field.path.field), @position_width),
      String.pad_trailing(repetition(field.path), 5),
      String.pad_trailing(LabelledField.name(field) || "", name_width),
      "  ",
      value(field.value)
    ]

    [line |> IO.iodata_to_binary() |> String.trim_trailing(), "\n"]
  end

  defp repetition(%HL7.Path{repetition: 1}), do: ""
  defp repetition(%HL7.Path{repetition: repetition}), do: "[#{repetition}]"

  defp value(:empty), do: ""
  defp value(present_field), do: TerminalText.printable(present_field.text)

  defp name_width(segments) do
    for(
      segment <- segments,
      field <- segment.fields,
      name = LabelledField.name(field),
      do: String.length(name)
    )
    |> Enum.max(&>=/2, fn -> 0 end)
  end
end
