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

  # Tables whose values are patterns or examples, so that another code is no fault: delay,
  # repeat pattern, state, diagnosis priority, procedure priority, and provider types
  @open_tables [256, 335, 347, 359, 418, 452, 453, 454]

  @unchecked_tables [@version_table | @open_tables]

  # The data types whose third component names a coding system
  @coded_element_types ["CE", "CWE", "CNE"]

  # The data of these versions differs from the standard, as priv/dictionary/SOURCE.md states
  @versions_with_codes_only ["2.3"]

  @doc "Tells whether a version is checked for codes only, and not for anything else."
  @spec codes_only?(version :: String.t()) :: boolean()
  def codes_only?(version), do: version in @versions_with_codes_only

  @doc "The issues of a view, in the order of its fields."
  @spec issues(LabelledView.t(), Dictionary.t()) :: [ConformanceIssue.t()]
  def issues(view, dictionary) do
    for segment <- view.segments,
        repetitions <- Enum.chunk_by(segment.fields, & &1.path.field),
        issue <- field_issues(repetitions, dictionary),
        match?({:not_in_table, _code, _number}, issue.reason) or not codes_only?(view.version) do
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
    case check_code(value.element, definition, dictionary) do
      # The standard itself gives some fields a length that their codes do not fit
      :in_table -> []
      :not_checked -> length_reasons(value.text, definition)
      {:not_in_table, _, _} = reason -> [reason | length_reasons(value.text, definition)]
    end
  end

  defp check_code(element, definition, dictionary) do
    code = ElementText.first_part(element)

    with true <- code not in [nil, "", @hl7_null],
         true <- hl7_coding_system?(element, definition.data_type_code),
         {:ok, table} <- CodedField.fetch_table(element, definition, dictionary),
         true <- table.number not in @unchecked_tables do
      if is_map_key(table.coded_values, code),
        do: :in_table,
        else: {:not_in_table, code, table.number}
    else
      _no_table -> :not_checked
    end
  end

  # A code of another coding system is not in the table
  defp hl7_coding_system?(%{3 => coding_system}, data_type_code)
       when is_binary(coding_system) and data_type_code in @coded_element_types,
       do: coding_system == "" or String.starts_with?(coding_system, "HL7")

  defp hl7_coding_system?(_element, _data_type_code), do: true

  defp length_reasons(text, %{maximum_length: maximum_length}) do
    length = String.length(text)

    if is_integer(maximum_length) and length > maximum_length,
      do: [{:too_long, length, maximum_length}],
      else: []
  end
end
