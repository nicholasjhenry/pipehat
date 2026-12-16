defmodule Pipehat.Shared.LabelledView.Description do
  @moduledoc "Finds what the value of a field means."

  alias Pipehat.Shared.CodedField
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.ElementText
  alias Pipehat.Shared.HumanisedTime

  @time_kinds %{"DT" => :timestamp, "TS" => :timestamp, "DTM" => :timestamp, "TM" => :time}

  @doc """
  The description of the code or the time in a value, or `nil`. The data type is the one
  of the value, which a segment can declare itself.
  """
  @spec describe(String.t() | map(), FieldDefinition.t() | nil, String.t() | nil, Dictionary.t()) ::
          String.t() | nil
  def describe(_element, nil, _data_type_code, _dictionary), do: nil

  def describe(element, _definition, data_type_code, _dictionary)
      when is_map_key(@time_kinds, data_type_code) do
    if text = ElementText.first_part(element),
      do: HumanisedTime.format(text, @time_kinds[data_type_code])
  end

  def describe(element, definition, _data_type_code, dictionary) do
    case CodedField.fetch_table(element, definition, dictionary) do
      {:ok, table} -> table.coded_values[ElementText.first_part(element)]
      :error -> nil
    end
  end
end
