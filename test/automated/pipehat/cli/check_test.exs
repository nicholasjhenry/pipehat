defmodule Pipehat.CLI.CheckTest do
  # FR-0023 R1 to R7. The MSH and PID segments hold each required field.
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  @header "MSH|^~\\&|||||20261215||ACK|MSG00001|P|2.5.1"

  for {condition, segment, expected_output} <- [
        {"required field that is empty", "PID|1||||DOE",
         "PID-3  Patient Identifier List: is required, and is empty\n"},
        {"code that is not in its table", "PID|1||5||DOE|||Q",
         "PID-8  Administrative Sex: Q is not in table 0001\n"},
        {"code with no coding system", "PID|1||5||DOE|||||9^X",
         "PID-10  Race: 9 is not in table 0005\n"},
        {"code of HL7 that is not in its table", "PID|1||5||DOE|||||9^X^HL70005",
         "PID-10  Race: 9 is not in table 0005\n"},
        {"value that is too long", "PID|12345||5||DOE",
         "PID-1  Set ID - PID: has 5 characters, and the maximum is 4\n"},
        {"later repetition that is too long", "PID|1||5~#{String.duplicate("6", 251)}||DOE",
         "PID-3[2]  Patient Identifier List: has 251 characters, and the maximum is 250\n"},
        {"several issues", "PID|12345||||DOE",
         "PID-1  Set ID - PID: has 5 characters, and the maximum is 4\n" <>
           "PID-3  Patient Identifier List: is required, and is empty\n"}
      ] do
    describe "checking message with #{condition}" do
      setup do
        control_text = Controls.Message.segments([@header, unquote(segment)])
        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run(["check", Controls.CLI.Environment.file_name()], control_environment)

        %{status: result.status, output: IO.iodata_to_binary(result.output)}
      end

      test "is a finding", %{status: status} do
        expected_status = 1

        assert status == expected_status
      end

      test "lists the field with the reason", %{output: output} do
        expected_output = unquote(expected_output)

        assert output == expected_output
      end
    end
  end

  for {condition, segment} <- [
        {"no issue", "PID|1||5||DOE|||F"},
        {"code of a local coding system", "PID|1||5||DOE|||||9^X^L"},
        {"code of a table with no values", "PID|1||5||DOE||||||||||EN"},
        {"HL7 null", "PID|1||\"\"||DOE|||\"\""},
        {"segment that is not in the dictionary", "ZPI|#{String.duplicate("Z", 500)}"}
      ] do
    describe "checking message with #{condition}" do
      setup do
        control_text = Controls.Message.segments([@header, unquote(segment)])
        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run(["check", Controls.CLI.Environment.file_name()], control_environment)

        %{status: result.status, output: IO.iodata_to_binary(result.output)}
      end

      test "is a success", %{status: status} do
        expected_status = 0

        assert status == expected_status
      end

      test "lists nothing", %{output: output} do
        expected_output = ""

        assert output == expected_output
      end
    end
  end
end
