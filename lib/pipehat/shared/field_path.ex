defmodule Pipehat.Shared.FieldPath do
  @moduledoc """
  Reads the path of a field, a component, or a subcomponent, such as
  `PID-3[2].1`. The path is the one of `elixir_hl7`.
  """

  @doc """
  Reads a path from its text. A path with no segment, with no field, or
  with a position of zero is an error.
  """
  @spec parse(String.t()) :: {:ok, HL7.Path.t()} | {:error, :invalid_path}
  def parse(text) do
    case HL7.Path.new(text) do
      %HL7.Path{segment: segment, field: field} = path
      when is_binary(segment) and is_integer(field) ->
        if 0 in positions(path), do: {:error, :invalid_path}, else: {:ok, path}

      _incomplete_path ->
        {:error, :invalid_path}
    end
  rescue
    # HL7.Path.new/1 raises an error of a different type for each kind of invalid text
    _error -> {:error, :invalid_path}
  end

  defp positions(path) do
    [path.segment_number, path.field, path.repetition, path.component, path.subcomponent]
  end
end
