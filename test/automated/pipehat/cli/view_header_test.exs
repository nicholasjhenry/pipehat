defmodule Pipehat.CLI.ViewHeaderTest do
  # FR-0002, and the time of FR-0006
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, msh, expected_header} <- [
        {"each value",
         "MSH|^~\\&|EPIC^1.2^ISO|GENERAL|LAB|GENERAL|20261215143000||ADT^A01^ADT_A01|MSG00001|P|2.5.1",
         "ADT^A01  Admit/visit notification   v2.5.1 · EPIC → LAB · 2026-12-15 14:30 · MSG00001"},
        {"message code alone", "MSH|^~\\&|EPIC||LAB||||ACK|MSG00001|P|2.5.1",
         "ACK  General acknowledgment message   v2.5.1 · EPIC → LAB · MSG00001"},
        {"trigger event that only the code describes",
         "MSH|^~\\&|EPIC||LAB||||ACK^A01|MSG00001|P|2.5.1",
         "ACK^A01  General acknowledgment message   v2.5.1 · EPIC → LAB · MSG00001"},
        {"unknown type", "MSH|^~\\&|EPIC||LAB||||ZZZ^Z01|MSG00001|P|2.5.1",
         "ZZZ^Z01   v2.5.1 · EPIC → LAB · MSG00001"},
        {"no receiving application", "MSH|^~\\&|EPIC||||||ZZZ^Z01|MSG00001|P|2.5.1",
         "ZZZ^Z01   v2.5.1 · EPIC → ? · MSG00001"},
        {"time that is not valid", "MSH|^~\\&|||||noon||ZZZ^Z01||P|2.5.1",
         "ZZZ^Z01   v2.5.1 · noon"},
        {"no sending application", "MSH|^~\\&|||LAB||||ZZZ^Z01||P|2.5.1",
         "ZZZ^Z01   v2.5.1 · ? → LAB"},
        {"HL7 null in each value", "MSH|^~\\&|\"\"||\"\"||\"\"||ZZZ^Z01|\"\"|P|\"\"",
         "ZZZ^Z01   no version, with the names of v2.5.1"},
        {"version that is a word", "MSH|^~\\&|||||||ZZZ^Z01||P|latest",
         "ZZZ^Z01   latest, with the names of v2.5.1"},
        {"no application", "MSH|^~\\&|||||||ZZZ^Z01||P|2.5.1", "ZZZ^Z01   v2.5.1"},
        {"version that has no dictionary", "MSH|^~\\&|||||||ZZZ^Z01||P|2.8",
         "ZZZ^Z01   v2.8, with the names of v2.7.1"},
        {"no version", "MSH|^~\\&|||||||ZZZ^Z01",
         "ZZZ^Z01   no version, with the names of v2.5.1"}
      ] do
    describe "viewing header with #{condition}" do
      setup do
        control_text = Controls.Message.segments([unquote(msh), "PID|1"])
        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

        [header, blank_line | _segments] =
          result.output |> IO.iodata_to_binary() |> String.split("\n")

        %{header: header, blank_line: blank_line}
      end

      test "is the first line", %{header: header} do
        expected_header = unquote(expected_header)

        assert header == expected_header
      end

      test "is followed by a blank line", %{blank_line: blank_line} do
        expected_blank_line = ""

        assert blank_line == expected_blank_line
      end
    end
  end
end
