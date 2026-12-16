defmodule Pipehat.CLI.ViewEmptyFieldsTest do
  # FR-0003
  use ExUnit.Case, async: true

  alias Pipehat.CLI
  alias Pipehat.Controls

  describe "viewing message with empty fields" do
    setup do
      control_text =
        Controls.Message.segments(["MSH|^~\\&|||||||ACK", "PID|1||^^||DOE|\"\"", "PV1|"])

      control_environment = Controls.CLI.Environment.holding(control_text)

      result = CLI.run([Controls.CLI.Environment.file_name()], control_environment)

      [_header, _blank_line | lines] =
        result.output |> IO.iodata_to_binary() |> String.split("\n", trim: false)

      %{lines: lines}
    end

    test "displays the other fields and each segment", %{lines: lines} do
      expected_lines = [
        "MSH  Message Header",
        "     1     Field Separator       |",
        "     2     Encoding Characters   ^~\\&",
        "     9     Message Type          ACK  (General acknowledgment message)",
        "PID  Patient Identification",
        "     1     Set ID - PID          1",
        "     5     Patient Name          DOE",
        "     6     Mother's Maiden Name  \"\"",
        "PV1  Patient Visit",
        ""
      ]

      assert lines == expected_lines
    end
  end
end
