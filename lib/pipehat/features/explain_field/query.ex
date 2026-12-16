defmodule Pipehat.Features.ExplainField.Query do
  @moduledoc "Finds what a dictionary says about the element at a path."

  alias Pipehat.Features.ExplainField.Explanation
  alias Pipehat.Shared.Dictionary

  @spec explain({Dictionary.selection(), Dictionary.t()}, HL7.Path.t()) ::
          {:ok, Explanation.t()} | {:error, {:not_defined, HL7.Path.t(), version :: String.t()}}
  def explain({selection, dictionary}, path) do
    case Dictionary.fetch_definition(dictionary, path) do
      {:ok, definition} ->
        {:ok,
         %Explanation{
           path: path,
           version: dictionary.version,
           selection: selection,
           segment_definition: Map.fetch!(dictionary.segment_definitions, path.segment),
           definition: definition,
           data_type: Map.fetch!(dictionary.data_types, definition.data_type_code),
           table: dictionary.tables[definition.table_number]
         }}

      :error ->
        {:error, {:not_defined, path, dictionary.version}}
    end
  end
end
