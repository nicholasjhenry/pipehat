defmodule Pipehat.Features.BrowseMessage.RawLine do
  @moduledoc """
  Draws the raw line of the current segment, with marks under the text of the cursor.

  Each delimiter in the line is a real one, because a delimiter inside a value is written
  as an escape sequence.
  """

  alias Pipehat.Features.BrowseMessage.Browser
  alias Pipehat.Shared.TerminalText

  @mark "▔"
  # The most columns that stay visible before the text, where the line starts later
  @context_width 10

  @doc "The part of the raw line that holds the cursor, and the line of marks under it."
  @spec lines(Browser.t(), width :: pos_integer()) :: [String.t(), ...]
  def lines(browser, width) do
    raw_line = Browser.current_segment(browser).raw_line
    {before, text} = split(raw_line, browser.cursor, browser.view.separators)

    start = TerminalText.width(TerminalText.printable(before))
    # An empty field takes one mark
    text_width = max(TerminalText.width(TerminalText.printable(text)), 1)
    context_width = min(@context_width, div(width, 2))
    hidden_width = if start + text_width > width, do: max(start - context_width, 0), else: 0
    visible_start = start - hidden_width

    [
      raw_line |> TerminalText.printable() |> TerminalText.drop(hidden_width),
      String.duplicate(" ", visible_start) <>
        String.duplicate(@mark, min(text_width, width - visible_start))
    ]
  end

  # The text of the line before the cursor, and the text of the cursor
  defp split(_raw_line, %HL7.Path{field: nil, segment: segment_id}, _separators),
    do: {"", segment_id}

  # MSH-1 is the delimiter after the segment id, so MSH-2 is the first text between two
  defp split("MSH" <> _fields, %HL7.Path{field: 1}, separators), do: {"MSH", separators.field}

  defp split("MSH" <> _fields = raw_line, %HL7.Path{field: 2}, separators),
    do: part(raw_line, separators.field, 1)

  defp split("MSH" <> _fields = raw_line, cursor, separators),
    do: split_repetition(raw_line, cursor.field - 1, cursor.repetition, separators)

  defp split(raw_line, cursor, separators),
    do: split_repetition(raw_line, cursor.field, cursor.repetition, separators)

  defp split_repetition(raw_line, index, repetition, separators) do
    {before_field, field} = part(raw_line, separators.field, index)
    {before_repetition, text} = part(field, separators.field_repeat, repetition - 1)

    {before_field <> before_repetition, text}
  end

  # The part at an index, and all that comes before it
  defp part(text, delimiter, index) do
    case text |> String.split(delimiter) |> Enum.split(index) do
      {[], [first | _following]} -> {"", first}
      {previous, [part | _following]} -> {Enum.join(previous, delimiter) <> delimiter, part}
      {_all_parts, []} -> {text, ""}
    end
  end
end
