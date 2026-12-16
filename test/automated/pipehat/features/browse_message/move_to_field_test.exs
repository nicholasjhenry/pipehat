defmodule Pipehat.Features.BrowseMessage.MoveToFieldTest do
  # FR-0016
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Browser

  # The path after each move, until the cursor stays where it is
  for {condition, direction, expected_paths} <- [
        {"next field", :next,
         ["MSH-2", "MSH-9", "EVN", "PID-1", "PID-3", "PID-3[3]", "PID-5", "PID-5"]},
        {"previous field", :previous,
         ["PID-3[3]", "PID-3", "PID-1", "EVN", "MSH-9", "MSH-2", "MSH-1", "MSH-1"]}
      ] do
    describe "moving to #{condition}" do
      setup do
        control_text =
          Controls.Message.segments(["MSH|^~\\&|||||||ACK", "EVN", "PID|1||5~~6||DOE"])

        control_browser = Controls.Browser.example(text: control_text)

        control_browser =
          if unquote(direction) == :next,
            do: control_browser,
            else: %{control_browser | cursor: HL7.Path.new("PID-5")}

        paths =
          control_browser
          |> Stream.iterate(&Browser.move_to_field(&1, unquote(direction)))
          |> Enum.slice(1, 8)
          |> Enum.map(& &1.cursor.path)

        %{paths: paths}
      end

      test "stops at each one", %{paths: paths} do
        expected_paths = unquote(expected_paths)

        assert paths == expected_paths
      end
    end
  end
end
