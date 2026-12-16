defmodule Pipehat.Shared.MessageReader do
  @moduledoc """
  Reads the messages of a text. `elixir_hl7` parses each one.

  A text can hold several messages, each starting with an MSH segment. Its
  segments can end with a carriage return, a line feed, or both. The framing
  characters of MLLP are dropped, and so are the segments of a batch, which wrap
  messages and belong to none.

  A line that does not start with the name of a segment is left out, and counted. It
  can be the rest of a value that holds a line feed. `elixir_hl7` would drop most of
  these lines without a word, and has no path for the others.
  """

  @byte_order_mark <<0xEF, 0xBB, 0xBF>>
  @batch_segment_ids ["FHS", "BHS", "BTS", "FTS"]

  @doc """
  Reads the messages of a text, in their order, and counts the lines that belong to no
  segment. A text with no message is an error.
  """
  @spec read(binary()) ::
          {:ok, [HL7.t(), ...], left_out_lines :: non_neg_integer()}
          | {:error, :not_hl7 | {:invalid_message, number :: pos_integer()}}
  def read(text) do
    text
    |> String.replace_prefix(@byte_order_mark, "")
    |> to_utf8()
    |> String.replace(["\v", <<0x1C>>], "")
    |> String.split(["\r", "\n"], trim: true)
    |> Enum.reject(&String.starts_with?(&1, @batch_segment_ids))
    |> Enum.drop_while(&(not String.starts_with?(&1, "MSH")))
    |> Enum.chunk_while([], &chunk_message/2, &{:cont, Enum.reverse(&1), []})
    |> parse_each([], 0)
  end

  defp chunk_message("MSH" <> _rest = line, []), do: {:cont, [line]}
  defp chunk_message("MSH" <> _rest = line, lines), do: {:cont, Enum.reverse(lines), [line]}
  defp chunk_message(line, lines), do: {:cont, [line | lines]}

  defp parse_each([[]], [], _left_out), do: {:error, :not_hl7}

  defp parse_each([], messages, left_out), do: {:ok, Enum.reverse(messages), left_out}

  defp parse_each([lines | rest], messages, left_out) do
    {segments, other_lines} = Enum.split_with(lines, &segment?(&1, field_separator(lines)))

    case HL7.new(Enum.map_join(segments, &(&1 <> "\r"))) do
      {:ok, message} ->
        parse_each(rest, [message | messages], left_out + length(other_lines))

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

  defp segment_id?(segment_id), do: segment_id =~ ~r/\A[A-Z][A-Z0-9]{2}\z/

  # A message that is not UTF-8 is most often in Latin-1
  defp to_utf8(text) do
    if String.valid?(text), do: text, else: :unicode.characters_to_binary(text, :latin1)
  end
end
