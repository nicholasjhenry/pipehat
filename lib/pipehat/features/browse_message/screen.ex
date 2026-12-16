defmodule Pipehat.Features.BrowseMessage.Screen do
  @moduledoc """
  Computes the lines of the browser for a size of the terminal: the message, the
  segments beside the field under the cursor, the raw line, and the keys.
  """

  alias Pipehat.Features.BrowseMessage.Browser
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.LabelledView.PresentField
  alias Pipehat.Shared.TerminalText

  @segment_column_width 16
  # The message, two rules, the raw line, its marker, and the keys
  @fixed_height 6

  @spec lines(Browser.t(), width :: pos_integer(), height :: pos_integer()) :: [String.t()]
  def lines(browser, width, height) do
    panel_height = max(height - @fixed_height, 1)
    rule = String.duplicate("─", width)

    lines =
      [title(browser)] ++
        panels(browser, width, panel_height) ++
        [rule, raw_line(browser), "", rule, keys(browser)]

    lines |> Enum.take(height) |> Enum.map(&fit(&1, width))
  end

  defp title(%Browser{view: view} = browser) do
    type = Enum.reject([view.header.message_type, view.header.description], &is_nil/1)

    count =
      if browser.message_count > 1, do: ["message 1 of #{browser.message_count}"], else: []

    TerminalText.printable(Enum.join([Enum.join(type, "  ") | count], "   "))
  end

  defp panels(browser, width, height) do
    segments = segment_lines(browser, height)
    field = field_lines(browser, width - @segment_column_width)

    for row <- 0..(height - 1) do
      segment = Enum.at(segments, row, "")

      TerminalText.pad(segment, @segment_column_width) <> Enum.at(field, row, "")
    end
  end

  # The lines that surround the cursor, where there are more segments than lines
  defp segment_lines(browser, height) do
    current_segment = Browser.current_segment(browser)
    current_index = Enum.find_index(browser.view.segments, &(&1 == current_segment))
    last_start = max(length(browser.view.segments) - height, 0)
    start = (current_index - div(height, 2)) |> max(0) |> min(last_start)

    for segment <- Enum.slice(browser.view.segments, start, height) do
      mark = if segment == current_segment, do: "▸", else: " "

      " #{mark} #{segment.path.path}"
    end
  end

  defp field_lines(browser, width) do
    case Browser.current_field(browser) do
      nil ->
        segment = Browser.current_segment(browser)

        [heading([segment.path.path, segment.name]), "", "This segment holds no value."]

      field ->
        [heading([field.path.path, LabelledField.name(field), data_type_code(field)]), ""] ++
          value_lines(field.value, width)
    end
  end

  defp heading(parts), do: parts |> Enum.reject(&is_nil/1) |> Enum.join(" · ")

  defp data_type_code(%LabelledField{definition: nil}), do: nil
  defp data_type_code(%LabelledField{definition: definition}), do: definition.data_type_code

  defp value_lines(:empty, _width), do: ["(empty)"]

  defp value_lines(%PresentField{} = value, width) do
    description = if value.description, do: ["(#{value.description})"], else: []

    TerminalText.wrap(TerminalText.printable(value.text), width) ++ description
  end

  defp raw_line(browser), do: TerminalText.printable(Browser.current_segment(browser).raw_line)

  defp keys(browser), do: "#{browser.cursor.path}   ←→ field   ↑↓ segment   q quit"

  defp fit(line, width), do: TerminalText.truncate(line, width)
end
