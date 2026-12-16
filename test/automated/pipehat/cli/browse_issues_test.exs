defmodule Pipehat.CLI.BrowseIssuesTest do
  # FR-0024 R2, R4, R5, and FR-0014 with --mask
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Screen

  for {condition, options, segment, path, expected_lines} <- [
        {"--check", ["--check"], "PID|||||DOE|||QQ", "PID-8",
         [
           "✗ QQ is not in table 0001",
           "✗ has 2 characters, and the maximum is 1",
           "",
           "QQ"
         ]},
        {"required field that is empty", ["--check"], "PID|||||DOE", "PID-3",
         ["✗ is required, and is empty", "", "(empty)"]},
        {"value that is higher than the panel", ["--check"],
         "PID|||||DOE|||F||||#{String.duplicate("Q", 1300)}", "PID-12",
         ["✗ has 1300 characters, and the maximum is 4", "", String.duplicate("Q", 64)]},
        {"reason that is wider than the panel", ["--check"], "PV1||#{String.duplicate("Y", 70)}",
         "PV1-2",
         [
           "✗ " <> String.duplicate("Y", 62),
           String.duplicate("Y", 8) <> " is not in table 0004",
           "✗ has 70 characters, and the maximum is 1",
           ""
         ]},
        {"no --check", [], "PID|||||DOE|||QQ", "PID-8", ["", "QQ", ""]}
      ] do
    describe "browsing issue with #{condition}" do
      setup do
        test_process = self()

        control_text =
          Controls.Message.segments([
            "MSH|^~\\&|||||20261215||ACK|MSG00001|P|2.5.1",
            unquote(segment)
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
          %{browser | cursor: HL7.Path.new(unquote(path))}
          |> Screen.lines(80, 20)
          |> Enum.drop(2)
          |> Enum.map(&(&1 |> String.slice(16..-1//1) |> String.trim_trailing()))

        %{panel_lines: panel_lines}
      end

      test "displays the lines under the heading", %{panel_lines: panel_lines} do
        expected_lines = unquote(expected_lines)

        assert Enum.take(panel_lines, length(expected_lines)) == expected_lines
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

  describe "browsing masked message" do
    setup do
      test_process = self()

      control_environment =
        Controls.CLI.Environment.example(
          open_browser: fn browser ->
            send(test_process, {:opened, browser})
            :ok
          end
        )

      CLI.run(["-i", "--mask", Controls.CLI.Environment.file_name()], control_environment)

      assert_received {:opened, browser}

      %{raw_lines: Enum.map_join(browser.view.segments, "\n", & &1.raw_line)}
    end

    test "holds no PHI value", %{raw_lines: raw_lines} do
      refute raw_lines =~ ~r/DOE|JANE|12345|99887|19800101/
    end
  end
end
