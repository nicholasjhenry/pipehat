defmodule Pipehat.Features.MaskMessage.FakeValue do
  @moduledoc """
  Computes the fake value of a PHI value from the masking key. The same value and
  key always give the same fake value, and nothing is stored.

  A fake value keeps the form of its PHI value, so two PHI values can have the same
  fake value.
  """

  @type kind :: :text | :family_name | :given_name | :date

  @family_names ~w[
    Abbott Alder Ashby Barlow Beckett Birch Bramley Calder Carrow Coburn Colby Corwin
    Dalton Denby Drummond Eastman Ellery Fairley Fenwick Garrick Gresham Hadley Harlow
    Hollis Ingram Jarvis Keaton Kirby Langley Larkin Marlow Merrick Norwood Oakley
    Pemberton Prescott Quimby Radley Rowan Selby Sheldon Thorne Tilden Underhill Vance
    Wexford Whitby Winslow Yardley York
  ]

  @given_names ~w[
    Addison Arden Ariel Aspen Avery Bailey Blair Blake Cameron Casey Corey Dakota Dana
    Devon Drew Eden Elliot Emery Finley Francis Gray Harper Hayden Indigo Jamie Jordan
    Jules Kendall Lane Leslie Logan Marlowe Morgan Noel Parker Peyton Quinn Reese Remy
    Riley River Robin Rory Sage Sawyer Shiloh Skyler Tatum Taylor Wren
  ]

  @names [family_name: @family_names, given_name: @given_names]

  @separator <<0>>

  # The time that can follow a date
  @time ~r/\A\d{0,6}(\.\d+)?([+-]\d{4})?\z/

  @doc "The names that a fake name is taken from, for each kind of name."
  @spec names() :: [{kind(), [String.t()]}]
  def names, do: @names

  @doc """
  Computes the fake value of a PHI value. A value with no letter and no digit stays.

  The escape character is the one that the message declares. An escape sequence for a
  delimiter or for the layout of a text stays, and one that holds characters is dropped.
  """
  @spec compute(String.t(), kind(), masking_key :: String.t(), escape_character :: String.t()) ::
          String.t()
  def compute(value, kind, masking_key, escape_character \\ "\\") do
    parts = split_value(value, escape_character)

    if Enum.any?(parts, &match?({:text, _text}, &1)) do
      0
      |> Stream.iterate(&(&1 + 1))
      |> Stream.map(&attempt(value, parts, kind, {masking_key, &1}))
      |> Enum.find(&(String.upcase(&1) != String.upcase(value)))
    else
      Enum.map_join(parts, fn {:kept, text} -> text end)
    end
  end

  # The text to replace in a value, and what is kept of it
  defp split_value(value, escape_character) do
    escape = Regex.escape(escape_character)
    sequence = Regex.compile!("#{escape}[^#{escape}]*#{escape}", "u")
    layout = Regex.compile!("\\A#{escape}([FSTREHN]|\\.[a-z]{2}[+-]?\\d*)#{escape}\\z", "u")
    characters = Regex.compile!("\\A#{escape}[XCMZ][^#{escape}]*#{escape}\\z", "u")

    for part <- Regex.split(sequence, value, include_captures: true),
        not (part =~ characters) do
      if part =~ layout or not (part =~ ~r/[\p{L}\p{N}]/u),
        do: {:kept, part},
        else: {:text, part}
    end
  end

  # An attempt that gives the PHI value itself is followed by another one
  defp attempt(value, parts, kind, seed) when kind in [:family_name, :given_name] do
    # An initial stays an initial
    if String.length(value) == 1 do
      replace_characters(value, parts, seed)
    else
      names = @names[kind]
      [number] = numbers(1, value, kind, seed)
      name = Enum.at(names, rem(number, length(names)))

      if value == String.upcase(value), do: String.upcase(name), else: name
    end
  end

  defp attempt(value, parts, :date, seed) do
    case split_date(value) do
      {date, time} ->
        fake_date = date |> fake_date(seed) |> binary_part(0, byte_size(date))

        fake_date <> String.replace(time, ~r/\d/, "0")

      :no_date ->
        replace_characters(value, parts, seed)
    end
  end

  defp attempt(value, parts, :text, seed), do: replace_characters(value, parts, seed)

  # Any other text after the date can hold a name, so the value is then no date
  defp split_date(value) do
    with [date] <- Regex.run(~r/\A\d{4}(?:\d{2}(?:\d{2})?)?/, value),
         time = binary_part(value, byte_size(date), byte_size(value) - byte_size(date)),
         true <- time =~ @time do
      {date, time}
    else
      _no_date -> :no_date
    end
  end

  # Each month has a day 28
  defp fake_date(date, seed) do
    [year, month, day] = numbers(3, date, :date, seed)

    Enum.map_join(
      [{1920 + rem(year, 100), 4}, {1 + rem(month, 12), 2}, {1 + rem(day, 28), 2}],
      fn {number, width} -> number |> Integer.to_string() |> String.pad_leading(width, "0") end
    )
  end

  defp replace_characters(value, parts, seed) do
    characters =
      Enum.flat_map(parts, fn
        {:text, text} -> for character <- String.codepoints(text), do: {:text, character}
        {:kept, text} -> [{:kept, text}]
      end)

    characters
    |> length()
    |> numbers(value, :text, seed)
    |> Enum.zip_with(characters, &replace_character/2)
    |> Enum.join()
  end

  defp replace_character(_number, {:kept, text}), do: text

  defp replace_character(number, {:text, character}) do
    cond do
      character =~ ~r/\p{N}/u -> <<?0 + rem(number, 10)>>
      character =~ ~r/\p{Lu}/u -> <<?A + rem(number, 26)>>
      character =~ ~r/\p{L}/u -> <<?a + rem(number, 26)>>
      # The accent of a letter that is replaced
      character =~ ~r/\p{M}/u -> ""
      true -> character
    end
  end

  # The numbers that the masking key gives for a value. Its case makes no difference.
  defp numbers(count, value, kind, {masking_key, attempt}) do
    prefix = [Atom.to_string(kind), @separator, String.upcase(value), @separator]

    0
    |> Stream.iterate(&(&1 + 1))
    |> Stream.flat_map(fn block ->
      position = [Integer.to_string(attempt), @separator, Integer.to_string(block)]

      for <<number::32 <- :crypto.mac(:hmac, :sha256, masking_key, [prefix, position])>>,
        do: number
    end)
    |> Enum.take(count)
  end
end
