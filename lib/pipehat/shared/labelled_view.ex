defmodule Pipehat.Shared.LabelledView do
  @moduledoc """
  A message joined with its dictionary: each segment and each field has its name, its
  path, and its value.

  The view holds every field that the dictionary defines, also the empty ones. A
  repetition of a field is a labelled field of its own.
  """

  alias Pipehat.Shared.ConformanceIssue
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.ElementText
  alias Pipehat.Shared.LabelledView.Description
  alias Pipehat.Shared.LabelledView.Header
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.LabelledView.LabelledSegment
  alias Pipehat.Shared.LabelledView.PresentField
  alias Pipehat.Shared.NumberedSegments

  @enforce_keys [:header, :selection, :version, :separators, :segments]
  defstruct [:header, :selection, :version, :separators, :segments]

  @typedoc "`version` is the version of the dictionary that names the fields."
  @type t :: %__MODULE__{
          header: Header.t(),
          selection: Dictionary.selection(),
          version: String.t(),
          separators: HL7.Separators.t(),
          segments: [LabelledSegment.t()]
        }

  @doc "Labels a message with the names of a selected dictionary."
  @spec build(HL7.t(), {Dictionary.selection(), Dictionary.t()}) :: t()
  def build(message, {selection, dictionary}) do
    separators = ElementText.separators(message)

    segments =
      for numbered_segment <- NumberedSegments.number(message) do
        label_segment(numbered_segment, dictionary, separators)
      end

    %__MODULE__{
      header: Header.build(message, dictionary),
      selection: selection,
      version: dictionary.version,
      separators: separators,
      segments: segments
    }
  end

  @doc "Puts each conformance issue of the view in its field."
  @spec mark_issues(t(), [ConformanceIssue.t()]) :: t()
  def mark_issues(view, issues) do
    issues = Enum.group_by(issues, & &1.field.path.path)

    segments =
      for segment <- view.segments do
        %{segment | fields: Enum.map(segment.fields, &%{&1 | issues: issues[&1.path.path] || []})}
      end

    %{view | segments: segments}
  end

  @doc """
  Leaves out the empty fields of each segment, unless they have an issue. A segment with
  no other field stays.
  """
  @spec hide_empty_fields(t()) :: t()
  def hide_empty_fields(view) do
    segments =
      for segment <- view.segments do
        %{
          segment
          | fields: Enum.reject(segment.fields, &(&1.value == :empty and &1.issues == []))
        }
      end

    %{view | segments: segments}
  end

  defp label_segment({segment_id, number, segment}, dictionary, separators) do
    path = HL7.Path.new(if number == 1, do: segment_id, else: "#{segment_id}[#{number}]")
    definition = dictionary.segment_definitions[segment_id]
    field_definitions = if definition, do: definition.field_definitions, else: %{}
    last_position = Enum.max(Map.keys(segment) ++ Map.keys(field_definitions))

    fields =
      for position <- 1..last_position//1,
          {repetition, value} <- repetitions(segment[position]) do
        definition = field_definitions[position]
        data_type_code = data_type_code(segment, definition)

        %LabelledField{
          path: field_path(path, position, repetition),
          definition: definition,
          data_type_code: data_type_code,
          value:
            field_value(
              value,
              separators,
              &Description.describe(&1, definition, data_type_code, dictionary)
            )
        }
      end

    %LabelledSegment{
      path: path,
      name: definition && definition.name,
      raw_line: ElementText.write_segment(segment, separators),
      fields: fields
    }
  end

  # OBX-2 declares the data type of OBX-5
  defp data_type_code(_segment, nil), do: nil

  defp data_type_code(%{0 => "OBX", 2 => declared_type}, %{position: 5}),
    do: ElementText.first_part(declared_type)

  defp data_type_code(_segment, definition), do: definition.data_type_code

  # HL7.Path.new/1 parses text, which takes most of the time of a large message. This
  # gives the same path.
  defp field_path(segment_path, position, repetition) do
    suffix = if repetition == 1, do: "", else: "[#{repetition}]"

    # elixir_hl7 counts the repetitions from 0 here, and leaves them out of a plain path
    indices =
      if segment_path.segment_number == 1 and repetition == 1,
        do: [position],
        else: [position, repetition - 1]

    %{
      segment_path
      | field: position,
        repetition: repetition,
        data: {segment_path.segment, indices},
        path: "#{segment_path.path}-#{position}#{suffix}"
    }
  end

  defp repetitions(repetitions) when is_map(repetitions) do
    last_repetition = repetitions |> Map.keys() |> Enum.max()

    Enum.map(1..last_repetition, &{&1, repetitions[&1]})
  end

  defp repetitions(value), do: [{1, value}]

  defp field_value(value, separators, describe) do
    if ElementText.empty?(value) do
      :empty
    else
      %PresentField{
        element: value,
        text: ElementText.write(value, :repetition, separators),
        description: describe.(value)
      }
    end
  end
end
