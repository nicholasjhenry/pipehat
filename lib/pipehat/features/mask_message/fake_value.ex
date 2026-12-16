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

  # HL7 writes a delimiter inside a value as one letter between escape characters
  @escaped_delimiter ~r/\\[FSTRE]\\/

  @doc "The names that a fake name is taken from, for each kind of name."
  @spec names() :: [{kind(), [String.t()]}]
  def names, do: @names

  @doc "Computes the fake value of a PHI value. A value with no letter and no digit stays."
  @spec compute(String.t(), kind(), masking_key :: String.t()) :: String.t()
  def compute(value, kind, masking_key) do
    if String.replace(value, @escaped_delimiter, "") =~ ~r/[\p{L}\p{N}]/u do
      0
      |> Stream.iterate(&(&1 + 1))
      |> Stream.map(&attempt(value, kind, {masking_key, &1}))
      |> Enum.find(&(String.upcase(&1) != String.upcase(value)))
    else
      value
    end
  end

  # An attempt that gives the PHI value itself is followed by another one
  defp attempt(value, kind, seed) when kind in [:family_name, :given_name] do
    # An initial stays an initial
    if String.length(value) == 1 do
      replace_characters(value, :text, seed)
    else
      names = @names[kind]
      [number] = numbers(1, value, kind, seed)
      name = Enum.at(names, rem(number, length(names)))

      if value == String.upcase(value), do: String.upcase(name), else: name
    end
  end

  defp attempt(<<date::binary-size(8), time::binary>> = value, :date, seed) do
    if date =~ ~r/\A\d{8}\z/ do
      fake_date(date, seed) <> String.replace(time, ~r/\d/, "0")
    else
      replace_characters(value, :text, seed)
    end
  end

  defp attempt(value, :date, seed) do
    if value =~ ~r/\A\d{4}(\d{2})?\z/ do
      value |> fake_date(seed) |> binary_part(0, byte_size(value))
    else
      replace_characters(value, :text, seed)
    end
  end

  defp attempt(value, :text, seed), do: replace_characters(value, :text, seed)

  # Each month has a day 28
  defp fake_date(date, seed) do
    [year, month, day] = numbers(3, date, :date, seed)

    Enum.map_join(
      [{1920 + rem(year, 100), 4}, {1 + rem(month, 12), 2}, {1 + rem(day, 28), 2}],
      fn {number, width} -> number |> Integer.to_string() |> String.pad_leading(width, "0") end
    )
  end

  defp replace_characters(value, kind, seed) do
    characters =
      @escaped_delimiter
      |> Regex.split(value, include_captures: true)
      |> Enum.flat_map(fn part ->
        if part =~ @escaped_delimiter, do: [part], else: String.graphemes(part)
      end)

    characters
    |> length()
    |> numbers(value, kind, seed)
    |> Enum.zip_with(characters, &replace_character/2)
    |> Enum.join()
  end

  defp replace_character(number, character) do
    cond do
      character =~ @escaped_delimiter -> character
      character =~ ~r/\A\p{N}/u -> <<?0 + rem(number, 10)>>
      character =~ ~r/\A\p{Lu}/u -> <<?A + rem(number, 26)>>
      character =~ ~r/\A\p{L}/u -> <<?a + rem(number, 26)>>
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
