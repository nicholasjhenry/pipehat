defmodule Pipehat.Shared.MessageReader do
  @moduledoc """
  Reads the messages of a text. `elixir_hl7` parses each one.

  A text can hold several messages, each starting with an MSH segment. Its
  segments can end with a carriage return, a line feed, or both. The framing
  characters of MLLP are dropped.
  """

  @byte_order_mark <<0xEF, 0xBB, 0xBF>>

  @doc "Reads the messages of a text, in their order. A text with no message is an error."
  @spec read(binary()) :: {:ok, [HL7.t(), ...]} | {:error, :not_hl7}
  def read(text) do
    text
    |> to_utf8()
    |> String.replace([@byte_order_mark, "\v", <<0x1C>>], "")
    |> String.replace(~r/[\r\n]+/, "\r")
    |> String.trim_leading()
    |> String.split(~r/(?<=\r)(?=MSH)/)
    |> parse_each([])
  end

  defp parse_each([], messages), do: {:ok, Enum.reverse(messages)}

  defp parse_each([text | texts], messages) do
    case HL7.new(text) do
      {:ok, message} -> parse_each(texts, [message | messages])
      {:error, _invalid_message} -> {:error, :not_hl7}
    end
  end

  # A message that is not UTF-8 is most often in Latin-1
  defp to_utf8(text) do
    if String.valid?(text), do: text, else: :unicode.characters_to_binary(text, :latin1)
  end
end
