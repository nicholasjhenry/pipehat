defmodule Pipehat.Shared.MessageReader do
  @moduledoc """
  Reads the messages of a text. `elixir_hl7` parses each one.

  A text can hold several messages, each starting with an MSH segment. Its
  segments can end with a carriage return, a line feed, or both. The framing
  characters of MLLP are dropped.

  A line that belongs to no message is left out, and counted. It can be the rest of a
  value that holds a line feed, a line before the first message, or a segment of a
  batch, which wraps messages. `elixir_hl7` would drop most of these lines without a
  word, and has no path for the others.
  """

  @byte_order_mark <<0xEF, 0xBB, 0xBF>>
  # They wrap the messages of a batch, so they belong to none
  @batch_segment_ids ["FHS", "BHS", "BTS", "FTS"]

  @typedoc "What the reader found in the text beside its messages."
  @type source :: %{left_out_lines: non_neg_integer(), encoding: :utf8 | :latin1}

  @doc """
  Reads the messages of a text, in their order. A text with no message is an error.
  """
  @spec read(binary()) ::
          {:ok, [HL7.t(), ...], source()}
          | {:error, :not_hl7 | {:invalid_message, number :: pos_integer()}}
  def read(text) do
    text = String.replace_prefix(text, @byte_order_mark, "")
    encoding = if String.valid?(text), do: :utf8, else: :latin1

    {lines_before, lines} =
      text
      |> to_utf8(encoding)
      |> String.replace(["\v", <<0x1C>>], "")
      |> String.split(["\r", "\n"], trim: true)
      |> Enum.split_while(&(not String.starts_with?(&1, "MSH")))

    lines
    |> Enum.chunk_while([], &chunk_message/2, &{:cont, Enum.reverse(&1), []})
    |> parse_each([], %{left_out_lines: length(lines_before), encoding: encoding})
  end

  defp chunk_message("MSH" <> _rest = line, []), do: {:cont, [line]}
  defp chunk_message("MSH" <> _rest = line, lines), do: {:cont, Enum.reverse(lines), [line]}
  defp chunk_message(line, lines), do: {:cont, [line | lines]}

  defp parse_each([[]], [], _source), do: {:error, :not_hl7}

  defp parse_each([], messages, source), do: {:ok, Enum.reverse(messages), source}

  defp parse_each([lines | rest], messages, source) do
    {segments, other_lines} = Enum.split_with(lines, &segment?(&1, field_separator(lines)))

    case HL7.new(Enum.map_join(segments, &(&1 <> "\r"))) do
      {:ok, message} ->
        source = Map.update!(source, :left_out_lines, &(&1 + length(other_lines)))

        parse_each(rest, [message | messages], source)

      {:error, _reason} ->
        {:error, {:invalid_message, length(messages) + 1}}
    end
  end

  defp field_separator([<<"MSH", separator::utf8, _rest::binary>> | _lines]), do: separator
  defp field_separator(_lines), do: ?|

  defp segment?(<<segment_id::binary-size(3)>>, _separator), do: segment_id?(segment_id)

  defp segment?(<<segment_id::binary-size(3), separator::utf8, _rest::binary>>, separator),
    do: segment_id?(segment_id)

  defp segment?(_line, _separator), do: false

  defp segment_id?(segment_id) do
    segment_id =~ ~r/\A[A-Z][A-Z0-9]{2}\z/ and segment_id not in @batch_segment_ids
  end

  # A message that is not UTF-8 is most often in Latin-1
  defp to_utf8(text, :utf8), do: text
  defp to_utf8(text, :latin1), do: :unicode.characters_to_binary(text, :latin1)
end
