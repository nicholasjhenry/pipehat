defmodule Pipehat.CLI.ViewAllFieldsTest do
  # FR-0004
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  for {condition, terminal?} <- [{"terminal", true}, {"pipe", false}] do
    describe "viewing all fields on #{condition}" do
      setup do
        control_text = Controls.Message.segments(["MSH|^~\\&|||||||ACK", "EVN||2026"])

        control_environment =
          Controls.CLI.Environment.holding(control_text, terminal?: unquote(terminal?))

        result =
          CLI.run(["--all", Controls.CLI.Environment.file_name()], control_environment)

        [_message_header, event] =
          result.output |> IO.iodata_to_binary() |> String.split("EVN  Event Type\n")

        %{event_fields: Regex.scan(~r/^ +\d+ +.*$/m, event) |> List.flatten()}
      end

      test "displays each field of the definition", %{event_fields: event_fields} do
        expected_count = 7

        assert length(event_fields) == expected_count
      end

      test "displays an empty field with its name", %{event_fields: event_fields} do
        assert "     1     Event Type Code" in event_fields
      end
    end
  end
end
