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

  # What stands above each issue, and the issue
  for {condition, segments, expected_issues} <- [
        {"issues in some repetitions", ["PID|||5||DOE|||Q~F~X"],
         [
           {"8     Administrative Sex       Q", "✗ Q is not in table 0001"},
           {"8[3]  Administrative Sex       X", "✗ X is not in table 0001"}
         ]},
        {"issue in a repeated segment", ["EVN||2026", "EVN|"],
         [{"2     Recorded Date/Time", "✗ is required, and is empty"}]},
        {"control character in a code", ["PV1||\e"],
         [{"2     Patient Class         �", "✗ � is not in table 0004"}]}
      ] do
    describe "viewing #{condition}" do
      setup do
        control_text = Controls.Message.segments([@header | unquote(segments)])
        control_environment = Controls.CLI.Environment.holding(control_text)

        result = CLI.run(["--check", Controls.CLI.Environment.file_name()], control_environment)

        lines =
          result.output
          |> IO.iodata_to_binary()
          |> String.split("\n")
          |> Enum.map(&String.trim/1)

        issues =
          for [line, "✗" <> _ = issue] <- Enum.chunk_every(lines, 2, 1), do: {line, issue}

        %{issues: issues}
      end

      test "displays each one under its field", %{issues: issues} do
        expected_issues = unquote(expected_issues)

        assert issues == expected_issues
      end
    end
  end

  describe "viewing several messages with issues" do
    setup do
      control_text =
        Controls.Message.segments([@header, "PID|||5||DOE|||Q", @header, "PID|||5||DOE|||X"])

      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run(["--check", Controls.CLI.Environment.file_name()], control_environment)

      %{issues: Regex.scan(~r/✗.*/u, IO.iodata_to_binary(result.output))}
    end

    test "displays those of each message", %{issues: issues} do
      expected_issues = [["✗ Q is not in table 0001"], ["✗ X is not in table 0001"]]

      assert issues == expected_issues
    end
  end
end
