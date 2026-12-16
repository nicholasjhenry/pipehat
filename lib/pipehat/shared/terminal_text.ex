defmodule Pipehat.Shared.TerminalText do
  @moduledoc """
  Makes the text of a message safe to print, and fits it in columns. A control character
  in a message could otherwise clear the terminal, or write over what is on it.

  A width counts the columns of the terminal. Some characters take two.
  """

  alias BackBreeze.Utils

  @replacement_character "�"

  @spec printable(String.t()) :: String.t()
  def printable(text), do: String.replace(text, ~r/[\p{Cc}\p{Cf}]/u, @replacement_character)

  @spec width(String.t()) :: non_neg_integer()
  def width(text), do: Utils.string_length(text)

  @doc "Adds spaces at the end of a text, up to a width."
  @spec pad(String.t(), non_neg_integer()) :: String.t()
  def pad(text, width),
    do: text <> String.duplicate(" ", max(width - width(text), 0))

  @doc "Cuts a text to a width."
  @spec truncate(String.t(), pos_integer()) :: String.t()
  def truncate(text, width), do: text |> String.slice(0, width) |> wrap(width) |> hd()

  @doc "Leaves out the first columns of a text. A character that is cut in two becomes a space."
  @spec drop(String.t(), non_neg_integer()) :: String.t()
  def drop(text, 0), do: text

  def drop(text, width) do
    {character, rest} = String.next_grapheme(text) || {"", ""}
    character_width = width(character)

    cond do
      character == "" -> ""
      character_width > width -> String.duplicate(" ", character_width - width) <> rest
      true -> drop(rest, width - character_width)
    end
  end

  @doc "Breaks a text into lines of a width, wherever the width is reached."
  @spec wrap(String.t(), pos_integer()) :: [String.t(), ...]
  def wrap(text, width) do
    text
    |> String.graphemes()
    |> Enum.chunk_while(
      {[], 0},
      fn character, {line, length} ->
        character_width = width(character)

        if length + character_width > width and line != [],
          do: {:cont, join_reversed(line), {[character], character_width}},
          else: {:cont, {[character | line], length + character_width}}
      end,
      fn {line, _length} -> {:cont, join_reversed(line), nil} end
    )
  end

  defp join_reversed(characters), do: characters |> Enum.reverse() |> Enum.join()
end
