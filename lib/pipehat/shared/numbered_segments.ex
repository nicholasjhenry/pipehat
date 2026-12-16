defmodule Pipehat.Shared.NumberedSegments do
  @moduledoc """
  Numbers the segments of a message among the segments of the same name, so that
  each one has a path: the second OBX is `OBX[2]`.
  """

  @type segment :: %{non_neg_integer() => String.t() | map()}
  @type t :: [{segment_id :: String.t(), number :: pos_integer(), segment()}]

  @spec number(HL7.t()) :: t()
  def number(%HL7{} = message) do
    {numbered_segments, _counts} =
      message
      |> HL7.get_segments()
      |> Enum.map_reduce(%{}, fn %{0 => segment_id} = segment, counts ->
        counts = Map.update(counts, segment_id, 1, &(&1 + 1))

        {{segment_id, counts[segment_id], segment}, counts}
      end)

    numbered_segments
  end
end
