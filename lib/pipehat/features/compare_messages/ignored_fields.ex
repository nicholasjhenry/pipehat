defmodule Pipehat.Features.CompareMessages.IgnoredFields do
  @moduledoc """
  The fields that a comparison leaves out. The time of a message and its control
  id are always among them, because they differ between any two messages.
  """

  @enforce_keys [:paths]
  defstruct [:paths]

  @type t :: %__MODULE__{paths: [HL7.Path.t(), ...]}

  @default_paths ["MSH-7", "MSH-10"]

  @doc "The default ignored fields, and the given ones."
  @spec parse([String.t()]) :: {:ok, t()} | {:error, {:not_a_whole_field, String.t()}}
  def parse(texts) do
    case Enum.reject(texts, &(&1 =~ ~r/\A[A-Z][A-Z0-9]{2}-[1-9]\d*\z/)) do
      [] -> {:ok, %__MODULE__{paths: Enum.map(@default_paths ++ texts, &HL7.Path.new/1)}}
      [text | _rest] -> {:error, {:not_a_whole_field, text}}
    end
  end

  @spec ignored?(t(), segment_id :: String.t(), position :: pos_integer()) :: boolean()
  def ignored?(%__MODULE__{paths: paths}, segment_id, position) do
    Enum.any?(paths, &(&1.segment == segment_id and &1.field == position))
  end
end
