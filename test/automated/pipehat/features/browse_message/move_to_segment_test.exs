defmodule Pipehat.Features.BrowseMessage.MoveToSegmentTest do
  # FR-0015. The second segment holds no field, and the two last ones have one name.
  use ExUnit.Case, async: true

  alias Pipehat.Controls
  alias Pipehat.Features.BrowseMessage.Browser

  for {condition, directions, expected_path} <- [
        {"next segment with no field", [:next], "EVN"},
        {"next segment with an empty first field", [:next, :next], "OBX-3"},
        {"next segment of the same name", [:next, :next, :next], "OBX[2]-1"},
        {"next segment from the last one", [:next, :next, :next, :next], "OBX[2]-1"},
        {"previous segment", [:next, :next, :next, :previous], "OBX-3"},
        {"previous segment from the first one", [:previous], "MSH-1"}
      ] do
    describe "moving to #{condition}" do
      setup do
        control_text =
          Controls.Message.segments(["MSH|^~\\&|||||||ACK", "EVN", "OBX|||X", "OBX|2"])

        control_browser = Controls.Browser.example(text: control_text)

        browser =
          Enum.reduce(unquote(directions), control_browser, &Browser.move_to_segment(&2, &1))

        %{browser: browser}
      end

      test "puts the cursor on its first value", %{browser: browser} do
        expected_path = unquote(expected_path)

        assert browser.cursor.path == expected_path
      end
    end
  end
end
