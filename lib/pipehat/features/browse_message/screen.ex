defmodule Pipehat.Features.BrowseMessage.Screen do
  @moduledoc """
  Computes the lines of the browser for a size of the terminal: the message, the
  segments beside the field under the cursor, the raw line, and the keys.
  """

  alias Pipehat.Features.BrowseMessage.Browser
  alias Pipehat.Features.BrowseMessage.RawLine
  alias Pipehat.Shared.ConformanceIssue
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.LabelledView.PresentField
  alias Pipehat.Shared.TerminalText

  @segment_column_width 16
  # The message, two rules, the raw line, its marker, and the keys
  @fixed_height 6

  @search_keys "   Enter find   Esc cancel"
  @minimum_term_width 10

  @spec lines(Browser.t(), width :: pos_integer(), height :: pos_integer()) :: [String.t()]
  def lines(browser, width, height) do
    panel_height = max(height - @fixed_height, 1)
    rule = String.duplicate("─", width)

    lines =
      [title(browser)] ++
        panels(browser, width, panel_height) ++
        [rule] ++ RawLine.lines(browser, width) ++ [rule, keys(browser, width)]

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
    field = browser |> field_lines(width - @segment_column_width) |> limit(height)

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
        [heading([field.path.path, LabelledField.name(field), field.data_type_code])] ++
          issue_lines(field, width) ++
          [""] ++ content_lines(field, Browser.current_components(browser), width)
    end
  end

  defp content_lines(field, [], width), do: value_lines(field.value, width)

  defp content_lines(field, components, _width) do
    description = description_lines(field.value)

    component_lines(components) ++ if(description == [], do: [], else: ["" | description])
  end

  defp component_lines(components) do
    positions = for {position, _name, _text} <- components, do: ".#{position}"
    names = for {_position, name, _text} <- components, do: name || ""
    position_width = positions |> Enum.map(&String.length/1) |> Enum.max()
    name_width = names |> Enum.map(&String.length/1) |> Enum.max()

    for {position, name, {_, _, text}} <- Enum.zip([positions, names, components]) do
      String.pad_trailing(position, position_width) <>
        "  " <> String.pad_trailing(name, name_width) <> "    " <> TerminalText.printable(text)
    end
  end

  # The issues come before the value, because a long value can fill the panel
  defp issue_lines(field, width),
    do: Enum.flat_map(field.issues, &(&1 |> ConformanceIssue.line() |> TerminalText.wrap(width)))

  defp limit(lines, height) do
    if length(lines) > height, do: Enum.take(lines, height - 1) ++ ["… more"], else: lines
  end

  # The data type of an observation is text of the message
  defp heading(parts) do
    parts |> Enum.reject(&is_nil/1) |> Enum.join(" · ") |> TerminalText.printable()
  end

  defp value_lines(:empty, _width), do: ["(empty)"]

  defp value_lines(%PresentField{} = value, width) do
    TerminalText.wrap(TerminalText.printable(value.text), width) ++ description_lines(value)
  end

  defp description_lines(%PresentField{description: description}) when is_binary(description),
    do: ["(#{description})"]

  defp description_lines(_value), do: []

  # The end of a long term stays visible, where the user types
  defp keys(%Browser{state: {:searching, term}}, width) do
    term = TerminalText.printable(term)
    term_width = max(width - TerminalText.width("/" <> @search_keys), @minimum_term_width)
    hidden_width = max(TerminalText.width(term) - term_width, 0)

    "/" <> TerminalText.drop(term, hidden_width) <> @search_keys
  end

  defp keys(%Browser{notice: nil} = browser, _width) do
    "#{browser.cursor.path}   ←→ field   ↑↓ segment   / search   n next   y copy path   q quit"
  end

  defp keys(browser, _width),
    do: TerminalText.printable("#{browser.cursor.path}   #{browser.notice}")

  defp fit(line, width), do: TerminalText.truncate(line, width)
end
