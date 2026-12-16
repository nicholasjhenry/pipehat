defmodule Pipehat.CLI.BrowseIssuesTest do
  # FR-0024 R2, R4, R5
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Screen

  for {condition, options, expected_lines} <- [
        {"--check", ["--check"],
         ["QQ", "", "✗ QQ is not in table 0001", "✗ has 2 characters, and the maximum is 1"]},
        {"no --check", [], ["QQ"]}
      ] do
    describe "browsing issue with #{condition}" do
      setup do
        test_process = self()

        control_text =
          Controls.Message.segments([
            "MSH|^~\\&|||||20261215||ACK|MSG00001|P|2.5.1",
            "PID|||||DOE|||QQ"
          ])

        control_environment =
          Controls.CLI.Environment.holding(control_text,
            open_browser: fn browser ->
              send(test_process, {:opened, browser})
              :ok
            end
          )

        CLI.run(
          ["-i"] ++ unquote(options) ++ [Controls.CLI.Environment.file_name()],
          control_environment
        )

        assert_received {:opened, browser}

        panel_lines =
          %{browser | cursor: HL7.Path.new("PID-8")}
          |> Screen.lines(80, 20)
          |> Enum.slice(3, 5)
          |> Enum.map(&(&1 |> String.slice(16..-1//1) |> String.trim_trailing()))

        %{panel_lines: panel_lines}
      end

      test "displays the lines of the field", %{panel_lines: panel_lines} do
        expected_lines = unquote(expected_lines)
        expected_blank_lines = List.duplicate("", 5 - length(expected_lines))

        assert panel_lines == expected_lines ++ expected_blank_lines
      end
    end
  end

  describe "browsing message of another version with --check" do
    setup do
      control_text = Controls.Message.segments(["MSH|^~\\&|||||20261215||ACK|MSG00001|P|2.8"])
      control_environment = Controls.CLI.Environment.holding(control_text)

      result =
        CLI.run(["-i", "--check", Controls.CLI.Environment.file_name()], control_environment)

      %{error: IO.iodata_to_binary(result.error)}
    end

    test "reports the version that it checked against", %{error: error} do
      expected_error = "pipehat: message 1 declares version 2.8, and is checked as 2.7.1.\n"

      assert error == expected_error
    end
  end
end
