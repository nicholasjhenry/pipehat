defmodule Pipehat.Shared.HumanisedTime do
  @moduledoc """
  Writes a date or a time of HL7 in the form that a person reads: `20261215143000` is
  `2026-12-15 14:30`. The result has no more precision than the value, so an hour alone is
  `14h`.
  """

  @timestamp ~r/\A(?<date>\d{4}(?:\d{2}(?:\d{2})?)?)(?<time>(?<=\d{8})\d{2}(?:\d{2}(?:\d{2}(?:\.\d+)?)?)?)?(?<zone>[+-]\d{4})?\z/
  @time ~r/\A(?<date>)(?<time>\d{2}(?:\d{2}(?:\d{2}(?:\.\d+)?)?)?)(?<zone>[+-]\d{4})?\z/

  @doc "Writes a value of a kind. The result is `nil` where the value is not valid."
  @spec format(String.t(), :timestamp | :time) :: String.t() | nil
  def format(text, kind) do
    pattern = if kind == :time, do: @time, else: @timestamp

    with %{"date" => date, "time" => time, "zone" => zone} <- Regex.named_captures(pattern, text),
         {:ok, date} <- format_date(date),
         {:ok, time} <- format_time(time),
         {:ok, zone} <- format_zone(zone) do
      [date, time, zone] |> Enum.reject(&(&1 == "")) |> Enum.join(" ")
    else
      _not_valid -> nil
    end
  end

  defp format_date(""), do: {:ok, ""}

  defp format_date(digits) do
    # A part that is absent is the first one, which is always valid
    <<year::binary-size(4), month::binary-size(2), day::binary-size(2)>> =
      digits <> binary_part("00000101", byte_size(digits), 8 - byte_size(digits))

    with {:ok, _date} <- Date.from_iso8601("#{year}-#{month}-#{day}") do
      length = %{4 => 4, 6 => 7, 8 => 10}[byte_size(digits)]

      {:ok, binary_part("#{year}-#{month}-#{day}", 0, length)}
    end
  end

  defp format_time(""), do: {:ok, ""}

  defp format_time(<<hour::binary-size(2)>>) do
    with {:ok, _time} <- Time.from_iso8601("#{hour}:00:00"), do: {:ok, "#{hour}h"}
  end

  defp format_time(<<hour::binary-size(2), minute::binary-size(2), seconds::binary>>) do
    whole_seconds = if seconds == "", do: "00", else: binary_part(seconds, 0, 2)

    with {:ok, _time} <- Time.from_iso8601("#{hour}:#{minute}:#{whole_seconds}") do
      if seconds in ["", "00"],
        do: {:ok, "#{hour}:#{minute}"},
        else: {:ok, "#{hour}:#{minute}:#{seconds}"}
    end
  end

  defp format_zone(""), do: {:ok, ""}

  # The offsets of the world go up to 14 hours
  defp format_zone(<<sign::binary-size(1), hours::binary-size(2), minutes::binary-size(2)>>) do
    if hours <= "14" and minutes <= "59", do: {:ok, "#{sign}#{hours}:#{minutes}"}, else: :error
  end
end
