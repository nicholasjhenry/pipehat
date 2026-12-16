defmodule Pipehat.CLI.ViewIssuesTest do
  # FR-0024 R1, R3, R4, R5
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  @header "MSH|^~\\&|||||20261215||ACK|MSG00001|P|2.5.1"

  for {condition, options, terminal?, segment, expected_lines} <- [
        {"code that is not in its table", ["--check"], true, "PID|||5||DOE|||Q",
         [
           "PID  Patient Identification",
           "     3     Patient Identifier List  5",
           "     5     Patient Name             DOE",
           "     8     Administrative Sex       Q",
           "           ✗ Q is not in table 0001"
         ]},
        {"required field that is empty", ["--check"], false, "PID|||||DOE",
         [
           "PID  Patient Identification",
           "     3     Patient Identifier List",
           "           ✗ is required, and is empty",
           "     5     Patient Name             DOE"
         ]},
        {"issues and no --check", [], true, "PID|||||DOE|||Q",
         [
           "PID  Patient Identification",
           "     5     Patient Name          DOE",
           "     8     Administrative Sex    Q"
         ]}
      ] do
    describe "viewing message with #{condition}" do
      setup do
        control_text = Controls.Message.segments([@header, unquote(segment)])

        control_environment =
          Controls.CLI.Environment.holding(control_text, terminal?: unquote(terminal?))

        result =
          CLI.run(unquote(options) ++ [Controls.CLI.Environment.file_name()], control_environment)

        %{status: result.status, output: IO.iodata_to_binary(result.output)}
      end

      test "is a success", %{status: status} do
        expected_status = 0

        assert status == expected_status
      end

      test "displays the lines of the segment", %{output: output} do
        lines =
          output |> String.split("\n", trim: true) |> Enum.drop_while(&(not (&1 =~ ~r/^PID/)))

        expected_lines = unquote(expected_lines)

        assert lines == expected_lines
      end
    end
  end

  describe "viewing message of another version with issues" do
    setup do
      control_text = Controls.Message.segments(["MSH|^~\\&|||||20261215||ACK|MSG00001|P|2.8"])
      control_environment = Controls.CLI.Environment.holding(control_text)

      result =
        CLI.run(["--check", Controls.CLI.Environment.file_name()], control_environment)

      %{error: IO.iodata_to_binary(result.error)}
    end

    test "reports the version that it checked against", %{error: error} do
      expected_error = "pipehat: message 1 declares version 2.8, and is checked as 2.7.1.\n"

      assert error == expected_error
    end
  end
end
