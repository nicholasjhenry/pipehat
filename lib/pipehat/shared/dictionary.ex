defmodule Pipehat.Shared.Dictionary do
  @moduledoc """
  The dictionary of one HL7 version: what the version says about each segment,
  field, component, and coded value.
  """

  alias Pipehat.Shared.Dictionary.ComponentDefinition
  alias Pipehat.Shared.Dictionary.Data
  alias Pipehat.Shared.Dictionary.DataType
  alias Pipehat.Shared.Dictionary.FieldDefinition
  alias Pipehat.Shared.Dictionary.SegmentDefinition
  alias Pipehat.Shared.Dictionary.Table

  @default_version "2.5.1"

  @enforce_keys [:version, :segment_definitions, :data_types, :message_descriptions, :tables]
  defstruct [:version, :segment_definitions, :data_types, :message_descriptions, :tables]

  @type t :: %__MODULE__{
          version: String.t(),
          segment_definitions: %{String.t() => SegmentDefinition.t()},
          data_types: %{String.t() => DataType.t()},
          message_descriptions: %{String.t() => String.t()},
          tables: %{pos_integer() => Table.t()}
        }

  @typedoc """
  How a dictionary was selected: for the declared version, for the known version
  nearest to the declared one, or by default where no version number is declared.
  """
  @type selection :: :exact | {:nearest, declared_version :: String.t()} | :default

  @doc "Selects the dictionary for the version that a message declares."
  @spec select(HL7.t()) :: {selection(), t()}
  def select(%HL7{} = message) do
    message |> HL7.get(HL7.Path.new("MSH-12!")) |> select_version()
  end

  @doc "Selects the dictionary for a declared version, which can be `nil`."
  @spec select_version(String.t() | nil) :: {selection(), t()}
  def select_version(declared_version) do
    case parse_version(declared_version) do
      {:ok, parsed_version} -> select_nearest(declared_version, parsed_version)
      :error -> {:default, fetch_or_build(@default_version)}
    end
  end

  @doc """
  Finds the definition of the element at a path: a field, or a component by the
  data type of the element that holds it.
  """
  @spec fetch_definition(t(), HL7.Path.t()) ::
          {:ok, FieldDefinition.t() | ComponentDefinition.t()} | :error
  def fetch_definition(%__MODULE__{} = dictionary, %HL7.Path{} = path) do
    with {:ok, segment_definition} <- Map.fetch(dictionary.segment_definitions, path.segment),
         {:ok, field_definition} <- Map.fetch(segment_definition.field_definitions, path.field),
         {:ok, definition} <- fetch_component(dictionary, field_definition, path.component) do
      fetch_component(dictionary, definition, path.subcomponent)
    end
  end

  defp fetch_component(_dictionary, definition, nil), do: {:ok, definition}

  defp fetch_component(dictionary, definition, position) do
    with {:ok, data_type} <- Map.fetch(dictionary.data_types, definition.data_type_code) do
      Map.fetch(data_type.component_definitions, position)
    end
  end

  defp select_nearest(declared_version, parsed_version) do
    if declared_version in Data.versions() do
      {:exact, fetch_or_build(declared_version)}
    else
      {{:nearest, declared_version}, parsed_version |> nearest_version() |> fetch_or_build()}
    end
  end

  defp nearest_version(parsed_version) do
    Data.versions()
    |> Enum.filter(fn version -> parse_version(version) <= {:ok, parsed_version} end)
    |> List.last(hd(Data.versions()))
  end

  # A list of integers compares as a version does: [2, 5] < [2, 5, 1] < [2, 6]
  defp parse_version(version) when is_binary(version) do
    if version =~ ~r/\A\d+(\.\d+)*\z/ do
      {:ok, version |> String.split(".") |> Enum.map(&String.to_integer/1)}
    else
      :error
    end
  end

  defp parse_version(_absent), do: :error

  # A file can hold thousands of messages of one version
  defp fetch_or_build(version) do
    key = {__MODULE__, version}

    with nil <- :persistent_term.get(key, nil) do
      dictionary = build(version)
      :persistent_term.put(key, dictionary)
      dictionary
    end
  end

  defp build(version) do
    definitions = Data.definitions(version)

    %__MODULE__{
      version: version,
      segment_definitions: Map.new(definitions["segments"], &build_segment_definition/1),
      data_types: Map.new(definitions["data_types"], &build_data_type/1),
      message_descriptions: definitions["messages"],
      tables: Map.new(Data.tables(), &build_table/1)
    }
  end

  defp build_segment_definition({segment_id, [name, fields]}) do
    field_definitions = by_position(fields, &build_field_definition/2)

    {segment_id,
     %SegmentDefinition{
       segment_id: segment_id,
       name: name,
       field_definitions: field_definitions
     }}
  end

  defp build_data_type({code, [name, components]}) do
    component_definitions = by_position(components, &build_component_definition/2)

    {code, %DataType{code: code, name: name, component_definitions: component_definitions}}
  end

  defp build_table({number, [name, coded_values]}) do
    number = String.to_integer(number)

    {number, %Table{number: number, name: name, coded_values: coded_values}}
  end

  defp by_position(elements, build) do
    elements
    |> Enum.with_index(1)
    |> Map.new(fn {element, position} -> {position, build.(element, position)} end)
  end

  defp build_field_definition([name, type, required, repetitions, length, table], position) do
    %FieldDefinition{
      position: position,
      name: name,
      data_type_code: type,
      required?: required,
      maximum_repetitions: if(repetitions == 0, do: :unlimited, else: repetitions),
      maximum_length: length,
      table_number: table
    }
  end

  defp build_component_definition([name, type, required, _repetitions, length, table], position) do
    %ComponentDefinition{
      position: position,
      name: name,
      data_type_code: type,
      required?: required,
      maximum_length: length,
      table_number: table
    }
  end
end
