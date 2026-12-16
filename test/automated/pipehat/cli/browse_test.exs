defmodule Pipehat.CLI.BrowseTest do
  # FR-0014 R1, R3, R4
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, options, expected_field_count} <- [
        {"file", ["-i"], 2},
        {"all fields", ["-i", "--all"], 7}
      ] do
    describe "browsing message with #{condition}" do
      setup do
        test_process = self()

        control_text =
          Controls.Message.segments(["MSH|^~\\&|||||||ACK", "EVN|A01|2026"]) <>
            Controls.Message.text()

        control_environment =
          Controls.CLI.Environment.holding(control_text,
            open_browser: fn browser ->
              send(test_process, {:opened, browser})
              :ok
            end
          )

        result =
          CLI.run(
            unquote(options) ++ [Controls.CLI.Environment.file_name()],
            control_environment
          )

        assert_received {:opened, browser}

        %{status: result.status, browser: browser}
      end

      test "is a success", %{status: status} do
        expected_status = 0

        assert status == expected_status
      end

      test "opens the first message", %{browser: browser} do
        expected_message_type = "ACK"

        assert browser.view.header.message_type == expected_message_type
      end

      test "states how many messages there are", %{browser: browser} do
        expected_count = 2

        assert browser.message_count == expected_count
      end

      test "holds the fields", %{browser: browser} do
        event_segment = List.last(browser.view.segments)
        expected_count = unquote(expected_field_count)

        assert length(event_segment.fields) == expected_count
      end
    end
  end
end
