defmodule Pipehat.Shared.Conformance do
  @moduledoc """
  Finds the fields of a labelled view that do not agree with their definition.

  It looks at required fields, codes, and lengths, and at nothing else.
  """

  alias Pipehat.Shared.CodedField
  alias Pipehat.Shared.ConformanceIssue
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.ElementText
  alias Pipehat.Shared.LabelledView
  alias Pipehat.Shared.LabelledView.LabelledField
  alias Pipehat.Shared.LabelledView.PresentField

  @hl7_null "\"\""

  # The version ids. The selection of the dictionary reports an unknown version, and the
  # table of an older dictionary cannot hold a later version.
  @version_table 104

  @doc "The issues of a view, in the order of its fields."
  @spec issues(LabelledView.t(), Dictionary.t()) :: [ConformanceIssue.t()]
  def issues(view, dictionary) do
    for segment <- view.segments,
        repetitions <- Enum.chunk_by(segment.fields, & &1.path.field),
        issue <- field_issues(repetitions, dictionary) do
      issue
    end
  end

  # The dictionary does not define the field
  defp field_issues([%LabelledField{definition: nil} | _repetitions], _dictionary), do: []

  defp field_issues([first_repetition | _rest] = repetitions, dictionary) do
    empty? = Enum.all?(repetitions, &(&1.value == :empty))

    if empty? and first_repetition.definition.required? do
      [%ConformanceIssue{field: first_repetition, reason: :required}]
    else
      for repetition <- repetitions,
          reason <- value_reasons(repetition.value, repetition.definition, dictionary) do
        %ConformanceIssue{field: repetition, reason: reason}
      end
    end
  end

  defp value_reasons(:empty, _definition, _dictionary), do: []
  defp value_reasons(%PresentField{text: @hl7_null}, _definition, _dictionary), do: []

  defp value_reasons(%PresentField{} = value, definition, dictionary) do
    code_reasons(value.element, definition, dictionary) ++ length_reasons(value.text, definition)
  end

  defp code_reasons(element, definition, dictionary) do
    code = ElementText.first_part(element)

    with true <- code not in [nil, ""],
         true <- hl7_coding_system?(element),
         {:ok, table} <- CodedField.fetch_table(element, definition, dictionary),
         true <- table.number != @version_table,
         false <- is_map_key(table.coded_values, code) do
      [{:not_in_table, code, table.number}]
    else
      _no_issue -> []
    end
  end

  # The third component of a coded element names its coding system. A code of another
  # system is not in the table.
  defp hl7_coding_system?(%{3 => coding_system}) when is_binary(coding_system),
    do: coding_system == "" or String.starts_with?(coding_system, "HL7")

  defp hl7_coding_system?(_element), do: true

  defp length_reasons(text, %{maximum_length: maximum_length}) do
    length = String.length(text)

    if is_integer(maximum_length) and length > maximum_length,
      do: [{:too_long, length, maximum_length}],
      else: []
  end
end
