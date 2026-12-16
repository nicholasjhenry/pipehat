defmodule Pipehat.Shared.CodedField do
  @moduledoc "Finds the table that the code in a field comes from."

  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.Dictionary.Table
  alias Pipehat.Shared.ElementText

  # From version 2.6 on, the dictionary gives some fields of these data types the table of
  # a later component, such as the type of a name
  @uncoded_data_types ["XPN", "XON", "CX"]

  @doc """
  The table of the code in a value. The table belongs to the field, or to its first
  component where the value holds that component only. A field with no table, or with one
  that the dictionary holds no values for, is an error.
  """
  @spec fetch_table(String.t() | map(), FieldDefinition.t(), Dictionary.t()) ::
          {:ok, Table.t()} | :error
  def fetch_table(element, definition, dictionary) do
    Map.fetch(dictionary.tables, table_number(element, definition, dictionary))
  end

  defp table_number(_element, %FieldDefinition{data_type_code: data_type_code}, _dictionary)
       when data_type_code in @uncoded_data_types,
       do: nil

  defp table_number(element, %FieldDefinition{table_number: nil} = definition, dictionary) do
    first_component = dictionary.data_types[definition.data_type_code].component_definitions[1]

    if first_component && only_first_component?(element), do: first_component.table_number
  end

  defp table_number(_element, definition, _dictionary), do: definition.table_number

  defp only_first_component?(text) when is_binary(text), do: true

  defp only_first_component?(components) do
    components |> Map.delete(1) |> ElementText.empty?()
  end
end
