defmodule Pipehat.Shared.TerminalText do
  @moduledoc """
  Makes the text of a message safe to print. A control character in a message could
  otherwise clear the terminal, or write over what is on it.
  """

  @replacement_character "�"

  @spec printable(String.t()) :: String.t()
  def printable(text), do: String.replace(text, ~r/[\p{Cc}\p{Cf}]/u, @replacement_character)
end
