defmodule Pipehat.Shared.LabelledView.Description do
  @moduledoc "Finds what the value of a field means."

  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.ElementText

  @doc "The description of the code in a value, or `nil`."
  @spec describe(String.t() | map(), FieldDefinition.t() | nil, Dictionary.t()) ::
          String.t() | nil
  def describe(_element, nil, _dictionary), do: nil

  def describe(element, definition, dictionary) do
    with number when is_integer(number) <- table_number(element, definition, dictionary),
         {:ok, table} <- Map.fetch(dictionary.tables, number) do
      table.coded_values[ElementText.first_part(element)]
    else
      _no_table -> nil
    end
  end

  # The table can belong to the first component, which is then the whole value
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
