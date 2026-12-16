defmodule Pipehat.Shared.LabelledView.FieldsTest do
  # FR-0001
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Shared.Dictionary
  alias Pipehat.Shared.LabelledView

  for {condition, pid, path, expected_field} <- [
        {"one value", "PID|1||||DOE^JANE", "PID-5", {"Patient Name", "DOE^JANE"}},
        {"trailing delimiters", "PID|1||||DOE^^", "PID-5", {"Patient Name", "DOE^^"}},
        {"second repetition", "PID|1||1~2", "PID-3[2]", {"Patient Identifier List", "2"}},
        {"empty first repetition", "PID|1||~2", "PID-3", {"Patient Identifier List", :empty}},
        {"no field", "PID|1", "PID-5", {"Patient Name", :empty}},
        {"empty field", "PID|1||||", "PID-5", {"Patient Name", :empty}},
        {"delimiters only", "PID|1||||^&^~^", "PID-5", {"Patient Name", :empty}},
        {"HL7 null", "PID|1||||\"\"", "PID-5", {"Patient Name", "\"\""}},
        {"position after the definition", "PID" <> String.duplicate("|", 45) <> "A", "PID-45",
         {nil, "A"}}
      ] do
    describe "labelling field with #{condition}" do
      setup do
        control_message =
          HL7.new!(Controls.Message.segments(["MSH|^~\\&|||||||ADT^A01", unquote(pid)]))

        view = LabelledView.build(control_message, Dictionary.select_version("2.5.1"))

        [_header_segment, segment] = view.segments

        %{field: Enum.find(segment.fields, &(&1.path.path == unquote(path)))}
      end

      test "is its name and its value", %{field: field} do
        value = with %LabelledView.PresentField{text: text} <- field.value, do: text
        expected_field = unquote(Macro.escape(expected_field))

        assert {LabelledView.LabelledField.name(field), value} == expected_field
      end
    end
  end

  for {condition, segment, encoding} <- [
        {"standard delimiters", "PID|1||12^^^A&B~34||DOE^^", "^~\\&"},
        {"other delimiters", "PID|1||12$$$A%B*34||DOE$$", "$*!%"}
      ] do
    describe "labelling segment with #{condition}" do
      setup do
        control_message =
          HL7.new!(
            Controls.Message.segments(["MSH|#{unquote(encoding)}|||||||ADT", unquote(segment)])
          )

        view = LabelledView.build(control_message, Dictionary.select_version("2.5.1"))

        %{raw_lines: Enum.map(view.segments, & &1.raw_line)}
      end

      test "is the line of each segment", %{raw_lines: raw_lines} do
        expected_raw_lines = ["MSH|#{unquote(encoding)}|||||||ADT", unquote(segment)]

        assert raw_lines == expected_raw_lines
      end
    end
  end
end
