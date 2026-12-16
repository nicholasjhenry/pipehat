defmodule Pipehat.Features.ViewMessage.Renderer do
  @moduledoc "Writes a labelled view as text for a terminal."

  alias Pipehat.Shared.ConformanceIssue
  alias Pipehat.Shared.HumanisedTime
  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.LabelledView.PresentField
  alias Pipehat.Shared.TerminalText

  @position_width 6
  @repetition_width 3

  @doc "Writes a view. The empty fields are left out, unless all fields are asked for."
  @spec render(LabelledView.t(), all_fields? :: boolean()) :: iodata()
  def render(view, all_fields?) do
    view = if all_fields?, do: view, else: LabelledView.hide_empty_fields(view)
    name_width = name_width(view.segments)

    [header(view), "\n", Enum.map(view.segments, &segment(&1, name_width))]
  end

  defp header(%LabelledView{header: header} = view) do
    type = join([header.message_type, header.description], "  ")

    details =
      join([version(view), applications(header), time(header), header.control_id], " · ")

    [TerminalText.printable("#{type}   #{details}"), "\n"]
  end

  defp version(%LabelledView{selection: :exact, version: version}), do: "v#{version}"

  defp version(%LabelledView{selection: {:nearest, declared_version}, version: version}) do
    "v#{declared_version}, with the names of v#{version}"
  end

  defp version(%LabelledView{selection: :default, header: header, version: version}) do
    "#{header.version || "no version"}, with the names of v#{version}"
  end

  defp time(%{time: nil}), do: nil
  defp time(%{time: time}), do: HumanisedTime.format(time, :timestamp) || time

  defp applications(%{sending_application: nil, receiving_application: nil}), do: nil

  defp applications(header) do
    "#{header.sending_application || "?"} → #{header.receiving_application || "?"}"
  end

  defp join(texts, separator), do: texts |> Enum.reject(&is_nil/1) |> Enum.join(separator)

  defp segment(segment, name_width) do
    [
      [join([segment.path.path, segment.name], "  "), "\n"],
      Enum.map(segment.fields, &field(&1, name_width))
    ]
  end

  defp field(field, name_width) do
    line = [
      String.pad_leading(Integer.to_string(field.path.field), @position_width),
      String.pad_trailing(repetition(field.path), @repetition_width),
      "  ",
      String.pad_trailing(LabelledField.name(field) || "", name_width),
      "  ",
      value(field.value)
    ]

    [line |> IO.iodata_to_binary() |> String.trim_trailing(), "\n", issues(field)]
  end

  # An issue starts under the name of its field
  defp issues(field) do
    indent = String.duplicate(" ", @position_width + @repetition_width + 2)

    for issue <- field.issues, do: [indent, ConformanceIssue.line(issue), "\n"]
  end

  defp repetition(%HL7.Path{repetition: 1}), do: ""
  defp repetition(%HL7.Path{repetition: repetition}), do: "[#{repetition}]"

  defp value(:empty), do: ""

  defp value(%PresentField{description: nil, text: text}), do: TerminalText.printable(text)

  defp value(%PresentField{description: description, text: text}) do
    [TerminalText.printable(text), "  (", description, ")"]
  end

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
